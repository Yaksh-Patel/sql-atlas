import { readFileSync } from 'node:fs';
import { expect, test, type Locator, type Page } from '@playwright/test';
import type { ProblemIndex } from '../src/lib/problems/types';

// Expectations come from the compiled index, so these tests hold as problems are added.
const index = JSON.parse(readFileSync('static/data/index.json', 'utf8')) as ProblemIndex;
const label = (slug: string) => index.categories.find((c) => c.slug === slug)!.label;

const rows = (page: Page) => page.locator('.body [role="row"]');
const chip = (page: Page, name: string) =>
	page.getByRole('group', { name: 'Difficulty' }).getByRole('button', { name });

async function open(page: Page, query = '') {
	await page.goto(`problems/${query}`);
	// Set once hydrated and the query has been read.
	await expect(page.locator('section[data-ready]')).toBeVisible();
}

test('Medium + Hard + Joins survives a reload', async ({ page }) => {
	const expected = index.problems.filter(
		(p) => ['medium', 'hard'].includes(p.difficulty) && p.categories.includes('joins')
	);
	expect(expected.length, 'the pilot set should have a medium/hard joins problem').toBeGreaterThan(0);

	await open(page);
	await expect(rows(page)).toHaveCount(index.problems.length);

	await chip(page, /^Medium/).click();
	await chip(page, /^Hard/).click();
	await page.getByRole('button', { name: /^Category/ }).click();
	await page.getByRole('checkbox', { name: new RegExp(`^${label('joins')}\\b`) }).check();
	await page.keyboard.press('Escape');

	await expect(page).toHaveURL(/\?difficulty=medium,hard&cat=joins$/);
	await expect(rows(page)).toHaveCount(expected.length);

	const check = async () => {
		await expect(rows(page)).toHaveCount(expected.length);
		for (const p of expected) await expect(page.getByRole('link', { name: p.title })).toBeVisible();
		await expect(chip(page, /^Medium/)).toHaveAttribute('aria-pressed', 'true');
		await expect(chip(page, /^Hard/)).toHaveAttribute('aria-pressed', 'true');
		await expect(chip(page, /^Easy/)).toHaveAttribute('aria-pressed', 'false');
		await expect(page.getByRole('button', { name: `Remove filter ${label('joins')}` })).toBeVisible();
	};
	await check();
	await page.reload();
	await check();
});

test('a compact top: title and summary on one line, filters on one, the count in the table header', async ({ page }) => {
	// Critique #8 (chunk 21c). Geometry, not pixels: what shares a line, and roughly where the table starts.
	const box = async (l: Locator) => (await l.boundingBox())!;
	const middle = async (l: Locator) => {
		const b = await box(l);
		return b.y + b.height / 2;
	};
	const total = index.problems.length;
	await page.setViewportSize({ width: 1280, height: 800 });
	await open(page);

	// No kicker; the heading and the solved summary share a line.
	await expect(page.locator('.kicker')).toHaveCount(0);
	expect(Math.abs((await middle(page.locator('h1'))) - (await middle(page.locator('.summary'))))).toBeLessThan(8);

	// Search · Easy/Medium/Hard · Category · Domain · Status · Sort · Random: one line at 1280.
	const search = page.getByRole('searchbox', { name: 'Search problems' });
	const filters = [
		page.getByRole('button', { name: /^Category/ }),
		page.getByRole('button', { name: /^Domain/ }),
		page.getByRole('button', { name: /^Status/ }),
		page.getByRole('combobox', { name: /^Sort/ }),
		page.getByRole('button', { name: 'Random' })
	];
	const firstLine = [search, chip(page, /^Easy/), chip(page, /^Medium/), chip(page, /^Hard/)];
	const line = await middle(search);
	for (const c of [...firstLine, ...filters]) expect(Math.abs((await middle(c)) - line)).toBeLessThan(4);

	// The count is the table header's left cell, before the Title column; no filter row when unfiltered.
	const count = page.locator('[data-shown]');
	await expect(count).toHaveText(`${total} problems`);
	const head = await box(page.locator('.row.head'));
	const c = await box(count);
	expect(c.y).toBeGreaterThanOrEqual(head.y - 1);
	expect(c.y + c.height).toBeLessThanOrEqual(head.y + head.height + 1);
	const title = await box(page.locator('.row.head').getByRole('columnheader', { name: 'Title' }));
	expect(c.x + c.width).toBeLessThan(title.x + 8);
	await expect(page.getByRole('button', { name: 'Clear all' })).toHaveCount(0);

	// The table starts high and rows are ~44 px, so 12+ rows show at 1280×800.
	expect((await box(page.locator('.table'))).y).toBeLessThan(240);
	const row = await box(rows(page).first());
	expect(row.height).toBeGreaterThanOrEqual(43);
	expect(row.height).toBeLessThanOrEqual(45);

	// Filtered: shown "n of 107", read "n problems of 107"; the chips' row appears above the table.
	const hard = index.problems.filter((p) => p.difficulty === 'hard');
	await chip(page, /^Hard/).click();
	await expect(count).toHaveText(`${hard.length} problems of ${total}`);
	await expect(count.locator('.visually-hidden')).toHaveText('problems');
	await expect(page.getByRole('button', { name: 'Remove filter Hard' })).toBeVisible();
	await expect(page.getByRole('button', { name: 'Clear all' })).toBeVisible();

	// At 1024 the filters wrap to a second line, search and difficulty staying on the first.
	await page.setViewportSize({ width: 1024, height: 768 });
	const line1 = await middle(search);
	for (const c of firstLine) expect(Math.abs((await middle(c)) - line1)).toBeLessThan(4);
	const line2 = await middle(filters[0]);
	expect(line2).toBeGreaterThan(line1 + 20);
	for (const c of filters) expect(Math.abs((await middle(c)) - line2)).toBeLessThan(4);
});

