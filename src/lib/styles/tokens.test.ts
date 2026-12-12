import { readFileSync } from 'node:fs';
import { describe, expect, it } from 'vitest';

// WCAG 2.x contrast checks for the colour pairs the UI actually uses, in both themes.
// Reads tokens.css itself so the CSS stays the only source of the values.

type Rgb = [number, number, number];
type Theme = Record<string, string>;

const css = readFileSync(new URL('./tokens.css', import.meta.url), 'utf8');

function block(selector: string): Theme {
	const start = css.indexOf(`${selector} {`);
	if (start < 0) throw new Error(`no ${selector} block in tokens.css`);
	const body = css.slice(start, css.indexOf('\n}', start));
	const out: Theme = {};
	for (const m of body.matchAll(/(--[\w-]+):\s*([^;]+);/g)) out[m[1]] = m[2].trim();
	return out;
}

const light = block(':root');
const dark = { ...light, ...block("[data-theme='dark']") };
const themes: [string, Theme][] = [
	['light', light],
	['dark', dark]
];

/** Resolve a token to an opaque colour; translucent colours are blended over `under`. */
function colour(theme: Theme, name: string, under?: Rgb): Rgb {
	let value = theme[name];
	for (let i = 0; value?.startsWith('var('); i++) {
		if (i > 5) throw new Error(`var() loop at ${name}`);
		value = theme[value.slice(4, -1).trim()];
	}
	if (!value) throw new Error(`token ${name} not defined`);
	const hex = value.match(/^#([0-9a-f]{6})$/i);
	if (hex) return [0, 2, 4].map((i) => parseInt(hex[1].slice(i, i + 2), 16)) as Rgb;
	const rgba = value.match(/^rgba\((\d+),\s*(\d+),\s*(\d+),\s*([\d.]+)\)$/);
	if (!rgba) throw new Error(`can't read ${name}: ${value}`);
	const [r, g, b, a] = rgba.slice(1).map(Number);
	const base = under ?? colour(theme, '--surface');
	return [r, g, b].map((v, i) => Math.round(v * a + base[i] * (1 - a))) as Rgb;
}

function luminance([r, g, b]: Rgb): number {
	const lin = (c: number) => {
		const s = c / 255;
		return s <= 0.03928 ? s / 12.92 : ((s + 0.055) / 1.055) ** 2.4;
	};
	return 0.2126 * lin(r) + 0.7152 * lin(g) + 0.0722 * lin(b);
}

function contrast(a: Rgb, b: Rgb): number {
	const [x, y] = [luminance(a), luminance(b)].sort((p, q) => q - p);
	return (x + 0.05) / (y + 0.05);
}

/** Every syntax colour, bracket depths included. */
const SYN = ['keyword', 'string', 'number', 'function', 'operator', 'punct', 'comment', 'bracket-1', 'bracket-2', 'bracket-3'];

/** [foreground, background, minimum ratio]. Backgrounds that are translucent sit on --surface. */
const pairs: [string, string, number][] = [
	['--text', '--bg', 7],
	['--text', '--surface', 7],
	['--text-muted', '--surface', 4.5],
	['--text-muted', '--bg', 4.5],
	// Muted text on a hovered list row: solved titles on the problem list (chunk 21b).
	['--text-muted', '--bg-alt', 4.5],
	// Faint text is still text (legends, empty states, idle tabs): AA for small text, on every
	// background it sits on. The personal site's lighter value failed this (chunk 11).
	['--text-faint', '--surface', 4.5],
	['--text-faint', '--bg', 4.5],
	['--text-faint', '--bg-alt', 4.5],
	['--text-faint', '--code-bg', 4.5],
	['--accent', '--surface', 4.5],
	['--accent', '--bg', 4.5],
	['--accent', '--bg-alt', 4.5], // a hovered list row's title (chunk 21b)
	['--on-accent', '--accent', 4.5],
	// An Accepted submission's test pills turn solid green (chunk 21c).
	['--on-pass', '--pass', 4.5],
	// Difficulty and verdict text, on the page, on cards and on their own pill backgrounds.
	...['easy', 'medium', 'hard', 'pass', 'fail', 'warn'].flatMap(
		(k): [string, string, number][] => [
			[`--${k}`, '--surface', 4.5],
			[`--${k}`, '--bg', 4.5],
			[`--${k}`, `--${k}-soft`, 4.5]
		]
	),
	// Result rows in the diff view.
	['--text', '--diff-missing-bg', 7],
	['--text', '--diff-extra-bg', 7],
	['--text', '--diff-changed-bg', 7],
	// The bookmark star (a graphic: 3:1), on cards, the page and a hovered list row.
	['--star', '--surface', 3],
	['--star', '--bg', 3],
	['--star', '--bg-alt', 3],
	// Editor and code blocks.
	...SYN.map(
		(k): [string, string, number] => [`--syn-${k}`, '--code-bg', 4.5]
	)
];

describe('theme tokens meet WCAG AA', () => {
	for (const [name, theme] of themes) {
		for (const [fg, bg, min] of pairs) {
			it(`${name}: ${fg} on ${bg} ≥ ${min}`, () => {
				const back = colour(theme, bg);
				const ratio = contrast(colour(theme, fg, back), back);
				expect(ratio, `${ratio.toFixed(2)}:1`).toBeGreaterThanOrEqual(min);
			});
		}
	}
});

describe("syntax colours stay readable on the editor's current line", () => {
	// --active-line is translucent and sits on --code-bg (not --surface) inside the editor.
	for (const [name, theme] of themes) {
		for (const k of SYN) {
			it(`${name}: --syn-${k} on the current line ≥ 4.5`, () => {
				const line = colour(theme, '--active-line', colour(theme, '--code-bg'));
				const ratio = contrast(colour(theme, `--syn-${k}`, line), line);
				expect(ratio, `${ratio.toFixed(2)}:1`).toBeGreaterThanOrEqual(4.5);
			});
		}
	}
});

describe('syntax colours stay legible on a selection', () => {
	// --selection is translucent and drawn over --code-bg. Selected text is a passing state that
	// WCAG 1.4.3 doesn't cover (editors trade some contrast for a visible selection), so the bar
	// is 3:1, the large-text minimum. It caps how strong the selection can get: it was raised to
	// this after Yaksh found one-word selections hard to see (2026-12-06).
	for (const [name, theme] of themes) {
		for (const k of SYN) {
			it(`${name}: --syn-${k} on --selection ≥ 3`, () => {
				const sel = colour(theme, '--selection', colour(theme, '--code-bg'));
				const ratio = contrast(colour(theme, `--syn-${k}`, sel), sel);
				expect(ratio, `${ratio.toFixed(2)}:1`).toBeGreaterThanOrEqual(3);
			});
		}
	}
});

describe('pills stay readable on a hovered row', () => {
	// Hovered list rows and submission rows turn --bg-alt; a pill's translucent background then
	// blends over that, not over --surface (axe caught 4.4:1 in light mode, chunk 11).
	for (const [name, theme] of themes) {
		for (const k of ['easy', 'medium', 'hard', 'pass', 'fail', 'warn']) {
			it(`${name}: --${k} on --${k}-soft over --bg-alt ≥ 4.5`, () => {
				const back = colour(theme, `--${k}-soft`, colour(theme, '--bg-alt'));
				const ratio = contrast(colour(theme, `--${k}`, back), back);
				expect(ratio, `${ratio.toFixed(2)}:1`).toBeGreaterThanOrEqual(4.5);
			});
		}
	}
});

describe('difficulty colours stay apart from the accent', () => {
	for (const [name, theme] of themes) {
		it(`${name}: easy and accent differ in hue`, () => {
			const hue = ([r, g, b]: Rgb) => {
				const max = Math.max(r, g, b);
				const min = Math.min(r, g, b);
				const d = max - min;
				if (d === 0) return 0;
				if (max === r) return (60 * ((g - b) / d) + 360) % 360;
				if (max === g) return 60 * ((b - r) / d) + 120;
				return 60 * ((r - g) / d) + 240;
			};
			const gap = Math.abs(hue(colour(theme, '--easy')) - hue(colour(theme, '--accent')));
			expect(gap).toBeGreaterThanOrEqual(20);
		});
	}
});

describe('indentation guides', () => {
	// Guides are decorative (the indentation itself shows the structure), so WCAG 1.4.11's 3:1
	// doesn't bind them. They must still show on the editor background, the block around the
	// cursor must stand out from the rest, and neither may compete with faint text.
	for (const [name, theme] of themes) {
		const bg = colour(theme, '--code-bg');
		const ratio = (k: string) => contrast(colour(theme, k, bg), bg);
		it(`${name}: guide visible, active guide stronger, both below --text-faint`, () => {
			expect(ratio('--indent-guide')).toBeGreaterThanOrEqual(1.15);
			expect(ratio('--indent-guide-active')).toBeGreaterThanOrEqual(1.8);
			expect(ratio('--indent-guide-active')).toBeGreaterThan(ratio('--indent-guide') + 0.4);
			expect(ratio('--indent-guide-active')).toBeLessThan(ratio('--text-faint'));
		});
	}
});
