import Fastify, { type FastifyInstance, type FastifyServerOptions } from 'fastify';

export interface AppOptions {
  /** Fastify (pino) logger options; `false` disables logging (the default, used by tests). */
  readonly logger?: FastifyServerOptions['logger'];
}

/** Signaling messages are small. P6 adds per-message limits for WebSocket frames. */
const BODY_LIMIT_BYTES = 16 * 1024;

const healthResponseSchema = {
  type: 'object',
  properties: { status: { type: 'string' } },
  required: ['status'],
  additionalProperties: false,
} as const;

/** Builds the HTTP app without listening, so tests can use `app.inject()`. */
export function buildApp(options: AppOptions = {}): FastifyInstance {
  const app = Fastify({
    logger: options.logger ?? false,
    bodyLimit: BODY_LIMIT_BYTES,
  });

  // Health checks run every few seconds (Docker, Caddy, monitors): keep them out of the info log.
  const healthOptions = { logLevel: 'warn', schema: { response: { 200: healthResponseSchema } } } as const;
  app.get('/health', healthOptions, async (_request, reply) => {
    void reply.header('cache-control', 'no-store');
    return { status: 'ok' };
  });

  return app;
}
