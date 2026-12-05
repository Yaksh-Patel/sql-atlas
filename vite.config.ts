import { defineConfig } from 'vitest/config';
import adapter from '@sveltejs/adapter-static';
import { sveltekit } from '@sveltejs/kit/vite';

/** BASE_PATH must be '' or '/name' (leading slash, no trailing slash). */
function basePath(raw: string | undefined): '' | `/${string}` {
	const value = (raw ?? '').trim().replace(/\/+$/, '');
	if (value === '') return '';
	if (!value.startsWith('/')) throw new Error(`BASE_PATH must start with '/': got '${raw}'`);
	return value as `/${string}`;
}

export default defineConfig({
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
			// '/sql-atlas' on github.io (set by CI), '' locally and on a custom domain later.
			paths: { base: basePath(process.env.BASE_PATH) }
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
