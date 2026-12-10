import { describe, expect, it } from 'vitest';
import {
	absoluteUrl,
	normalizeBase,
	ogImagePath,
	ogImageUrl,
	pageUrl,
	SITE_ORIGIN,
	sitemapRoutes,
	sitemapXml
} from './site';

describe('normalizeBase', () => {
	it('accepts empty and /name, trims trailing slashes', () => {
		expect(normalizeBase(undefined)).toBe('');
		expect(normalizeBase('  ')).toBe('');
		expect(normalizeBase('/')).toBe('');
		expect(normalizeBase('/sql-atlas/')).toBe('/sql-atlas');
	});
	it('rejects a base without a leading slash', () => {
		expect(() => normalizeBase('sql-atlas')).toThrow(/must start with/);
	});
});

describe('URLs', () => {
	it('builds absolute page URLs with a trailing slash', () => {
		expect(pageUrl('/sql-atlas', '/')).toBe(`${SITE_ORIGIN}/sql-atlas/`);
		expect(pageUrl('/sql-atlas', '/problems')).toBe(`${SITE_ORIGIN}/sql-atlas/problems/`);
		expect(pageUrl('', '/about/')).toBe(`${SITE_ORIGIN}/about/`);
		expect(pageUrl('', '/', 'https://example.com/')).toBe('https://example.com/');
	});
	it('prefixes a pathname with the origin', () => {
		expect(absoluteUrl('/sql-atlas/problems/x/')).toBe(`${SITE_ORIGIN}/sql-atlas/problems/x/`);
		expect(() => absoluteUrl('problems/')).toThrow();
	});
	it('points og images at /og/<slug>.png, or the site image', () => {
		expect(ogImagePath('top-two-products')).toBe('/og/top-two-products.png');
		expect(ogImagePath()).toBe('/og/site.png');
		expect(ogImageUrl('/sql-atlas', 'a-b')).toBe(`${SITE_ORIGIN}/sql-atlas/og/a-b.png`);
		expect(() => ogImagePath('../x')).toThrow();
	});
});

describe('sitemap', () => {
	it('lists home, list, plans, about, every plan and every problem, but not /progress/', () => {
		const routes = sitemapRoutes(['a', 'b'], ['basics']);
		expect(routes).toEqual(['/', '/problems/', '/plans/', '/about/', '/plans/basics/', '/problems/a/', '/problems/b/']);
		expect(routes).not.toContain('/progress/');
	});
	it('writes absolute URLs under the base path', () => {
		const xml = sitemapXml('/sql-atlas', ['first-problem']);
		expect(xml.startsWith('<?xml version="1.0" encoding="UTF-8"?>\n<urlset')).toBe(true);
		expect(xml).toContain(`<loc>${SITE_ORIGIN}/sql-atlas/</loc>`);
		expect(xml).toContain(`<loc>${SITE_ORIGIN}/sql-atlas/problems/first-problem/</loc>`);
		expect(xml.match(/<url>/g)).toHaveLength(5);
		expect(xml.trimEnd().endsWith('</urlset>')).toBe(true);
	});
});
