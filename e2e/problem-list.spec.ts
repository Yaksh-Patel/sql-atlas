import { readFileSync } from 'node:fs';
import { expect, test, type Page } from '@playwright/test';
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
	await expect(page.getByRole('button', { name: 'Random' })).toBeDisabled();

	await page.getByRole('button', { name: 'Clear filters' }).click();
	await expect(rows(page)).toHaveCount(index.problems.length);
	await expect(page.getByRole('searchbox', { name: 'Search problems' })).toHaveValue('');
	await expect(page).toHaveURL(/\/problems\/$/);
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
