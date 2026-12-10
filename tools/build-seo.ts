/**
 * npm run build:seo [-- --data <dir>] [--out <dir>]
 *
 * Runs before `vite build` (part of build:site). Reads the compiled problem index (default
 * static/data/index.json, from build:problems) and writes, under --out (default static/):
 *   og/<slug>.png   one 1200×630 Open Graph card per problem
 *   og/site.png     the card for every other page
 *   sitemap.xml     home, list, plans, about, every plan and every problem, as absolute URLs
 * All three are build outputs (gitignored). URLs use SITE_ORIGIN (src/lib/site.ts) and
 * BASE_PATH, the same variable vite.config.ts reads, so run it with the deploy's BASE_PATH.
 */
import { mkdirSync, readFileSync, rmSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';
import { parseArgs } from 'node:util';
import { loadFonts, problemCard, renderPng, siteCard } from './lib/og';
import { normalizeBase, ogImagePath, pageUrl, sitemapXml } from '../src/lib/site';
import type { ProblemIndex } from '../src/lib/problems/types';

const { values } = parseArgs({
	options: {
		data: { type: 'string', default: 'static/data' },
		out: { type: 'string', default: 'static' }
	}
});

const t0 = performance.now();
const base = normalizeBase(process.env.BASE_PATH);
const index = JSON.parse(readFileSync(join(values.data, 'index.json'), 'utf8')) as ProblemIndex;
const catLabel = new Map(index.categories.map((c) => [c.slug, c.label]));
const home = new URL(pageUrl(base, '/'));
const host = `${home.host}${home.pathname}`.replace(/\/$/, '');

// Start clean, so a renamed problem leaves no stale card behind.
const ogDir = join(values.out, 'og');
rmSync(ogDir, { recursive: true, force: true });
mkdirSync(ogDir, { recursive: true });

const fonts = loadFonts();
const count = (d: string) => index.problems.filter((p) => p.difficulty === d).length;
const jobs: [string, ReturnType<typeof siteCard>][] = [
	[
		ogImagePath(),
		siteCard(
			{
				problems: index.problems.length,
				byDifficulty: { easy: count('easy'), medium: count('medium'), hard: count('hard') }
			},
			host
		)
	],
	...index.problems.map(
		(p) =>
			[
				ogImagePath(p.slug),
				problemCard(
					{
						id: p.id,
						title: p.title,
						difficulty: p.difficulty,
						categories: p.categories.map((c) => catLabel.get(c) ?? c)
					},
					host
				)
			] as [string, ReturnType<typeof siteCard>]
	)
];
for (const [path, card] of jobs) writeFileSync(join(values.out, path), await renderPng(card, fonts));

writeFileSync(
	join(values.out, 'sitemap.xml'),
	sitemapXml(
		base,
		index.problems.map((p) => p.slug),
		undefined,
		index.plans.map((p) => p.slug)
	)
);

const secs = ((performance.now() - t0) / 1000).toFixed(1);
console.log(`${jobs.length} Open Graph images + sitemap.xml (base '${base}') in ${secs} s → ${values.out}/`);
