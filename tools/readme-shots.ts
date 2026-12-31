/**
 * npx tsx tools/readme-shots.ts [site URL]
 *
 * Takes the README's screenshots (docs/img/*.png) from the live site, or from a local preview if
 * you pass its URL. Every shot starts with empty storage, so no real progress is ever shown.
 * Run it when the workspace's look or the number of problems changes.
 */
import { chromium } from '@playwright/test';

const site = (process.argv[2] ?? 'https://yaksh-patel.github.io/sql-atlas/').replace(/\/*$/, '/');
const list = `${site}problems/?cat=window-functions&difficulty=medium`;
const problem = 'problems/top-two-products-per-category/';
// problems/0002-…/traps/rank.sql, laid out to fit the narrow editor: a wrong answer
// that passes the sample and fails test 2.
const query = `WITH revenue AS (
  SELECT category, p.product_id,
    SUM(quantity * unit_price) AS revenue
  FROM order_items oi
  JOIN products p
    ON p.product_id = oi.product_id
  GROUP BY category, p.product_id
), ranked AS (
  SELECT *, RANK() OVER (
    PARTITION BY category
    ORDER BY revenue DESC) AS place
  FROM revenue
)
SELECT category, product_id, revenue
FROM ranked WHERE place <= 2;`;

const browser = await chromium.launch({ channel: 'chrome' });
for (const theme of ['light', 'dark'] as const) {
	/** Opens the problem in a clean browser, submits the query and waits for the verdict. */
	const submitted = async (scale: number, left?: number) => {
		const context = await browser.newContext({
			viewport: { width: 1080, height: 840 },
			deviceScaleFactor: scale,
			colorScheme: theme,
			reducedMotion: 'reduce'
		});
		if (left) {
			const prefs = JSON.stringify({ panes: { left } });
			await context.addInitScript((p) => localStorage.setItem('sql-atlas:v1:prefs', p), prefs);
		}
		const page = await context.newPage();
		await page.goto(site + problem);
		await page.locator('[data-engine=ready]').waitFor({ timeout: 90_000 });
		await page.locator('.cm-content').focus();
		await page.keyboard.press('ControlOrMeta+a');
		await page.keyboard.insertText(query);
		await page.keyboard.press('ControlOrMeta+Shift+Enter');
		await page.locator('[data-verdict]').waitFor({ timeout: 30_000 });
		await page.locator('.cm-content').blur();
		await page.mouse.move(2, 400);
		await page.waitForTimeout(1500);
		return page;
	};
	const shot = (name: string) => `docs/img/${name}-${theme}.png`;

	const wide = await submitted(4 / 3);
	await wide.screenshot({ path: shot('workspace') });
	await wide.goto(list);
	await wide.waitForTimeout(1500);
	await wide.screenshot({ path: shot('list'), clip: { x: 0, y: 0, width: 1080, height: 720 } });
	await wide.context().close();

	// For phones: only the editor and the results, in their narrowest layout.
	const narrow = await submitted(2, 0.6);
	const editor = (await narrow.locator('.cm-editor').boundingBox())!;
	const top = 118;
	await narrow.screenshot({
		path: shot('workspace-phone'),
		clip: { x: editor.x - 6, y: top, width: 1080 - editor.x + 6, height: 840 - top }
	});
	await narrow.context().close();

	// The Tables tab: the site shows it openly, unlike the solution.
	const page = await submitted(2);
	await page.getByRole('tab', { name: 'Tables' }).click();
	await page.mouse.move(2, 400);
	await page.waitForTimeout(1000);
	const right = (await page.locator('.cm-editor').boundingBox())!.x - 5;
	await page.screenshot({ path: shot('tables'), clip: { x: 0, y: top, width: right, height: 840 - top } });

	// For phones: the filters and the first five rows, in the list's narrowest layout.
	await page.setViewportSize({ width: 420, height: 1200 });
	await page.goto(list);
	await page.getByRole('row').nth(5).waitFor();
	await page.waitForTimeout(1500);
	const filters = (await page.getByRole('button', { name: /^Category/ }).boundingBox())!;
	const table = (await page.getByRole('table').boundingBox())!;
	const difficulty = (await page.getByRole('columnheader', { name: 'Difficulty' }).boundingBox())!;
	const fifth = (await page.getByRole('row').nth(5).boundingBox())!; // row 0 is the header
	const x = table.x - 8;
	const y = filters.y - 10;
	await page.screenshot({
		path: shot('list-phone'),
		clip: { x, y, width: difficulty.x + difficulty.width + 6 - x, height: fifth.y + fifth.height - y }
	});
	await page.context().close();
}
await browser.close();
