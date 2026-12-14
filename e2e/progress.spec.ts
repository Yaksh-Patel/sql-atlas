// Chunk 8: progress survives reloads, drafts restore, and export / import / transfer link
// move progress between browsers. Each test gets a fresh browser context (empty storage).
import { readFileSync } from 'node:fs';
import { deflateRawSync } from 'node:zlib';
import { expect, test, type Page } from '@playwright/test';
import type { CompiledProblem, ProblemIndex } from '../src/lib/problems/types';

test.describe.configure({ timeout: 90_000 });

const index = JSON.parse(readFileSync('static/data/index.json', 'utf8')) as ProblemIndex;
const [first, second] = [...index.problems].sort((a, b) => a.id - b.id);
const compiled = (slug: string) =>
	JSON.parse(readFileSync(`static/data/problems/${slug}.json`, 'utf8')) as CompiledProblem;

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

async function solve(page: Page, slug: string) {
	await open(page, slug);
	await type(page, compiled(slug).solution);
	await page.keyboard.press('ControlOrMeta+Shift+Enter');
	await expect(page.locator('[data-verdict="accepted"]')).toBeVisible({ timeout: 20_000 });
}

/** The status cell of a problem's row in the list. */
const statusCell = (page: Page, title: string) =>
	page.locator('.body [role="row"]').filter({ hasText: title }).locator('.c-st');

const storageKeys = (page: Page) => page.evaluate(() => Object.keys(localStorage).sort());

test('a solve survives a reload, in the workspace and the list', async ({ page }) => {
	await solve(page, first.slug);
	await expect(page.locator('[data-status]')).toHaveAttribute('data-status', 'solved');

	await page.reload();
	await expect(page.locator('[data-status]')).toHaveAttribute('data-status', 'solved');

	await page.goto('problems/');
	await expect(statusCell(page, first.title)).toHaveClass(/st--solved/);
	await expect(page.locator('.summary .big')).toHaveText('1');

	// Status filter.
	await page.goto('problems/?status=solved');
	await expect(page.locator('.body [role="row"]')).toHaveCount(1);

	// Every key is namespaced.
	for (const k of await storageKeys(page)) expect(k).toMatch(/^sql-atlas:v1:/);
});

test('a wrong submission marks the problem attempted', async ({ page }) => {
	await open(page, second.slug);
	await type(page, 'SELECT 1');
	await page.keyboard.press('ControlOrMeta+Shift+Enter');
	await expect(page.locator('[data-verdict]')).toBeVisible({ timeout: 20_000 });
	await expect(page.locator('[data-status]')).toHaveAttribute('data-status', 'attempted');
	await page.goto('problems/');
	await expect(statusCell(page, second.title)).toHaveClass(/st--attempted/);
});

test('a draft is restored after a reload, and Reset clears it', async ({ page }) => {
	const draft = 'SELECT 42 AS answer -- my draft';
	await open(page, first.slug);
	await type(page, draft);
	await expect
		.poll(() => page.evaluate((s) => localStorage.getItem(`sql-atlas:v1:draft:${s}`), first.slug))
		.toContain('my draft');

	await page.reload();
	await expect(page.locator('.cm-content')).toContainText(draft);

	// Another problem keeps its own starter code.
	await page.goto(`problems/${second.slug}/`);
	await expect(page.locator('.cm-content')).not.toContainText('my draft');

	await page.goto(`problems/${first.slug}/`);
	await expect(page.locator('.cm-content')).toContainText(draft);
	const reset = page.getByRole('button', { name: 'Reset' });
	await reset.click();
	await page.getByRole('button', { name: 'Click again to reset' }).click();
	await expect
		.poll(() => page.evaluate((s) => localStorage.getItem(`sql-atlas:v1:draft:${s}`), first.slug))
		.toBeNull();
	await page.reload();
	await expect(page.locator('.cm-content')).not.toContainText('my draft');
});

test('a draft typed just before leaving is not lost', async ({ page }) => {
	await open(page, first.slug);
	await type(page, 'SELECT 7 -- quick');
	await page.goto('problems/'); // within the debounce
	await page.goto(`problems/${first.slug}/`);
	await expect(page.locator('.cm-content')).toContainText('SELECT 7 -- quick');
});

