import { z } from 'zod';

const LOG_LEVELS = ['fatal', 'error', 'warn', 'info', 'debug', 'trace', 'silent'] as const;

/** Environment variables the server reads. Every name starts with `SETU_` to avoid clashes. */
const EnvSchema = z.object({
  SETU_HOST: z.string().min(1).default('0.0.0.0'),
  SETU_PORT: z.coerce.number().int().min(1).max(65535).default(8080),
  SETU_LOG_LEVEL: z.enum(LOG_LEVELS).default('info'),
});

export type LogLevel = (typeof LOG_LEVELS)[number];

export interface Config {
  readonly host: string;
  readonly port: number;
  readonly logLevel: LogLevel;
}

/** Reads and validates the configuration. Throws with a readable message on invalid values. */
export function loadConfig(env: Record<string, string | undefined> = process.env): Config {
  const parsed = EnvSchema.safeParse(env);
  if (!parsed.success) {
    throw new Error(`Invalid configuration:\n${z.prettifyError(parsed.error)}`);
  }
  return {
    host: parsed.data.SETU_HOST,
    port: parsed.data.SETU_PORT,
    logLevel: parsed.data.SETU_LOG_LEVEL,
  };
}
