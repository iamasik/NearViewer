import { describe, expect, it } from 'vitest';

import { loadConfig } from '../src/config.ts';

describe('loadConfig', () => {
  it('uses safe defaults', () => {
    expect(loadConfig({})).toEqual({ host: '0.0.0.0', port: 8080, logLevel: 'info' });
  });

  it('reads SETU_* variables and ignores unrelated ones', () => {
    const config = loadConfig({
      SETU_HOST: '127.0.0.1',
      SETU_PORT: '9090',
      SETU_LOG_LEVEL: 'debug',
      PATH: '/usr/bin',
    });

    expect(config).toEqual({ host: '127.0.0.1', port: 9090, logLevel: 'debug' });
  });

  it.each(['0', '65536', 'abc', '80.5'])('rejects SETU_PORT=%s', (port) => {
    expect(() => loadConfig({ SETU_PORT: port })).toThrow(/Invalid configuration/);
  });

  it('rejects an unknown log level', () => {
    expect(() => loadConfig({ SETU_LOG_LEVEL: 'loud' })).toThrow(/Invalid configuration/);
  });
});
