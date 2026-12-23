import { z } from 'zod';

export const resultSchema = z.object({
  name: z.string().min(1),
  status: z.enum(['Pass', 'Fail', 'Blocked', 'Not run']),
  detail: z.string(),
});
export type Result = z.infer<typeof resultSchema>;

const callSchema = z.object({ function: z.object({ name: z.literal('probe'), arguments: z.object({ value: z.literal('hello') }) }) });
const responseSchema = z.object({ message: z.object({ tool_calls: z.array(callSchema).min(1) }) });

// Detection only. Model output is never executed by this harness.
export function classifyToolCalls(response: unknown): 'structured' | 'unsupported' {
  return responseSchema.safeParse(response).success ? 'structured' : 'unsupported';
}

export function sanitize(value: string, secrets: string[]): string {
  return secrets.filter(Boolean).reduce((text, secret) => text.replaceAll(secret, '[REDACTED]'), value);
}
