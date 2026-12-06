import { statSync } from 'node:fs';
import { createRequire } from 'node:module';
import { defineConfig } from 'vitest/config';
import adapter from '@sveltejs/adapter-static';
import { sveltekit } from '@sveltejs/kit/vite';
import { normalizeBase } from './src/lib/site.ts';

// '/sql-atlas' on github.io (set by CI), '' locally and on a custom domain later.
const base = normalizeBase(process.env.BASE_PATH);

/**
 * Raw sizes of the engine files, for the download progress bar: GitHub Pages gzips them, so the
 * browser can't learn the raw size from Content-Length (engine/client.svelte.ts).
 */
function engineBytes() {
	const require = createRequire(import.meta.url);
	const size = (f: string) => statSync(require.resolve(`@electric-sql/pglite/${f}`)).size;
	return { wasm: size('pglite.wasm'), data: size('pglite.data'), initdb: size('initdb.wasm') };
}

export default defineConfig({
	define: {
		__ENGINE_BYTES__: JSON.stringify(engineBytes()),
		// For absolute URLs in <head> (PageMeta.svelte): Kit 3's resolve() is relative while prerendering.
		__BASE_PATH__: JSON.stringify(base)
	},
	// The engine runs in a module worker (engine/worker.ts). PGlite finds its .wasm/.data files
	// relative to its own module, which pre-bundling would break.
	worker: { format: 'es' },
	optimizeDeps: { exclude: ['@electric-sql/pglite'] },
	plugins: [
		sveltekit({
			compilerOptions: {
				// Force runes mode for the project, except for libraries. Can be removed in svelte 6.
				runes: ({ filename }) =>
					filename.split(/[/\\]/).includes('node_modules') ? undefined : true
			},
			// Static site for GitHub Pages. 404.html is the fallback page Pages serves for unknown
			// paths; it boots the client router, which renders +error.svelte.
			adapter: adapter({ fallback: '404.html' }),
			paths: { base }
		})
	],
	test: {
		expect: { requireAssertions: true },
		projects: [
			{
				extends: './vite.config.ts',
				test: {
					name: 'server',
					environment: 'node',
					include: ['src/**/*.{test,spec}.{js,ts}', 'tools/**/*.{test,spec}.ts'],
					exclude: ['src/**/*.svelte.{test,spec}.{js,ts}'],
					testTimeout: 60_000
				}
			}
		]
	}
});
