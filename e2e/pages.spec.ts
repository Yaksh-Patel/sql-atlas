// Chunk 9: every v1 page is reachable from the nav; the Hints, Solution and Submissions tabs;
// the home page's progress views; and /progress (rings, topics, activity, reset).
// Each test gets a fresh browser context (empty storage).
import { readFileSync } from 'node:fs';
import { expect, test, type Page } from '@playwright/test';
import type { CompiledProblem, ProblemIndex } from '../src/lib/problems/types';
import { nextUp } from '../src/lib/stats';

test.describe.configure({ timeout: 90_000 });

const index = JSON.parse(readFileSync('static/data/index.json', 'utf8')) as ProblemIndex;
const byId = [...index.problems].sort((a, b) => a.id - b.id);
const withHints = byId.find((p) => p.hints.length >= 2)!;
const withAlts = byId.find((p) => compiled(p.slug).alternatives.length > 0)!;
function compiled(slug: string) {
	return JSON.parse(readFileSync(`static/data/problems/${slug}.json`, 'utf8')) as CompiledProblem;
}

async function open(page: Page, slug: string) {
	await page.goto(`problems/${slug}/`);
	await expect(page.locator('.cm-content')).toBeVisible();
	await expect(page.locator('[data-engine]')).toHaveAttribute('data-engine', 'ready', { timeout: 60_000 });
}
async function type(page: Page, sql: string) {
	await page.locator('.cm-content').focus(); // not click(): an open suggestion list can cover the middle
	await page.keyboard.press('ControlOrMeta+a');
	// Firefox's driver rejects insertText(''), so an empty editor is a Backspace over the selection.
	if (sql) await page.keyboard.insertText(sql);
	else await page.keyboard.press('Backspace');
}
async function submit(page: Page, sql: string, verdict: string) {
	await type(page, sql);
	await page.keyboard.press('ControlOrMeta+Shift+Enter');
	await expect(page.locator(`[data-verdict="${verdict}"]`)).toBeVisible({ timeout: 20_000 });
}
const editorText = (page: Page) =>
	page.locator('.cm-content').evaluate((el) => (el as HTMLElement).innerText.replace(/ /g, ' '));
const squash = (s: string) => s.replace(/\s+/g, ' ').trim();

test('every v1 page is reachable from the nav and renders', async ({ page }) => {
	const errors: string[] = [];
	page.on('pageerror', (e) => errors.push(e.message));
	const nav = page.getByRole('navigation', { name: 'Primary' });

	await page.goto('');
	await expect(page.locator('h1')).toHaveText('Practise PostgreSQL in your browser');
	await expect(page.locator('[data-home-plans] [data-plan-row]')).toHaveCount(index.plans.length);

	await nav.getByRole('link', { name: 'Problems' }).click();
	await expect(page).toHaveURL(/\/problems\/$/);
	await expect(page.locator('.body [role="row"]')).toHaveCount(byId.length);

	await page.locator('.body [role="row"] a').first().click();
	await expect(page.locator('.ws h1')).toContainText(byId[0].title);

	await nav.getByRole('link', { name: 'Study plans' }).click();
	await expect(page).toHaveURL(/\/plans\/$/);
	await expect(page.getByRole('heading', { level: 1, name: 'Study plans' })).toBeVisible();

	await nav.getByRole('link', { name: 'Progress' }).click();
	await expect(page).toHaveURL(/\/progress\/$/);
	await expect(page.getByRole('heading', { level: 1, name: 'Your progress' })).toBeVisible();
	await expect(page.locator('[data-totals]')).toContainText('0 solved');

	await nav.getByRole('link', { name: 'About' }).click();
	await expect(page).toHaveURL(/\/about\/$/);
	await expect(page.getByRole('heading', { level: 1 })).toBeVisible();

	await page.getByRole('link', { name: 'SQL Atlas home' }).click();
	await expect(page.getByRole('heading', { level: 1, name: /Practise PostgreSQL/ })).toBeVisible();

	const res = await page.goto('no-such-page/');
	expect(res?.status()).toBe(404);
	await expect(page.locator('h1')).toBeVisible();
	expect(errors).toEqual([]);
});

