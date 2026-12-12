import { readFileSync } from 'node:fs';
import { expect, test, type Page } from '@playwright/test';
import type { CompiledProblem, ProblemIndex } from '../src/lib/problems/types';

const index = JSON.parse(readFileSync('static/data/index.json', 'utf8')) as ProblemIndex;
const byId = [...index.problems].sort((a, b) => a.id - b.id);
const problem = (slug: string) =>
	JSON.parse(readFileSync(`static/data/problems/${slug}.json`, 'utf8')) as CompiledProblem;

const leftWidth = (page: Page) =>
	page.locator('#pane-left').evaluate((el) => Math.round(el.getBoundingClientRect().width));

async function open(page: Page, slug: string) {
	await page.goto(`problems/${slug}/`);
	await expect(page.locator('.ws h1')).toBeVisible();
	// The heading is prerendered; the editor exists only once the page has hydrated, so clicks
	// after this reach the handlers. (Narrow windows hide the workspace, editor included.)
	if ((page.viewportSize()?.width ?? 0) >= 1024) await expect(page.locator('.cm-content')).toBeAttached();
}

for (const meta of byId) {
	test(`renders ${meta.slug}`, async ({ page }) => {
		const p = problem(meta.slug);
		await page.setViewportSize({ width: 1024, height: 700 });
		await open(page, meta.slug);
		await expect(page.locator('.ws h1')).toContainText(meta.title);
		await expect(page).toHaveTitle(new RegExp(meta.title));

		// Description: every table's schema and sample rows, and the sample's expected output.
		for (const t of p.sampleTables) {
			const table = page.getByRole('region', { name: `Example input: ${t.name}` });
			await expect(table.locator('tbody tr')).toHaveCount(t.data.rows.length || 1);
		}
		const expected = page.getByRole('region', { name: 'Expected output for the example' });
		await expect(expected.locator('thead th')).toHaveText(p.tests[0].expected.columns.map((c) => c.name));
		await expect(expected.locator('tbody tr')).toHaveCount(p.tests[0].expected.rows.length);

		// Tables tab.
		await page.getByRole('tab', { name: 'Tables' }).click();
		for (const t of p.sampleTables) {
			await expect(page.getByRole('region', { name: `Rows of ${t.name}` })).toBeVisible();
		}

		// The page itself never scrolls; panes scroll themselves.
		const overflow = await page.evaluate(() => {
			const d = document.documentElement;
			return [d.scrollWidth > d.clientWidth, d.scrollHeight > d.clientHeight];
		});
		expect(overflow).toEqual([false, false]);
	});
}

test('NULLs show as a chip and numbers align right', async ({ page }) => {
	// Pilot 0001's sample has an order with no payment method.
	const slug = 'delivered-revenue-by-payment-method';
	const p = problem(slug);
	const t = p.sampleTables.find((x) => x.data.rows.some((r) => r.includes(null)))!;
	await open(page, slug);
	const region = page.getByRole('region', { name: `Example input: ${t.name}` });
	await expect(region.locator('.null').first()).toHaveText('NULL');
	const amount = region.locator('thead th', { hasText: 'amount' });
	await expect(amount).toHaveCSS('text-align', 'right');
});

test('below 1024 px the desktop notice replaces the workspace', async ({ page }) => {
	await page.setViewportSize({ width: 800, height: 900 });
	await page.goto(`problems/${byId[0].slug}/`);
	await expect(page.getByRole('heading', { name: 'SQL Atlas is built for desktop browsers' })).toBeVisible();
	await expect(page.locator('.ws')).toBeHidden();
	// …and never downloads the engine.
	await page.waitForTimeout(1000);
	const fetched = await page.evaluate(() =>
		performance.getEntriesByType('resource').some((r) => /pglite|initdb/.test(r.name))
	);
	expect(fetched).toBe(false);
});

test('the pane splitter works from the keyboard and is remembered', async ({ page }) => {
	await page.setViewportSize({ width: 1440, height: 860 });
	await open(page, byId[0].slug);
	const before = await leftWidth(page);
	const split = page.getByRole('separator', { name: 'Resize problem and editor panes' });
	await split.focus();
	for (let i = 0; i < 3; i++) await page.keyboard.press('ArrowRight');
	await expect.poll(() => leftWidth(page)).toBe(before + 48);

	// Never below the minimum.
	await page.keyboard.press('Home');
	await expect.poll(() => leftWidth(page)).toBe(320);
	await page.keyboard.press('Shift+ArrowRight');
	await expect.poll(() => leftWidth(page)).toBe(384);

	await page.waitForTimeout(300); // the size is saved after a short pause
	await page.reload();
	await expect.poll(() => leftWidth(page)).toBe(384);

	// Enter resets.
	await split.focus();
	await page.keyboard.press('Enter');
	await expect.poll(() => leftWidth(page)).toBe(before);
});

