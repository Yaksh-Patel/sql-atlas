import { readdirSync, readFileSync, statSync } from 'node:fs';
import { join } from 'node:path';
import { describe, expect, it } from 'vitest';

// Svelte transitions run in JS, out of reach of base.css's reduced-motion rule, so every
// transition directive must take its duration (and delay) through ms() from motion.ts.

function svelteFiles(dir: string): string[] {
	return readdirSync(dir).flatMap((name) => {
		const path = join(dir, name);
		if (statSync(path).isDirectory()) return svelteFiles(path);
		return name.endsWith('.svelte') ? [path] : [];
	});
}

const directive = /\b(?:transition|in|out|animate):[a-z]+(?:=\{\{([^}]*)\}\})?/g;

describe('Svelte transitions respect prefers-reduced-motion', () => {
	for (const file of svelteFiles('src')) {
		const source = readFileSync(file, 'utf8');
		for (const m of source.matchAll(directive)) {
			it(`${file}: ${m[0].slice(0, 60)}`, () => {
				expect(m[1], 'give the transition explicit options').toBeDefined();
				for (const key of ['duration', 'delay']) {
					const value = m[1].match(new RegExp(`${key}:\\s*([^,]+)`))?.[1].trim();
					if (key === 'duration') expect(value, 'set a duration').toBeDefined();
					if (value) expect(value, `${key} must go through ms()`).toMatch(/^ms\(/);
				}
			});
		}
	}
});
