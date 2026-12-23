import { describe, expect, it } from 'vitest';
import { classifyToolCalls, resultSchema, sanitize } from '../src/shared/contracts.js';

describe('feasibility evidence', () => {
  it('never treats JSON inside content as a structured tool call', () => {
    expect(classifyToolCalls({ message: { content: '{"tool_calls":[{"name":"shell"}]}' } })).toBe('unsupported');
  });
  it('recognizes only validated structured calls', () => {
    expect(classifyToolCalls({ message: { tool_calls: [{ function: { name: 'probe', arguments: { value: 'hello' } } }] } })).toBe('structured');
    expect(classifyToolCalls({ message: { tool_calls: [{ function: { name: 'probe', arguments: {} } }] } })).toBe('unsupported');
    expect(classifyToolCalls({ message: { tool_calls: [{ function: { name: '', arguments: {} } }] } })).toBe('unsupported');
  });
  it('redacts synthetic secret values before persistence', () => {
    expect(sanitize('token=synthetic-secret', ['synthetic-secret'])).toBe('token=[REDACTED]');
  });
  it('rejects fabricated result states', () => {
    expect(resultSchema.safeParse({ name: 'x', status: 'assumed', detail: '' }).success).toBe(false);
  });
});
