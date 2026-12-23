import { execFileSync } from 'node:child_process';
import { availableParallelism, freemem, totalmem, platform, release, tmpdir } from 'node:os';
import { mkdirSync, mkdtempSync, realpathSync, writeFileSync } from 'node:fs';
import { join, resolve, sep } from 'node:path';
import { classifyToolCalls, type Result } from './shared/contracts.js';

const result = (name: string, status: Result['status'], detail: string): Result => ({ name, status, detail });

function version(executable: string): string {
  try {
    const windowsShim = process.platform === 'win32' && (executable === 'pnpm' || executable === 'opencode');
    return execFileSync(windowsShim ? 'powershell.exe' : executable, windowsShim ? ['-NoProfile', '-NonInteractive', '-Command', `& ${executable} --version`] : ['--version'], { encoding: 'utf8', timeout: 5000, windowsHide: true }).trim().split('\n')[0] ?? 'unknown';
  } catch { return 'unavailable'; }
}

function doctor(): Result[] {
  return [result('environment', 'Pass', `${platform()} ${release()}; CPUs ${availableParallelism()}; total RAM ${Math.round(totalmem()/2**30)} GiB; free RAM ${Math.round(freemem()/2**30)} GiB`),
    ...['node', 'pnpm', 'git', 'opencode', 'ollama'].map(name => {
      const v = version(name);
      return result(name, v === 'unavailable' ? 'Blocked' : 'Pass', v);
    })];
}

async function ollama(): Promise<Result[]> {
  const results: Result[] = [];
  for (const endpoint of ['api/chat', 'v1/chat/completions']) {
    const started = performance.now();
    try {
      const response = await fetch(`http://127.0.0.1:11434/${endpoint}`, {
        method: 'POST', headers: { 'content-type': 'application/json' }, signal: AbortSignal.timeout(120000),
        body: JSON.stringify({ model: 'qwen2.5-coder:7b', stream: false, messages: [{ role: 'user', content: 'Reply with OK.' }] }),
      });
      if (!response.ok) throw new Error(`HTTP ${response.status}`);
      const body: unknown = await response.json();
      const valid = typeof body === 'object' && body !== null && (endpoint === 'api/chat' ? 'message' in body : 'choices' in body);
      results.push(result(endpoint, valid ? 'Pass' : 'Fail', `HTTP ${response.status}; ${Math.round(performance.now()-started)} ms; response shape ${valid ? 'present' : 'invalid'}`));
    } catch (error) { results.push(result(endpoint, 'Blocked', `Local request failed: ${error instanceof Error ? error.name : 'unknown error'}`)); }
  }
  try {
    const response = await fetch('http://127.0.0.1:11434/api/chat', { method: 'POST', headers: { 'content-type': 'application/json' }, signal: AbortSignal.timeout(120000), body: JSON.stringify({ model: 'qwen2.5-coder:7b', stream: false, messages: [{ role: 'user', content: 'Use the probe tool with value hello.' }], tools: [{ type: 'function', function: { name: 'probe', description: 'Record a value', parameters: { type: 'object', properties: { value: { type: 'string' } }, required: ['value'] } } }] }) });
    if (!response.ok) throw new Error(`HTTP ${response.status}`);
    const body: unknown = await response.json();
    const capability = classifyToolCalls(body);
    results.push(result('structured tool call', capability === 'structured' ? 'Pass' : 'Fail', capability));
  } catch (error) { results.push(result('structured tool call', 'Blocked', error instanceof Error ? error.name : 'unknown error')); }
  try {
    const response = await fetch('http://127.0.0.1:11434/api/chat', { method: 'POST', headers: { 'content-type': 'application/json' }, signal: AbortSignal.timeout(120000), body: JSON.stringify({ model: 'qwen2.5-coder:7b', stream: true, messages: [{ role: 'user', content: 'Reply OK.' }] }) });
    if (!response.ok || !response.body) throw new Error(`HTTP ${response.status}`);
    let buffer = '';
    let count = 0;
    let complete = false;
    for await (const chunk of response.body) {
      buffer += new TextDecoder().decode(chunk, { stream: true });
      const lines = buffer.split('\n');
      buffer = lines.pop() ?? '';
      for (const line of lines) if (line.trim()) {
        const event: unknown = JSON.parse(line);
        if (typeof event !== 'object' || event === null) throw new Error('Invalid stream event');
        count++;
        if ('done' in event && event.done === true) complete = true;
      }
    }
    results.push(result('streaming', complete && count > 0 ? 'Pass' : 'Fail', `${count} events; completion ${complete}`));
  } catch (error) { results.push(result('streaming', 'Blocked', error instanceof Error ? error.name : 'unknown error')); }
  return results;
}