test('the pane splitter drags with the pointer', async ({ page }) => {
	await page.setViewportSize({ width: 1440, height: 860 });
	await open(page, byId[0].slug);
	const before = await leftWidth(page);
	const box = (await page.getByRole('separator', { name: 'Resize problem and editor panes' }).boundingBox())!;
	await page.mouse.move(box.x + box.width / 2, box.y + box.height / 2);
	await page.mouse.down();
	await page.mouse.move(box.x + box.width / 2 + 100, box.y + box.height / 2, { steps: 5 });
	await page.mouse.up();
	await expect.poll(() => leftWidth(page)).toBe(before + 100);

	// The editor/results splitter.
	const editor = page.locator('#pane-editor');
	const h0 = Math.round((await editor.boundingBox())!.height);
	await page.getByRole('separator', { name: 'Resize editor and results' }).focus();
	await page.keyboard.press('ArrowUp');
	await expect.poll(async () => Math.round((await editor.boundingBox())!.height)).toBe(h0 - 16);
});

test('focus mode hides the problem and is remembered', async ({ page }) => {
	await open(page, byId[0].slug);
	const toggle = page.getByRole('button', { name: 'Focus mode' });
	await toggle.click();
	await expect(page.locator('#pane-left')).toHaveCount(0);
	await expect(toggle).toHaveAttribute('aria-pressed', 'true');
	await page.waitForTimeout(300);
	await page.reload();
	await expect(page.locator('#pane-left')).toHaveCount(0);
	await page.getByRole('button', { name: 'Focus mode' }).click();
	await expect(page.locator('#pane-left')).toBeVisible();
});

test('prev/next move between problems and reset the tab', async ({ page }) => {
	await open(page, byId[0].slug);
	await expect(page.locator('.pn [aria-disabled="true"]')).toHaveText(/Prev/);
	await page.getByRole('tab', { name: 'Tables' }).click();
	await page.getByRole('link', { name: 'Next' }).click();
	await expect(page).toHaveURL(new RegExp(`/problems/${byId[1].slug}/$`));
	await expect(page.locator('.ws h1')).toContainText(byId[1].title);
	await expect(page.getByRole('tab', { name: 'Description' })).toHaveAttribute('aria-selected', 'true');
	await page.getByRole('link', { name: 'Prev' }).click();
	await expect(page).toHaveURL(new RegExp(`/problems/${byId[0].slug}/$`));
});

test('tabs work from the keyboard', async ({ page }) => {
	await open(page, byId[0].slug);
	await page.getByRole('tab', { name: 'Description' }).focus();
	await page.keyboard.press('ArrowRight');
	await expect(page.getByRole('tab', { name: 'Tables' })).toBeFocused();
	await expect(page.locator('#pane-left').getByRole('tabpanel')).toHaveAttribute('id', 'panel-tables');
});

test('the tab strip: one sliding underline, a short label and an edge fade when narrow', async ({ page }) => {
	// Chunk 21b. At 1440 every label is full and the strip fits.
	await page.setViewportSize({ width: 1440, height: 860 });
	await open(page, byId[0].slug);
	const strip = page.getByRole('tablist', { name: 'Problem details' });
	await expect(strip).toHaveAttribute('data-ink', 'slide');
	await expect(page.getByRole('tab', { name: 'Submissions' })).toBeVisible();
	await expect(strip).not.toHaveAttribute('data-fade-r');
	// The underline sits under the selected tab, and follows it.
	const ink = () =>
		strip.evaluate((el) => {
			const on = el.querySelector<HTMLElement>('[aria-selected="true"]')!;
			return [el.style.getPropertyValue('--ink-x'), `${on.offsetLeft}px`];
		});
	await page.getByRole('tab', { name: 'Solution' }).click();
	await expect.poll(async () => new Set(await ink()).size).toBe(1);

	// A narrow pane: "Submissions" reads "History" (its accessible name too), and the strip
	// fades at its right edge while there is more to scroll to.
	await page.setViewportSize({ width: 1024, height: 760 });
	await expect(page.getByRole('tab', { name: 'History' })).toBeVisible();
	await expect(page.getByRole('tab', { name: 'Submissions' })).toHaveCount(0);
	const overflows = await strip.evaluate((el) => el.scrollWidth > el.clientWidth);
	if (overflows) await expect(strip).toHaveAttribute('data-fade-r', '');
	await page.getByRole('tab', { name: 'Notes' }).click();
	await expect(page.getByRole('tab', { name: 'Notes' })).toHaveAttribute('aria-selected', 'true');
	await expect(strip).not.toHaveAttribute('data-fade-r');
});