test('clicking an option’s text toggles it and keeps the panel open', async ({ page }) => {
	await open(page);
	for (const name of ['Category', 'Domain', 'Status']) {
		await page.getByRole('button', { name: new RegExp(`^${name}`) }).click();
		const panel = page.getByRole('group', { name: `${name} filter` });
		const option = panel.locator('label').first();
		await option.locator('.text').click();
		await expect(panel, `${name} stays open`).toBeVisible();
		await expect(option.getByRole('checkbox'), `${name} first option checked`).toBeChecked();
		await option.locator('.count').click(); // the count is part of the option too
		await expect(option.getByRole('checkbox')).not.toBeChecked();
		await expect(panel).toBeVisible();

		// Leaving still closes it: Tab past the last control, and a press outside.
		await page.locator('h1').click();
		await expect(panel).toBeHidden();
	}
	await page.getByRole('button', { name: /^Status/ }).click();
	const panel = page.getByRole('group', { name: 'Status filter' });
	await panel.getByRole('checkbox').last().focus();
	await page.keyboard.press('Tab');
	await expect(panel).toBeHidden();
});

test('a bare /problems reopens the last filters', async ({ page }) => {
	await open(page, '?difficulty=easy');
	await chip(page, /^Hard/).click();
	await expect(page).toHaveURL(/\?difficulty=easy,hard$/);

	await page.goto('about/');
	await page.getByRole('navigation', { name: 'Primary' }).getByRole('link', { name: 'Problems' }).click();
	await expect(page).toHaveURL(/\/problems\/\?difficulty=easy,hard$/);
	await expect(chip(page, /^Easy/)).toHaveAttribute('aria-pressed', 'true');
});

test('search, empty state and Clear all', async ({ page }) => {
	await open(page);
	const first = index.problems[0];
	await page.getByRole('searchbox', { name: 'Search problems' }).fill(first.title);
	await expect(page).toHaveURL(/\?q=/);
	await expect(rows(page)).toHaveCount(1);

	await page.getByRole('searchbox', { name: 'Search problems' }).fill('zzz-no-such-problem');
	await expect(page.getByText('No problems match.')).toBeVisible();
	await expect(rows(page)).toHaveCount(0);
	// The query that found nothing, in the 404's voice (chunk 21b).
	await expect(page.locator('.empty [data-zero-rows]')).toContainText("WHERE title ILIKE '%zzz-no-such-problem%';");
	await expect(page.locator('.empty [data-zero-rows]')).toContainText('(0 rows)');
	await expect(page.getByRole('button', { name: 'Random' })).toBeDisabled();

	await page.getByRole('button', { name: 'Clear filters' }).click();
	await expect(rows(page)).toHaveCount(index.problems.length);
	await expect(page.getByRole('searchbox', { name: 'Search problems' })).toHaveValue('');
	await expect(page).toHaveURL(/\/problems\/$/);
});