const blocked: Result[] = [
  result('OpenCode integration', 'Blocked', 'Session, permission and process isolation probes not implemented.'),
  result('packaged Electron SQLite', 'Blocked', 'Packaged probe not implemented.'),
  result('network isolation', 'Blocked', 'Independent operating-system enforcement and observation unavailable.'),
  result('cloud provider', 'Blocked', 'Cloud AI requests prohibited for this implementation.'),
];

function sqlite(): Result[] {
  try {
    execFileSync(process.execPath, ['-e', "const Database=require('better-sqlite3'); const db=new Database(':memory:'); db.exec('CREATE TABLE probe (v INTEGER); INSERT INTO probe VALUES (42)'); if(db.prepare('SELECT v FROM probe').get().v!==42) process.exit(1); db.close()"], { timeout: 15000, windowsHide: true, stdio: 'pipe' });
    return [result('system Node SQLite', 'Pass', `In-memory write/read on Node ${process.version}; ABI ${process.versions.modules}`), blocked[1]!];
  } catch { return [result('system Node SQLite', 'Blocked', 'Native module failed to load or execute.'), blocked[1]!]; }
}

function gitFixture(): Result {
  try {
    const base = resolve(process.env.LOCALAPPDATA ?? tmpdir());
    const realBase = realpathSync(base);
    if (realBase.toLowerCase().split(sep).some(part => part.startsWith('onedrive'))) throw new Error('fixture root is synchronized');
    const root = join(realBase, 'JAVRIS', 'phase0-fixtures');
    mkdirSync(root, { recursive: true });
    const realRoot = realpathSync(root);
    if (!realRoot.toLowerCase().startsWith(realBase.toLowerCase() + sep) || realRoot.toLowerCase().split(sep).some(part => part.startsWith('onedrive'))) throw new Error('fixture root escaped local storage');
    const fixture = mkdtempSync(join(root, 'fixture-'));
    if (!realpathSync(fixture).toLowerCase().startsWith(realRoot.toLowerCase() + sep)) throw new Error('fixture escaped root');
    execFileSync('git', ['init', '--quiet', fixture], { timeout: 10000, windowsHide: true });
    writeFileSync(join(fixture, 'arithmetic.cjs'), "if (1 + 1 !== 3) process.exit(1);\n", 'utf8');
    let failedAsExpected = false;
    try { execFileSync(process.execPath, [join(fixture, 'arithmetic.cjs')], { timeout: 5000, windowsHide: true }); }
    catch (error) { failedAsExpected = typeof error === 'object' && error !== null && 'status' in error && error.status === 1; }
    return result('disposable Git fixture', failedAsExpected ? 'Pass' : 'Fail', 'Synthetic repository initialized outside OneDrive; intentionally failing arithmetic exited ' + (failedAsExpected ? '1' : 'unexpectedly'));
  } catch { return result('disposable Git fixture', 'Blocked', 'Could not safely create or verify fixture.'); }
}

const command = process.argv[2];
let results: Result[];
if (command === 'doctor') results = doctor();
else if (command === 'ollama') results = await ollama();
else if (command === 'opencode') results = [blocked[0]!];
else if (command === 'sqlite') results = sqlite();
else if (command === 'verify') results = [...doctor(), ...await ollama(), gitFixture(), ...sqlite(), blocked[0]!, ...blocked.slice(2)];
else throw new Error('Expected doctor, ollama, opencode, sqlite, or verify');
console.log(JSON.stringify({ timestamp: new Date().toISOString(), results }, null, 2));
if (results.some(item => item.status !== 'Pass')) process.exitCode = 1;
