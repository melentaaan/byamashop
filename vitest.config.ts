import { defineConfig } from 'vitest/config';

export default defineConfig({
  test: {
    include: ['src/**/*.test.ts', 'tests/unit/**/*.test.ts', 'netlify/**/*.test.ts'],
    environment: 'node',
    // les tests unitaires s'appuient sur le catalogue illustré (jeu d'essai)
    env: { VITE_DEMO_CATALOG: 'illustrated' },
  },
});