test('rows show two categories and "+n", solved titles step back', async ({ page }) => {
	// Chunk 21b. A problem with three or more categories: two names, then "+n" whose tooltip and
	// hidden text carry the rest.
	const many = index.problems.find((p) => p.categories.length >= 3)!;
	const solvedOne = index.problems.find((p) => p.slug !== many.slug)!;
	await page.goto('problems/');
	await page.evaluate((slug) => {
		const now = new Date().toISOString();
		const progress = { [slug]: { status: 'solved', firstSolvedAt: now, lastAttemptAt: now, runs: 1, submits: 1 } };
		localStorage.setItem('sql-atlas:v1:progress', JSON.stringify({ version: 1, progress }));
	}, solvedOne.slug);
	await open(page, `?q=${encodeURIComponent(many.title)}`);
	const row = rows(page).filter({ hasText: many.title });
	await expect(row.locator('.c-cats .cat')).toHaveText(many.categories.slice(0, 2).map(label));
	const more = row.locator('.more');
	await expect(more.locator('[aria-hidden="true"]').first()).toHaveText(`+${many.categories.length - 2}`);
	await expect(more.locator('.visually-hidden')).toHaveText(`, ${many.categories.slice(2).map(label).join(', ')}`);
	const tip = more.locator('.tip');
	await expect(tip).toHaveCSS('opacity', '0');
	await row.hover();
	await expect(tip).toHaveCSS('opacity', '1');
	await expect(tip).toHaveText(many.categories.map(label).join(' · '));

	// Filtering by a category moves it into the two shown.
	const third = many.categories[2];
	await open(page, `?cat=${third}&q=${encodeURIComponent(many.title)}`);
	await expect(rows(page).filter({ hasText: many.title }).locator('.c-cats .cat').first()).toHaveText(label(third));

	// A solved title is muted.
	await page.mouse.move(0, 0); // not hovering a row (hover turns the title accent)
	await open(page, `?q=${encodeURIComponent(solvedOne.title)}`);
	const solvedRow = rows(page).filter({ hasText: solvedOne.title }).first();
	await expect(solvedRow).toHaveClass(/is-solved/);
	// The same colour as the row's muted domain text.
	await page.waitForTimeout(300); // past the colour transition
	const colour = (sel: string) => solvedRow.locator(sel).first().evaluate((el) => getComputedStyle(el).color);
	expect(await colour('.c-title a')).toBe(await colour('.c-dom'));
});

test('sort and Match all', async ({ page }) => {
	await open(page, '?sort=title');
	const titles = [...index.problems].map((p) => p.title).sort((a, b) => a.localeCompare(b));
	await expect(rows(page).getByRole('link')).toHaveText(titles);

	// Two categories that no single pilot has together: any > 0, all = 0.
	const [a, b] = ['joins', 'gaps-islands'];
	const any = index.problems.filter((p) => p.categories.includes(a) || p.categories.includes(b));
	const all = index.problems.filter((p) => p.categories.includes(a) && p.categories.includes(b));
	await open(page, `?cat=${a},${b}`);
	await expect(rows(page)).toHaveCount(any.length);
	await open(page, `?cat=${a},${b}&match=all`);
	await expect(rows(page)).toHaveCount(all.length);
});

test('Random opens a problem from the filtered list', async ({ page }) => {
	await open(page, '?difficulty=hard');
	await page.getByRole('button', { name: 'Random' }).click();
	const hard = index.problems.filter((p) => p.difficulty === 'hard').map((p) => p.slug);
	await expect(page).toHaveURL(new RegExp(`/problems/(${hard.join('|')})/$`));
});

test('unknown query values are ignored', async ({ page }) => {
	await open(page, '?difficulty=bogus&cat=nope&sort=weird');
	await expect(rows(page)).toHaveCount(index.problems.length);
	await expect(page.getByRole('button', { name: 'Clear all' })).toHaveCount(0);
});

test('data requests are tied to the build, so a stale cached copy is never used', async ({ page }) => {
	// A browser that visited before a deploy may hold the old index.json in its HTTP cache
	// (Pages: max-age=600). Simulate that copy at the plain URL; the site must not ask for it.
	let plain = 0;
	await page.route(/\/data\/index\.json$/, (route) => {
		plain++;
		return route.fulfill({ json: { ...index, dataVersion: 0 } });
	});
	await page.goto('');
	await page.getByRole('link', { name: 'Browse problems' }).click();
	await expect(page.locator('section[data-ready]')).toBeVisible();
	await expect(rows(page)).toHaveCount(index.problems.length);
	expect(plain).toBe(0);
});
