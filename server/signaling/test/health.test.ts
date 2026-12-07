import { afterAll, describe, expect, it } from 'vitest';

import { buildApp } from '../src/app.ts';

describe('GET /health', () => {
  const app = buildApp();

  afterAll(async () => {
    await app.close();
  });

  it('returns 200 with status ok and no caching', async () => {
    const response = await app.inject({ method: 'GET', url: '/health' });

    expect(response.statusCode).toBe(200);
    expect(response.json()).toEqual({ status: 'ok' });
    expect(response.headers['cache-control']).toBe('no-store');
  });

  it('returns 404 for unknown routes', async () => {
    const response = await app.inject({ method: 'GET', url: '/does-not-exist' });

    expect(response.statusCode).toBe(404);
  });
});

describe('real HTTP listener', () => {
  const app = buildApp();

  afterAll(async () => {
    await app.close();
  });

  it('serves /health over TCP', async () => {
    const address = await app.listen({ host: '127.0.0.1', port: 0 });

    const response = await fetch(`${address}/health`);

    expect(response.status).toBe(200);
    expect(await response.json()).toEqual({ status: 'ok' });
  });
});