test('export, clear storage, import: progress and drafts come back', async ({ page }) => {
	await solve(page, first.slug);
	await page.goto(`problems/${second.slug}/`);
	await type(page, 'SELECT 3 -- unfinished');
	await page.goto('progress/');
	await expect(page.locator('[data-totals]')).toContainText('1 solved');

	const [download] = await Promise.all([
		page.waitForEvent('download'),
		page.getByRole('button', { name: 'Export progress' }).click()
	]);
	expect(download.suggestedFilename()).toMatch(/^sql-atlas-progress-\d{4}-\d{2}-\d{2}\.json$/);
	const path = await download.path();
	const file = JSON.parse(readFileSync(path, 'utf8'));
	expect(file).toMatchObject({ app: 'sql-atlas', version: 1 });
	expect(file.progress[first.slug].status).toBe('solved');

	await page.evaluate(() => localStorage.clear());
	await page.reload();
	await expect(page.locator('[data-totals]')).toContainText('0 solved');

	await page.locator('input[type="file"]').setInputFiles(path);
	await expect(page.locator('[data-note="ok"]')).toContainText('Imported 1 new problem');
	await expect(page.locator('[data-totals]')).toContainText('1 solved');

	// Importing the same file again changes nothing.
	await page.locator('input[type="file"]').setInputFiles(path);
	await expect(page.locator('[data-note="ok"]')).toContainText('Nothing new');

	await page.goto('problems/');
	await expect(statusCell(page, first.title)).toHaveClass(/st--solved/);
	await page.goto(`problems/${second.slug}/`);
	await expect(page.locator('.cm-content')).toContainText('SELECT 3 -- unfinished');
});

test('a file that is not ours is refused with a message', async ({ page }) => {
	await page.goto('progress/');
	// A file picked before hydration has no handler yet (Safari hydrates slowest).
	await expect(page.locator('article[data-ready]')).toBeVisible();
	await page.locator('input[type="file"]').setInputFiles({
		name: 'other.json',
		mimeType: 'application/json',
		buffer: Buffer.from(JSON.stringify({ hello: 'world' }))
	});
	await expect(page.getByRole('alert')).toContainText("isn't a SQL Atlas progress file");
	await page.locator('input[type="file"]').setInputFiles({
		name: 'notes.json',
		mimeType: 'application/json',
		buffer: Buffer.from('not json at all')
	});
	await expect(page.getByRole('alert')).toContainText('notes.json');
});

