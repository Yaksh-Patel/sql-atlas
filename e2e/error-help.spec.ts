// Chunk 12h: "explain this error". Under Postgres's message, a line on what it means and one on
// what to try, for Run, Submit and the check-as-you-type underline; nothing extra for an error the
// catalogue doesn't know. Axe in both themes with the help showing.
import AxeBuilder from '@axe-core/playwright';
import { expect, test, type Page } from '@playwright/test';

const SLUG = 'delivered-revenue-by-payment-method'; // one table: orders(order_id, …, payment_method, amount, …)
const PREFS = 'sql-atlas:v1:prefs';

test.describe.configure({ timeout: 90_000 });
test.use({ reducedMotion: 'reduce' });

async function open(page: Page) {
	await page.goto(`problems/${SLUG}/`);
	await expect(page.locator('.cm-content')).toBeVisible();
	await expect(page.locator('[data-engine]')).toHaveAttribute('data-engine', 'ready', { timeout: 60_000 });
}
async function type(page: Page, sql: string) {
	await page.locator('.cm-content').focus();
	await page.keyboard.press('ControlOrMeta+a');
	await page.keyboard.insertText(sql);
}
async function run(page: Page, sql: string) {
	await type(page, sql);
	await page.keyboard.press('ControlOrMeta+Enter');
	await expect(page.locator('.out [data-run="error"]')).toBeVisible({ timeout: 20_000 });
	return page.locator('.out [data-run="error"]');
}

test('Run: a GROUP BY error says what it means and names the column to fix', async ({ page }) => {
	await open(page);
	const box = await run(page, 'SELECT payment_method, amount\nFROM orders\nGROUP BY payment_method');
	await expect(box.locator('.msg')).toContainText('must appear in the GROUP BY clause');
	const help = box.locator('[data-error-help="group-by"]');
	await expect(help).toContainText('What it means: The query is grouped');
	await expect(help).toContainText('Try: Add amount to GROUP BY, or wrap it in an aggregate such as MAX(amount)');
	await expect(help.locator('code').first()).toHaveText('amount');

	// The same mistake without any GROUP BY gets the other wording.
	await run(page, 'SELECT payment_method, COUNT(*) FROM orders');
	await expect(page.locator('[data-error-help="group-by-missing"]')).toContainText('GROUP BY payment_method');
});

test('Run: an unknown column suggests the closest name from the problem tables', async ({ page }) => {
	await open(page);
	const box = await run(page, 'SELECT paymnt_method FROM orders');
	await expect(box.locator('[data-error-help="column-unknown"]')).toContainText('Did you mean payment_method?');

	// An alias from SELECT used in WHERE.
	await run(page, 'SELECT amount * 2 AS doubled FROM orders WHERE doubled > 10');
	await expect(page.locator('[data-error-help="alias-in-where"]')).toContainText('doubled is an alias from the SELECT list');
});

test('Submit: an error verdict carries the help too', async ({ page }) => {
	await open(page);
	await type(page, 'SELECT order_id, amount / (amount - amount) AS r FROM orders');
	await page.keyboard.press('ControlOrMeta+Shift+Enter');
	const verdict = page.locator('[data-verdict="error"]');
	await expect(verdict).toBeVisible({ timeout: 20_000 });
	await expect(verdict.locator('[data-error-help="division-by-zero"]')).toContainText('NULLIF(x, 0)');
});

test('an error the catalogue does not know shows only the Postgres message', async ({ page }) => {
	await open(page);
	const box = await run(page, 'WITH d AS (DELETE FROM orders RETURNING *) SELECT count(*) FROM d');
	await expect(box.locator('.msg')).not.toBeEmpty();
	await expect(box.locator('[data-error-help]')).toHaveCount(0);
});

test('check as you type: the underline hover explains the error', async ({ page }) => {
	await open(page);
	await type(page, 'SELECT amout FROM orders');
	const underline = page.locator('.cm-content .cm-lintRange-error');
	await expect(underline).toHaveText('amout');
	await underline.hover();
	const tip = page.locator('.cm-tooltip-lint');
	await expect(tip).toContainText('column "amout" does not exist');
	await expect(tip.locator('[data-error-help="column-unknown"]')).toContainText('Try: Did you mean amount?');
	await expect(tip.locator('code').last()).toHaveText('amount');
});

for (const theme of ['light', 'dark'] as const) {
	test(`axe: Run help, Submit help and the tooltip, ${theme}`, async ({ page }) => {
		await page.addInitScript(([k, t]) => localStorage.setItem(k, JSON.stringify({ theme: t })), [PREFS, theme] as const);
		await open(page);
		const scan = async (what: string) => {
			const { violations } = await new AxeBuilder({ page })
				.withTags(['wcag2a', 'wcag2aa', 'wcag21a', 'wcag21aa'])
				.analyze();
			const found = violations.flatMap((v) => v.nodes.map((n) => `${what} · ${v.id}: ${n.target.join(' ')} ${n.failureSummary}`));
			expect(found).toEqual([]);
		};
		await run(page, 'SELECT payment_method, amount FROM orders GROUP BY payment_method');
		await expect(page.locator('[data-error-help]')).toBeVisible();
		const underline = page.locator('.cm-content .cm-lintRange-error');
		await expect(underline).toHaveText('amount');
		await underline.hover();
		await expect(page.locator('.cm-tooltip-lint [data-error-help]')).toBeVisible();
		await scan('Run error + tooltip');

		await page.keyboard.press('ControlOrMeta+Shift+Enter');
		await expect(page.locator('[data-verdict="error"] [data-error-help]')).toBeVisible({ timeout: 20_000 });
		await scan('Submit error');
	});
}