test('Run and Submit show their shortcuts inside the buttons', async ({ page }) => {
	await open(page, byId[0].slug);
	// ⌘ symbols on macOS, Ctrl words elsewhere (CI runs on Linux).
	const mac = await page.evaluate(() => /Mac/.test(navigator.platform));
	await expect(page.locator('.actions .run kbd')).toHaveText(mac ? '⌘↵' : 'Ctrl+↵');
	await expect(page.locator('.actions .submit kbd')).toHaveText(mac ? '⌘⇧↵' : 'Ctrl+Shift+↵');
	await expect(page.locator('.kbd-hint')).toHaveCount(0);
});

test('hints open one at a time and reset on another problem', async ({ page }) => {
	await open(page, withHints.slug);
	await page.getByRole('tab', { name: 'Hints' }).click();
	const shown = page.locator('.hint.shown');
	await expect(shown).toHaveCount(0);
	// Unrevealed hints are blurred stand-ins (chunk 21b): their text isn't in the page yet.
	await expect(page.locator('[data-hint="1"] .ghost span').first()).toBeVisible();
	await expect(page.locator('.hints')).not.toContainText(withHints.hints[0].slice(0, 24));
	await expect(page.locator('[data-hint="3"]')).toContainText('Hint 3');
	await page.getByRole('button', { name: 'Show hint 1' }).click();
	await expect(shown).toHaveCount(1);
	// Backticks become inline code (chunk 21b): the text reads the same without them.
	await expect(shown.first()).toContainText(withHints.hints[0].replace(/`/g, ''));
	const names = [...withHints.hints[0].matchAll(/`([^`]+)`/g)].map((m) => m[1]);
	await expect(shown.first().locator('code')).toHaveText(names);
	await expect(page.getByRole('button', { name: 'Show hint 3' })).toHaveCount(0);
	await page.getByRole('button', { name: 'Show hint 2' }).click();
	await expect(shown).toHaveCount(2);
	// The last hint's SQL is inline code with the editor's colours.
	for (let n = 3; n <= withHints.hints.length; n++) await page.getByRole('button', { name: `Show hint ${n}` }).click();
	await expect(shown.last().locator('code.hint-sql .syn-k').first()).toBeVisible();

	const other = byId.find((p) => p.slug !== withHints.slug)!;
	await page.goto(`problems/${other.slug}/`);
	await page.goto(`problems/${withHints.slug}/`);
	await page.getByRole('tab', { name: 'Hints' }).click();
	await expect(shown).toHaveCount(0);
});

test('the solution is gated until solved, then opens directly', async ({ page }) => {
	const p = compiled(withAlts.slug);
	await open(page, withAlts.slug);
	await page.getByRole('tab', { name: 'Solution' }).click();
	await expect(page.locator('[data-gate]')).toBeVisible();
	await expect(page.locator('.sqlblock')).toHaveCount(0);
	// The gate shows the solution's blurred shape, not its text (chunk 21b).
	await expect(page.locator('[data-gate] .ghost-code .gl').first()).toBeVisible();
	await expect(page.locator('[data-gate]')).not.toContainText('SELECT');

	await page.getByRole('button', { name: 'Show solution' }).click();
	await expect(page.locator('.sqlblock').first()).toContainText('SELECT');
	await expect(page.locator('.alt')).toHaveCount(p.alternatives.length);
	// The explanation's SQL is coloured like the editor.
	await expect(page.locator('.explain .syn-k').first()).toBeVisible();

	// Copy to editor, then submit it: accepted.
	await page.getByRole('button', { name: 'Copy to editor' }).click();
	await expect(page.locator('.loaded')).toContainText('reference solution');
	await expect.poll(async () => squash(await editorText(page))).toBe(squash(p.solution));
	await page.keyboard.press('ControlOrMeta+Shift+Enter');
	await expect(page.locator('[data-verdict="accepted"]')).toBeVisible({ timeout: 20_000 });

	// Solved: a later visit opens the solution with no gate.
	await page.reload();
	await page.getByRole('tab', { name: 'Solution' }).click();
	await expect(page.locator('[data-gate]')).toHaveCount(0);
	await expect(page.locator('.sqlblock').first()).toBeVisible();
});

test('submissions are listed newest first and load back into the editor', async ({ page }) => {
	const p = compiled(byId[0].slug);
	await open(page, byId[0].slug);
	await page.getByRole('tab', { name: 'Submissions' }).click();
	await expect(page.locator('[data-sub]')).toHaveCount(0);
	// The empty list in the 404's voice (chunk 21b).
	await expect(page.locator('#panel-submissions [data-zero-rows]')).toContainText(`WHERE problem = ${p.meta.id};`);
	await expect(page.locator('#panel-submissions [data-zero-rows]')).toContainText('(0 rows)');

	await submit(page, 'SELECT 1 AS wrong_one', 'wrong');
	await submit(page, p.solution, 'accepted');
	await expect(page.locator('#tab-submissions .count')).toHaveText('2');
	const subs = page.locator('[data-sub]');
	await expect(subs).toHaveCount(2);
	await expect(subs.nth(0)).toHaveAttribute('data-sub', 'accepted');
	await expect(subs.nth(1)).toHaveAttribute('data-sub', 'wrong');
	await expect(subs.nth(1)).toContainText(`0/${p.tests.length} tests`);

	await subs.nth(1).locator('summary').click();
	await subs.nth(1).getByRole('button', { name: 'Load into editor' }).click();
	await expect.poll(() => editorText(page)).toContain('SELECT 1 AS wrong_one');
	// One undo brings back what was there.
	await page.locator('.cm-content').focus(); // not click(): an open suggestion list can cover the middle
	await page.keyboard.press('ControlOrMeta+z');
	await expect.poll(async () => squash(await editorText(page))).toBe(squash(p.solution));
});

test('home: start, continue, the overall ring and topics follow progress', async ({ page }) => {
	await page.goto('');
	// A first visit starts with the easiest problem.
	const first = nextUp(index.problems, {});
	if (first.kind !== 'start') throw new Error('the index has no problems');
	const target = first.problem;
	await expect(page.locator('[data-next="start"]')).toContainText(target.title);
	await expect(page.locator('[data-home-solved] .big')).toHaveText('0');
	await expect(page.locator('[data-home-pct]')).toHaveText('0%');
	// Nothing solved: a dashed ring and a line saying how to start it (chunk 21b).
	await expect(page.locator('[data-home-first]')).toHaveText('Solve one to start the ring');
	await expect(page.locator('.stats .ring.dashed')).toBeVisible();

	await open(page, target.slug);
	await submit(page, 'SELECT 1', 'wrong');

	await page.goto('');
	const next = page.locator('[data-next="continue"]');
	await expect(next).toContainText(target.title);

	// A topic card opens the filtered list.
	const cat = target.categories[0];
	await page.locator('.cat').filter({ hasText: index.categories.find((c) => c.slug === cat)!.label }).first().click();
	await expect(page).toHaveURL(new RegExp(`/problems/\\?cat=${cat}$`));
	await expect(page.locator('.body [role="row"]').first()).toBeVisible();

	await page.goto('');
	await page.locator('[data-next="continue"]').click();
	await expect(page.locator('.ws h1')).toContainText(target.title);
});

test('home: the ring shows the solved share rounded down, never 100% with a problem open', async ({ page }) => {
	// Everything solved but the last problem: e.g. 79 of 80 is 98.75%, which reads 98%, not 99%.
	const done = byId.slice(0, -1);
	await page.goto('');
	await page.evaluate((slugs) => {
		const now = new Date().toISOString();
		const progress = Object.fromEntries(
			slugs.map((s) => [s, { status: 'solved', firstSolvedAt: now, lastAttemptAt: now, runs: 1, submits: 1 }])
		);
		localStorage.setItem('sql-atlas:v1:progress', JSON.stringify({ version: 1, progress }));
	}, done.map((p) => p.slug));
	await page.reload();

	const share = Math.floor((done.length / byId.length) * 100);
	await expect(page.locator('[data-home-solved] .big')).toHaveText(String(done.length));
	await expect(page.locator('[data-home-solved]')).toContainText(`/ ${byId.length} solved`);
	await expect(page.locator('[data-home-pct]')).toHaveText(`${share}%`);
	expect(share).toBeLessThan(100);
	await expect(page.locator('[data-home-first]')).toHaveCount(0);
	await expect(page.locator('.stats .ring.dashed')).toHaveCount(0);
	await expect(page.locator('[data-next="start"]')).toContainText(byId[byId.length - 1].title);
	await expect(page.getByRole('img', { name: `All problems: ${done.length} of ${byId.length} solved` })).toBeVisible();
});

test('progress page: rings, topics, recent submissions, and a typed reset', async ({ page }) => {
	await open(page, byId[0].slug);
	await submit(page, compiled(byId[0].slug).solution, 'accepted');
	await page.goto('progress/');

	await expect(page.locator('[data-totals]')).toContainText('1 solved');
	await expect(page.getByRole('img', { name: `All problems: 1 of ${byId.length} solved` })).toBeVisible();
	await expect(page.locator('[data-activity] li')).toHaveCount(1);
	await expect(page.locator('[data-activity] li')).toContainText(byId[0].title);
	await expect(page.locator('[data-cats] li').first()).toBeVisible();

	const button = page.getByRole('button', { name: 'Reset all progress' });
	await expect(button).toBeDisabled();
	await page.locator('[data-reset-input]').fill('rest');
	await expect(button).toBeDisabled();
	await page.locator('[data-reset-input]').fill('reset');
	await button.click();

	await expect(page.locator('[data-totals]')).toContainText('0 solved');
	await expect(page.locator('[data-activity]')).toHaveCount(0);
	const keys = await page.evaluate(() => Object.keys(localStorage));
	expect(keys.filter((k) => k.startsWith('sql-atlas:v1:progress:backup:'))).toHaveLength(1);
	expect(keys.some((k) => k.startsWith('sql-atlas:v1:subs:'))).toBe(false);

	await page.goto('problems/');
	await expect(page.locator('.summary .big')).toHaveText('0');
});

test('the footer links the other two Atlases and marks this one', async ({ page }) => {
	await page.goto('');
	const series = page.getByRole('navigation', { name: 'The Atlas series' });
	await expect(series.getByRole('listitem')).toHaveCount(3);
	await expect(series.getByRole('link', { name: /ML Atlas/ })).toHaveAttribute('href', 'https://yaksh-patel.github.io/ml-guide/');
	await expect(series.getByRole('link', { name: /Case Atlas/ })).toHaveAttribute('href', 'https://yaksh-patel.github.io/case-atlas/');
	await expect(series.getByRole('link', { name: /SQL Atlas/ })).toHaveCount(0);
	await expect(series.locator('[aria-current="page"]')).toContainText('SQL Atlas');
	await expect(series.getByRole('link', { name: 'All free resources' })).toHaveAttribute('href', 'https://yaksh-patel.github.io/resources/');
});

// Chunk 21d: every app page uses the wide column, so moving between them never moves the left
// edge; only About and the 404 keep the 720 px reading column.
test('app pages share one left edge; About and the 404 keep the reading column', async ({ page }) => {
	await page.setViewportSize({ width: 1440, height: 900 });
	const edge = async (path: string) => {
		await page.goto(path);
		const box = await page.locator('main h1').first().boundingBox();
		return Math.round(box!.x);
	};
	const home = await page.goto('').then(async () => Math.round((await page.locator('main .wrap').first().boundingBox())!.x));
	const lefts = {
		problems: await edge('problems/'),
		plans: await edge('plans/'),
		plan: await edge(`plans/${index.plans[0].slug}/`),
		progress: await edge('progress/')
	};
	for (const [name, x] of Object.entries(lefts)) expect(x, name).toBe(lefts.problems);
	expect(home + 28).toBe(lefts.problems); // .wrap's 28 px padding
	expect(await edge('about/')).toBeGreaterThan(lefts.problems + 100);
	expect(await edge('no-such-page/')).toBeGreaterThan(lefts.problems + 100);
});