test('a category tag opens the filtered list', async ({ page }) => {
	const meta = byId[0];
	const label = index.categories.find((c) => c.slug === meta.categories[0])!.label;
	await open(page, meta.slug);
	await page.locator('.tags').getByRole('link', { name: label }).click();
	await expect(page).toHaveURL(new RegExp(`/problems/\\?cat=${meta.categories[0]}$`));
	await expect(page.getByRole('button', { name: `Remove filter ${label}` })).toBeVisible();
});

// ---- The results card grows when a result arrives (chunk 21c) ----

async function ready(page: Page, slug: string) {
	await open(page, slug);
	await expect(page.locator('[data-engine]')).toHaveAttribute('data-engine', 'ready', { timeout: 60_000 });
}
/** The results card's share of the right column (the editor, the gutter and the results). */
const resultsShare = (page: Page) =>
	page.evaluate(() => {
		const h = (s: string) => document.querySelector(s)!.getBoundingClientRect().height;
		return h('.results') / (h('.right') - 8);
	});
const editorHeight = (page: Page) =>
	page.locator('#pane-editor').evaluate((el) => Math.round(el.getBoundingClientRect().height));
async function submitWrong(page: Page, sql = 'SELECT 1') {
	const panel = page.locator('[data-submission]');
	const before = (await panel.count()) ? Number(await panel.getAttribute('data-submission')) : 0;
	await page.locator('#pane-editor .cm-content').focus();
	await page.keyboard.press('ControlOrMeta+a');
	await page.keyboard.insertText(sql);
	await page.keyboard.press('ControlOrMeta+Shift+Enter');
	await expect(page.locator(`[data-submission="${before + 1}"] [data-verdict="wrong"]`)).toBeVisible({
		timeout: 20_000
	});
}

test('a failed Submit grows the results card to 55%, and "Maximise results" takes the rest', async ({ page }) => {
	test.setTimeout(90_000);
	await page.setViewportSize({ width: 1280, height: 800 });
	await ready(page, byId[0].slug);
	expect(await resultsShare(page)).toBeLessThan(0.5);
	await submitWrong(page);
	await expect.poll(() => resultsShare(page)).toBeGreaterThan(0.54);
	// The user's own split isn't saved over: it isn't theirs.
	expect(JSON.parse((await page.evaluate(() => localStorage.getItem('sql-atlas:v1:prefs'))) ?? '{}').panes).toBeUndefined();

	const max = page.getByRole('button', { name: 'Maximise results' });
	await expect(max).toHaveAttribute('aria-pressed', 'false');
	await max.click();
	await expect(max).toHaveAttribute('aria-pressed', 'true');
	await expect.poll(() => editorHeight(page)).toBe(120);
	await max.click();
	await expect(max).toHaveAttribute('aria-pressed', 'false');
	await expect.poll(() => resultsShare(page)).toBeGreaterThan(0.54);
	await expect.poll(() => resultsShare(page)).toBeLessThan(0.56);
});

test('the results never squeeze the editor below its text plus two lines', async ({ page }) => {
	test.setTimeout(90_000);
	await page.setViewportSize({ width: 1280, height: 800 });
	await ready(page, byId[0].slug);
	const before = await editorHeight(page);
	// Fourteen lines need more than 45% of the column at this size, so nothing moves.
	await submitWrong(page, `SELECT 1${'\n-- line'.repeat(13)}`);
	await page.waitForTimeout(400);
	expect(await editorHeight(page)).toBe(before);
});

test('once the user moves the editor splitter, results never move it again this session', async ({ page }) => {
	test.setTimeout(90_000);
	await page.setViewportSize({ width: 1280, height: 800 });
	await ready(page, byId[0].slug);
	await page.getByRole('separator', { name: 'Resize editor and results' }).focus();
	await page.keyboard.press('ArrowDown');
	const placed = await editorHeight(page);
	await submitWrong(page);
	await page.waitForTimeout(400);
	expect(await editorHeight(page)).toBe(placed);
	// Still so after a reload (the same tab's session).
	await page.waitForTimeout(300); // the size is saved after a short pause
	await page.reload();
	await expect(page.locator('[data-engine]')).toHaveAttribute('data-engine', 'ready', { timeout: 60_000 });
	const reloaded = await editorHeight(page);
	await submitWrong(page);
	await page.waitForTimeout(400);
	expect(await editorHeight(page)).toBe(reloaded);
});
