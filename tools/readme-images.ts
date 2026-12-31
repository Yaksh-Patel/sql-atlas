/**
 * npx tsx tools/readme-images.ts [--check]
 *
 * Draws the README's two charts and fills in its counts, so neither can be typed by hand:
 *   docs/img/problems-{light,dark}.svg   one square per problem, by difficulty
 *   docs/img/traps-{light,dark}.svg      which tests catch each known wrong answer of one problem
 *   README.md                            the text between `<!--gen:key-->` and `<!--/gen-->`
 * Everything is read from problems/, and the trap chart runs that problem's real build (PGlite).
 * Run it after adding a problem. `--check` writes nothing and exits 1 if anything is out of date
 * (tools/readme-images.test.ts runs it).
 */
import { existsSync, mkdirSync, mkdtempSync, readFileSync, rmSync, symlinkSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join, resolve } from 'node:path';
import satori from 'satori';
import { buildProblems } from './lib/build';
import { loadFonts } from './lib/og';
import { listProblemDirs, loadTaxonomy, readProblem, type Issue, type ProblemSource } from './lib/source';

/** The problem in the trap chart (the workspace screenshot shows the same one). */
const TRAP_PROBLEM = '0002-top-two-products-per-category';
const WIDTH = 640;
const check = process.argv.includes('--check');

// Theme tokens from src/lib/styles/tokens.css.
const THEMES = {
	light: { text: '#0c1317', muted: '#56676f', empty: '#b9c4cb', accent: '#00786a', onAccent: '#ffffff', easy: '#117036', medium: '#8c5600', hard: '#b32f33' },
	dark: { text: '#e5ecef', muted: '#94a3ac', empty: '#4b5b64', accent: '#33d6bb', onAccent: '#05110f', easy: '#5bd68a', medium: '#edb54a', hard: '#f2777a' }
} as const;
type Theme = (typeof THEMES)[keyof typeof THEMES];

type Child = Node | string;
interface Node {
	type: string;
	props: Record<string, unknown>;
}
const h = (style: Record<string, string | number>, ...children: Child[]): Node => ({
	type: 'div',
	props: { style: { display: 'flex', ...style }, children }
});

function fail(issues: Issue[]): never {
	for (const i of issues) console.error(`✗ ${i.file}: ${i.message}`);
	process.exit(1);
}

// ---- Read the problems ----

const issues: Issue[] = [];
const taxonomy = loadTaxonomy('problems/_taxonomy.yaml', issues);
if (!taxonomy) fail(issues);
const problems: ProblemSource[] = [];
for (const dir of listProblemDirs('problems', issues)) {
	const p = await readProblem(dir, taxonomy, 'problems/_domains', issues);
	if (p) problems.push(p);
}
if (issues.length) fail(issues);

const levels = taxonomy.difficulties.map((d) => ({
	slug: d.slug,
	label: d.label,
	count: problems.filter((p) => p.fm.difficulty === d.slug).length
}));
const topics = taxonomy.categories
	.map((c) => ({ label: c.label, count: problems.filter((p) => p.fm.categories.includes(c.slug)).length }))
	.filter((c) => c.count);
const domains = taxonomy.domains
	.map((d) => ({ label: d.label, count: problems.filter((p) => p.fm.domain === d.slug).length }))
	.filter((d) => d.count);
const range = (ns: number[]) => `${Math.min(...ns)}–${Math.max(...ns)}`;
const list = (xs: { label: string; count: number }[]) =>
	[...xs].sort((a, b) => b.count - a.count).map((x) => `${x.label} (${x.count})`).join(' · ');

// ---- Which tests catch each trap ----

const tmp = mkdtempSync(join(tmpdir(), 'sql-atlas-readme-'));
symlinkSync(resolve('problems', TRAP_PROBLEM), join(tmp, TRAP_PROBLEM));
const report = await buildProblems({ problemsDir: tmp, outDir: null, maxQueryMs: Infinity }).finally(() =>
	rmSync(tmp, { recursive: true, force: true })
);
if (report.errors.length) fail(report.errors);
const { catches } = report.summaries[0];
const shown = problems.find((p) => p.folder === TRAP_PROBLEM)!;

// ---- Charts ----

function problemsChart(t: Theme): Node {
	return h(
		{ flexDirection: 'column', width: WIDTH, gap: 20, padding: '4px 0' },
		...levels.map((l) =>
			h(
				{ flexDirection: 'column', gap: 8 },
				h(
					{ fontFamily: 'IBM Plex Sans', fontSize: 25, fontWeight: 600, color: t.text, gap: 10 },
					h({ color: t[l.slug] }, l.label),
					String(l.count)
				),
				h(
					{ flexWrap: 'wrap', gap: 5 },
					...Array.from({ length: l.count }, () => h({ width: 19, height: 19, borderRadius: 4, background: t[l.slug] }))
				)
			)
		)
	);
}

