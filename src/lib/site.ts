/**
 * Where the site lives, for absolute URLs: canonical links, Open Graph tags and the sitemap.
 * Pure (no `$app/*` imports), so vite.config.ts and the build tools can use it too.
 *
 * The custom domain (PLAN chunk 13) is a one-line change to SITE_ORIGIN; the base path comes
 * from BASE_PATH at build time ('/sql-atlas' on github.io, '' on a domain of its own).
 */
export const SITE_ORIGIN = 'https://yaksh-patel.github.io';
export const SITE_NAME = 'SQL Atlas';

/** Open Graph image size (the 1.91:1 card every major preview renders). */
export const OG_IMAGE = { width: 1200, height: 630 } as const;

/** BASE_PATH must be '' or '/name' (leading slash, no trailing slash). */
export function normalizeBase(raw: string | undefined): '' | `/${string}` {
	const value = (raw ?? '').trim().replace(/\/+$/, '');
	if (value === '') return '';
	if (!value.startsWith('/')) throw new Error(`BASE_PATH must start with '/': got '${raw}'`);
	return value as `/${string}`;
}

/** `origin` + a pathname that already includes the base path, e.g. page.url.pathname. */
export function absoluteUrl(pathname: string, origin: string = SITE_ORIGIN): string {
	if (!pathname.startsWith('/')) throw new Error(`Expected a pathname starting with '/': '${pathname}'`);
	return `${origin.replace(/\/+$/, '')}${pathname}`;
}

/** Absolute URL of a page: base + route, with the trailing slash every page has. */
export function pageUrl(base: string, route: string, origin: string = SITE_ORIGIN): string {
	const path = `${base}${route}`.replace(/\/*$/, '/');
	return absoluteUrl(path, origin);
}

/** Path of a generated Open Graph image under the base path (tools/build-seo.ts writes them). */
export function ogImagePath(slug?: string): string {
	if (slug !== undefined && !/^[a-z0-9-]+$/.test(slug)) throw new Error(`Bad slug '${slug}'`);
	return `/og/${slug ?? 'site'}.png`;
}

export function ogImageUrl(base: string, slug?: string, origin: string = SITE_ORIGIN): string {
	return absoluteUrl(`${base}${ogImagePath(slug)}`, origin);
}

/** Routes worth indexing. `/progress/` is browser-local data, so it is left out (and noindex). */
export function sitemapRoutes(slugs: readonly string[], planSlugs: readonly string[] = []): string[] {
	return [
		'/',
		'/problems/',
		'/plans/',
		'/about/',
		...planSlugs.map((s) => `/plans/${s}/`),
		...slugs.map((s) => `/problems/${s}/`)
	];
}

const xmlEscape = (s: string) =>
	s.replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;').replace(/"/g, '&quot;');

export function sitemapXml(
	base: string,
	slugs: readonly string[],
	origin: string = SITE_ORIGIN,
	planSlugs: readonly string[] = []
): string {
	const urls = sitemapRoutes(slugs, planSlugs).map((r) => `\t<url><loc>${xmlEscape(pageUrl(base, r, origin))}</loc></url>`);
	return [
		'<?xml version="1.0" encoding="UTF-8"?>',
		'<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">',
		...urls,
		'</urlset>',
		''
	].join('\n');
}
