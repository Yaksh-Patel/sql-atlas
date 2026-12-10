// Chunk 11: canonical / Open Graph / Twitter tags, the generated preview images and the sitemap
// (tools/build-seo.ts, src/lib/components/PageMeta.svelte). The suite serves the build under
// /sql-atlas, the same base as github.io, so the absolute URLs match production.
import { readFileSync } from 'node:fs';
import { expect, test, type Page } from '@playwright/test';
import type { ProblemIndex } from '../src/lib/problems/types';
import { SITE_ORIGIN } from '../src/lib/site';

const BASE = '/sql-atlas';
const index = JSON.parse(readFileSync('static/data/index.json', 'utf8')) as ProblemIndex;
const first = [...index.problems].sort((a, b) => a.id - b.id)[0];
const pageUrl = `${SITE_ORIGIN}${BASE}/problems/${first.slug}/`;

/** A head meta tag's content, or null when the tag is absent (no auto-wait). */
const meta = (page: Page, key: string) =>
	page.evaluate(
		(k) =>
			document.head
				.querySelector(`meta[property="${k}"], meta[name="${k}"]`)
				?.getAttribute('content') ?? null,
		key
	);

test('a problem page has canonical, Open Graph and Twitter tags', async ({ page, request }) => {
	await page.goto(`problems/${first.slug}/`, { waitUntil: 'domcontentloaded' });

	await expect(page.locator('head link[rel="canonical"]')).toHaveAttribute('href', pageUrl);
	expect(await meta(page, 'og:url')).toBe(pageUrl);
	expect(await meta(page, 'og:type')).toBe('article');
	expect(await meta(page, 'og:site_name')).toBe('SQL Atlas');
	expect(await meta(page, 'og:title')).toContain(first.title);
	expect(await meta(page, 'og:description')).toContain(first.title);
	expect(await meta(page, 'og:image:width')).toBe('1200');
	expect(await meta(page, 'og:image:height')).toBe('630');
	expect(await meta(page, 'og:image:alt')).toContain(first.title);
	expect(await meta(page, 'twitter:card')).toBe('summary_large_image');
	expect(await meta(page, 'robots')).toBeNull();

	const image = await meta(page, 'og:image');
	expect(image).toBe(`${SITE_ORIGIN}${BASE}/og/${first.slug}.png`);
	expect(await meta(page, 'twitter:image')).toBe(image);

	// Crawlers read the prerendered HTML, not the hydrated page.
	const html = await (await request.get(`problems/${first.slug}/`)).text();
	expect(html).toContain(`href="${pageUrl}"`);
	expect(html).toContain(`content="${image}"`);

	// The image is served from the build (same path, local host).
	const res = await request.get(new URL(image!).pathname);
	expect(res.status()).toBe(200);
	expect(res.headers()['content-type']).toContain('image/png');
});

test('other pages use the site image; /progress/ is noindex', async ({ page, request }) => {
	await page.goto('about/', { waitUntil: 'domcontentloaded' });
	await expect(page.locator('head link[rel="canonical"]')).toHaveAttribute(
		'href',
		`${SITE_ORIGIN}${BASE}/about/`
	);
	const image = await meta(page, 'og:image');
	expect(image).toBe(`${SITE_ORIGIN}${BASE}/og/site.png`);
	const res = await request.get(new URL(image!).pathname);
	expect(res.status()).toBe(200);
	expect(res.headers()['content-type']).toContain('image/png');

	await page.goto('progress/', { waitUntil: 'domcontentloaded' });
	expect(await meta(page, 'robots')).toBe('noindex');
});

test('sitemap.xml lists home, list, plans, about, every plan and every problem', async ({ request }) => {
	const res = await request.get('sitemap.xml');
	expect(res.status()).toBe(200);
	const xml = await res.text();
	const locs = [...xml.matchAll(/<loc>([^<]+)<\/loc>/g)].map((m) => m[1]);
	for (const route of ['', 'problems/', 'plans/', 'about/']) expect(locs).toContain(`${SITE_ORIGIN}${BASE}/${route}`);
	for (const p of index.plans) expect(locs).toContain(`${SITE_ORIGIN}${BASE}/plans/${p.slug}/`);
	for (const p of index.problems) expect(locs).toContain(`${SITE_ORIGIN}${BASE}/problems/${p.slug}/`);
	expect(locs).toHaveLength(index.problems.length + index.plans.length + 4);
	expect(locs.some((l) => l.includes('/progress/'))).toBe(false);
});