const tick = (t: Theme): Node => ({
	type: 'svg',
	props: {
		width: 24,
		height: 24,
		viewBox: '0 0 24 24',
		children: [
			{ type: 'rect', props: { width: 24, height: 24, rx: 5, fill: t.accent } },
			{ type: 'path', props: { d: 'M6 12.5l4 4 8-9', fill: 'none', stroke: t.onAccent, 'stroke-width': 3 } }
		]
	}
});

function trapsChart(t: Theme): Node {
	const col = 44;
	const cell = (...c: Child[]) => h({ width: col, height: 38, alignItems: 'center', justifyContent: 'center' }, ...c);
	const row = (label: Child, cells: Node[]) =>
		h({ alignItems: 'center', justifyContent: 'space-between', width: WIDTH }, label, h({}, ...cells));
	return h(
		{ flexDirection: 'column', width: WIDTH, fontFamily: 'IBM Plex Sans', fontSize: 22, color: t.text },
		row(
			h({ color: t.muted, fontWeight: 500 }, 'Test'),
			shown.tests.map((x) => cell(h({ color: t.muted, fontWeight: 500 }, String(x.num))))
		),
		...catches.map((c, i) =>
			row(
				h({}, `Wrong answer ${i + 1}`),
				shown.tests.map((x) =>
					cell(c.tests.includes(x.id) ? tick(t) : h({ width: 8, height: 8, borderRadius: 4, background: t.empty }))
				)
			)
		),
		h({ alignItems: 'center', gap: 10, marginTop: 14, color: t.muted }, tick(t), 'This test catches the wrong answer')
	);
}

// ---- README text ----

const picture = (name: string, alt: string) => `

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/img/${name}-dark.svg">
    <source media="(prefers-color-scheme: light)" srcset="docs/img/${name}-light.svg">
    <img src="docs/img/${name}-light.svg" width="${WIDTH}" alt="${alt}">
  </picture>
</p>

`;
const split = levels.map((l) => `${l.count} ${l.label}`).join(', ');
const once = catches.filter((c) => c.tests.length === 1).length;
const gen: Record<string, string> = {
	total: String(problems.length),
	split,
	topics: String(topics.length),
	domains: String(domains.length),
	tests: range(problems.map((p) => p.tests.length)),
	traps: range(problems.map((p) => p.traps.length)),
	'trap-problem': `${shown.fm.title}, with ${shown.tests.length} tests and ${catches.length} known wrong answers. ${once} of them are caught by one test only. The chart doesn't name them, because that would give the answer away`,
	'topic-list': `\n\n**Topics** (a problem can have up to four): ${list(topics)}\n\n**Datasets:** ${list(domains)}\n\n`,
	'problems-chart': picture('problems', `Chart with one square per problem. ${problems.length} problems: ${split}.`),
	'traps-chart': picture(
		'traps',
		`Grid for one problem: ${catches.length} known wrong answers down the side, ${shown.tests.length} tests across the top, and a tick where a test catches the wrong answer. Every row has at least one tick.`
	)
};

// ---- Write, or compare ----

const files = new Map<string, string>();
const fonts = loadFonts();
for (const [theme, t] of Object.entries(THEMES)) {
	for (const [name, node] of [['problems', problemsChart(t)], ['traps', trapsChart(t)]] as const) {
		files.set(`docs/img/${name}-${theme}.svg`, (await satori(node as Parameters<typeof satori>[0], { width: WIDTH, fonts })) + '\n');
	}
}
const used = new Set<string>();
files.set(
	'README.md',
	readFileSync('README.md', 'utf8').replace(/<!--gen:([\w-]+)-->[\s\S]*?<!--\/gen-->/g, (_, key: string) => {
		if (!(key in gen)) throw new Error(`README.md: unknown marker "${key}"`);
		used.add(key);
		return `<!--gen:${key}-->${gen[key]}<!--/gen-->`;
	})
);
const unused = Object.keys(gen).filter((k) => !used.has(k));
if (unused.length) throw new Error(`README.md: missing markers ${unused.join(', ')}`);

const stale = [...files].filter(([f, text]) => !existsSync(f) || readFileSync(f, 'utf8') !== text);
if (check) {
	for (const [f] of stale) console.error(`✗ ${f} is out of date: run npx tsx tools/readme-images.ts`);
	process.exit(stale.length ? 1 : 0);
}
mkdirSync('docs/img', { recursive: true });
for (const [f, text] of stale) writeFileSync(f, text);
console.log(`${problems.length} problems (${split}); ${stale.length} of ${files.size} files changed`);