test('a transfer link moves progress to another browser after a confirm', async ({ page, browser }) => {
	await solve(page, first.slug);
	await page.goto('progress/');
	await page.getByRole('button', { name: 'Copy transfer link' }).click();
	const link = await page.getByRole('textbox', { name: /^Transfer link/ }).inputValue();
	expect(link).toMatch(/\/progress\/#import=1[A-Za-z0-9_-]+$/);

	const other = await browser.newContext();
	const tab = await other.newPage();
	await tab.goto(link);
	const confirm = tab.getByRole('region', { name: 'Import from a transfer link?' });
	await expect(confirm).toContainText('1 problem (1 solved)');
	await expect(tab).toHaveURL(/\/progress\/$/); // the hash is dropped at once
	await confirm.getByRole('button', { name: 'Import' }).click();
	await expect(tab.locator('[data-note="ok"]')).toContainText('Imported 1 new problem');
	await expect(tab.locator('[data-totals]')).toContainText('1 solved');
	await other.close();
});

test('a damaged transfer link says so and imports nothing', async ({ page }) => {
	await page.goto('progress/#import=1abc');
	await expect(page.getByRole('alert')).toContainText('transfer link');
	await expect(page.locator('[data-totals]')).toContainText('0 solved');
});

/** A transfer link's hash payload for `file`, made the way transfer.ts makes it (format "1"). */
const transferHash = (file: unknown) =>
	'#import=1' + deflateRawSync(JSON.stringify(file)).toString('base64url');

test('"Not now" on a transfer link imports nothing, and a reload does not ask again', async ({ page }) => {
	const at = '2026-12-01T10:00:00.000Z';
	const file = {
		app: 'sql-atlas',
		version: 1,
		exportedAt: at,
		progress: { [first.slug]: { status: 'solved', firstSolvedAt: at, lastAttemptAt: at, runs: 1, submits: 1 } },
		drafts: {}
	};
	await page.goto(`progress/${transferHash(file)}`);
	const confirm = page.getByRole('region', { name: 'Import from a transfer link?' });
	await expect(confirm).toContainText('1 problem (1 solved)');
	await confirm.getByRole('button', { name: 'Not now' }).click();
	await expect(confirm).toHaveCount(0);
	await expect(page.locator('[data-totals]')).toContainText('0 solved');
	await page.reload();
	await expect(page.locator('[data-totals]')).toContainText('0 solved');
	await expect(confirm).toHaveCount(0);
	expect(await storageKeys(page)).not.toContain('sql-atlas:v1:progress');
});

test('a well-formed transfer link that holds another app\'s data is refused', async ({ page }) => {
	await page.goto(`progress/${transferHash({ app: 'something-else', progress: {} })}`);
	await expect(page.getByRole('alert')).toContainText("isn't a SQL Atlas progress file");
	await expect(page.getByRole('region', { name: 'Import from a transfer link?' })).toHaveCount(0);
	await expect(page.locator('[data-totals]')).toContainText('0 solved');
});

test('two open tabs agree', async ({ context }) => {
	const list = await context.newPage();
	await list.goto('problems/');
	await expect(statusCell(list, first.title)).not.toHaveClass(/st--solved/);

	const work = await context.newPage();
	await solve(work, first.slug);
	await expect(statusCell(list, first.title)).toHaveClass(/st--solved/);
	await expect(list.locator('.summary .big')).toHaveText('1');
});

// Chunk 21d: /progress in the wide column. Row 1: rings (about 5/12) beside the activity card
// (7/12); row 2: recent submissions beside "By topic" in two columns; then one "Your data" section.
test.describe('the progress page at 1440 × 900', () => {
	test.use({ viewport: { width: 1440, height: 900 } });

	test('two rows of two cards, topics in two columns, Your data last, Tab in reading order', async ({ page }) => {
		test.skip(test.info().project.name === 'webkit', 'Tab skips buttons and links in WebKit on macOS');
		await page.goto('');
		await page.evaluate(
			({ a, b }) => {
				const now = new Date().toISOString();
				localStorage.setItem(
					'sql-atlas:v1:progress',
					JSON.stringify({
						version: 1,
						progress: {
							[a]: { status: 'solved', firstSolvedAt: now, lastAttemptAt: now, runs: 1, submits: 1 },
							[b]: { status: 'attempted', lastAttemptAt: now, runs: 1, submits: 1 }
						}
					})
				);
				localStorage.setItem(`sql-atlas:v1:subs:${a}`, JSON.stringify([{ at: now, verdict: 'accepted', code: 'x', passed: 6, total: 6 }]));
				localStorage.setItem(`sql-atlas:v1:subs:${b}`, JSON.stringify([{ at: now, verdict: 'wrong', code: 'y', passed: 1, total: 6 }]));
			},
			{ a: first.slug, b: second.slug }
		);
		await page.goto('progress/');
		await expect(page.locator('[data-calendar]')).toBeVisible();
		await expect(page.locator('[data-activity] li')).toHaveCount(2);

		const box = async (sel: string) => (await page.locator(sel).first().boundingBox())!;
		const rings = await box('.overview');
		const cal = await box('[data-calendar]');
		const recent = await box('.recent');
		const topics = await box('.topics');
		// Row 1 and row 2 each hold two cards side by side, on the same column lines.
		expect(Math.abs(rings.y - cal.y)).toBeLessThan(2);
		expect(cal.x).toBeGreaterThan(rings.x + rings.width);
		expect(rings.width / (rings.width + cal.width)).toBeGreaterThan(0.36);
		expect(rings.width / (rings.width + cal.width)).toBeLessThan(0.46);
		expect(Math.abs(recent.y - topics.y)).toBeLessThan(2);
		expect(recent.y).toBeGreaterThan(rings.y + rings.height);
		expect(Math.abs(recent.x - rings.x)).toBeLessThan(2);
		expect(Math.abs(topics.x - cal.x)).toBeLessThan(2);
		// The year fills the activity card: the last week's column ends near the card's right edge.
		const lastCell = await page.locator('[data-calendar] .grid > *').last().boundingBox();
		expect(cal.x + cal.width - (lastCell!.x + lastCell!.width)).toBeLessThan(32);

		// "By topic": two columns, filled top to bottom.
		const cats = page.locator('[data-cats] li');
		const n = await cats.count();
		const half = Math.ceil(n / 2);
		const c0 = (await cats.nth(0).boundingBox())!;
		const c1 = (await cats.nth(1).boundingBox())!;
		const cHalf = (await cats.nth(half).boundingBox())!;
		expect(Math.abs(c1.x - c0.x)).toBeLessThan(2);
		expect(c1.y).toBeGreaterThan(c0.y);
		expect(cHalf.x).toBeGreaterThan(c0.x + c0.width);
		expect(Math.abs(cHalf.y - c0.y)).toBeLessThan(2);

		// The back-up tools and Start over are one section at the bottom.
		const data = page.getByRole('region', { name: 'Your data' });
		for (const name of ['Export progress', 'Import a file', 'Copy transfer link', 'Reset all progress'])
			await expect(data.getByRole('button', { name })).toBeVisible();
		expect((await box('.data')).y).toBeGreaterThan(Math.max(recent.y + recent.height, topics.y + topics.height));

		// Tab: the calendar grid, then the recent submissions, then the topics, then the tools.
		await page.getByRole('application').focus();
		await page.keyboard.press('Tab');
		await expect(page.locator('[data-activity] a').first()).toBeFocused();
		await page.locator('[data-activity] a').last().focus();
		await page.keyboard.press('Tab');
		await expect(page.locator('[data-cats] a').first()).toBeFocused();
		await page.locator('[data-cats] a').last().focus();
		await page.keyboard.press('Tab');
		await expect(data.getByRole('button', { name: 'Export progress' })).toBeFocused();
	});
});
