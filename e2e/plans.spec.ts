// Chunk 12e (tiles redesigned in 12g): study plans. /plans/ and its tiles, one plan's page, the
// home page's Study plans tile (one bar per plan), and a problem opened from a plan (?plan=): the
// step chip, Prev/Next within the plan, and "Next in plan" after a solve.
// Each test gets a fresh browser context (empty storage).
import { readFileSync } from 'node:fs';
import { expect, test, type Page } from '@playwright/test';
import type { CompiledProblem, ProblemIndex } from '../src/lib/problems/types';
import { planSteps } from '../src/lib/plans';

test.describe.configure({ timeout: 90_000 });

const index = JSON.parse(readFileSync('static/data/index.json', 'utf8')) as ProblemIndex;
const plan = index.plans[0];
const steps = planSteps(plan, index.problems);
const compiled = (slug: string) =>
	JSON.parse(readFileSync(`static/data/problems/${slug}.json`, 'utf8')) as CompiledProblem;

/** Marks problems solved or attempted, as the store writes them. */
async function seed(page: Page, entries: Record<string, 'solved' | 'attempted'>) {
	await page.goto('');
	await page.evaluate((e) => {
		const now = new Date().toISOString();
		const progress = Object.fromEntries(
			Object.entries(e).map(([slug, status]) => [
				slug,
				{ status, lastAttemptAt: now, runs: 1, submits: 1, ...(status === 'solved' ? { firstSolvedAt: now } : {}) }
			])
		);
		localStorage.setItem('sql-atlas:v1:progress', JSON.stringify({ version: 1, progress }));
	}, entries);
}

test('the plans page lists every plan, linked from the nav and the home tile', async ({ page }) => {
	await page.goto('');
	const homeTile = page.locator('[data-home-plans]');
	await expect(homeTile.locator('[data-plan-row]')).toHaveCount(index.plans.length);
	await expect(homeTile).toHaveAttribute('href', /\/plans\/$/);
	await page.getByRole('navigation', { name: 'Primary' }).getByRole('link', { name: 'Study plans' }).click();
	await expect(page).toHaveURL(/\/plans\/$/);
	await expect(page.getByRole('heading', { level: 1, name: 'Study plans' })).toBeVisible();
	const cards = page.locator('.grid [data-plan]');
	await expect(cards).toHaveCount(index.plans.length);
	for (const [i, p] of index.plans.entries()) {
		await expect(cards.nth(i)).toContainText(p.title);
		await expect(cards.nth(i)).toContainText(p.blurb.slice(0, 40));
		await expect(cards.nth(i).locator('[data-plan-solved]')).toHaveText(`0 / ${planSteps(p, index.problems).length}`);
		// Chunk 21b: no Total row; the footer goes straight to step 1.
		await expect(cards.nth(i)).not.toContainText('Total');
		await expect(cards.nth(i).locator('[data-plan-continue]')).toHaveText(/^Start: step 1/);
	}
	await cards.first().click();
	await expect(page).toHaveURL(new RegExp(`/plans/${plan.slug}/$`));
	await expect(page.getByRole('heading', { level: 1, name: plan.title })).toBeVisible();
});

test('a plan page shows its steps in order, its progress and where to continue', async ({ page }) => {
	await page.goto(`plans/${plan.slug}/`);
	await expect(page.locator('[data-step]')).toHaveCount(steps.length);
	await expect(page.locator('[data-step]').first()).toHaveAttribute('data-step', steps[0].slug);
	await expect(page.locator('[data-step]').last()).toHaveAttribute('data-step', steps.at(-1)!.slug);
	for (const s of plan.sections.filter((x) => x.title))
		await expect(page.getByRole('heading', { level: 2, name: s.title! })).toBeVisible();
	await expect(page.getByRole('link', { name: 'Start the plan' })).toHaveAttribute(
		'href',
		new RegExp(`/problems/${steps[0].slug}/\\?plan=${plan.slug}$`)
	);

	// Steps 1 and 2 solved, step 4 attempted: Continue goes to step 3, the first unsolved in order.
	await seed(page, { [steps[0].slug]: 'solved', [steps[1].slug]: 'solved', [steps[3].slug]: 'attempted' });
	await page.goto(`plans/${plan.slug}/`);
	await expect(page.locator('article[data-ready]')).toBeVisible();
	await expect(page.locator(`[data-plan-next="${steps[2].slug}"]`)).toContainText('step 3');
	await expect(page.getByRole('link', { name: 'Continue' })).toHaveAttribute(
		'href',
		new RegExp(`/problems/${steps[2].slug}/\\?plan=${plan.slug}$`)
	);
	await expect(page.locator(`[data-step="${steps[0].slug}"] [data-status]`)).toHaveAttribute('data-status', 'solved');
	await expect(page.locator(`[data-step="${steps[3].slug}"] [data-status]`)).toHaveAttribute('data-status', 'attempted');
	await expect(page.locator(`[data-step="${steps[2].slug}"]`)).toHaveClass(/next/);
	await expect(page.getByRole('img', { name: `Solved: 2 of ${steps.length} solved` })).toBeVisible();

	// The same progress shows on the plans page's tile and the home page's Study plans tile.
	await page.goto('plans/');
	await expect(page.locator(`.grid [data-plan="${plan.slug}"] [data-plan-solved]`)).toHaveText(`2 / ${steps.length}`);
	// The tile's footer continues at step 3, straight into the problem (chunk 21b).
	const cont = page.locator(`.grid [data-plan="${plan.slug}"] [data-plan-continue]`);
	await expect(cont).toHaveAttribute('data-plan-continue', '3');
	await expect(cont).toHaveText(/^Continue: step 3/);
	await expect(cont).toHaveAttribute('href', new RegExp(`/problems/${steps[2].slug}/\\?plan=${plan.slug}$`));
	await page.goto('');
	await expect(page.locator(`[data-home-plans] [data-plan-row="${plan.slug}"]`)).toHaveAttribute(
		'data-solved',
		`2/${steps.length}`
	);

	// Every step solved: the plan says so.
	await seed(page, Object.fromEntries(steps.map((s) => [s.slug, 'solved' as const])));
	await page.goto(`plans/${plan.slug}/`);
	await expect(page.locator('[data-plan-done]')).toContainText(`all ${steps.length} problems`);
	await page.goto('plans/');
	await expect(page.locator(`.grid [data-plan="${plan.slug}"] [data-plan-complete]`)).toBeVisible();
	await expect(page.locator(`.grid [data-plan="${plan.slug}"] [data-plan-continue]`)).toHaveCount(0);
	// Home's Study plans tile: a filled ✓ disc in place of the plan's ring.
	await page.goto('');
	await expect(page.locator(`[data-home-plans] [data-plan-row="${plan.slug}"] .mini-done`)).toBeVisible();
});

test('a problem opened from a plan shows its step and moves within the plan', async ({ page }) => {
	await page.goto(`problems/${steps[1].slug}/?plan=${plan.slug}`);
	const chip = page.locator('[data-plan-step]');
	await expect(chip).toHaveAttribute('data-plan-step', `2/${steps.length}`);
	await expect(chip).toContainText(plan.title);
	await expect(chip).toHaveAttribute('href', new RegExp(`/plans/${plan.slug}/$`));
	const nav = page.getByRole('navigation', { name: `Steps in ${plan.title}` });
	await expect(nav.getByRole('link', { name: 'Prev' })).toHaveAttribute('href', new RegExp(`/problems/${steps[0].slug}/\\?plan=${plan.slug}$`));
	await nav.getByRole('link', { name: 'Next' }).click();
	await expect(page.locator('.ws h1')).toContainText(steps[2].title);
	await expect(chip).toHaveAttribute('data-plan-step', `3/${steps.length}`);

	// The last step's Next goes back to the plan.
	await page.goto(`problems/${steps.at(-1)!.slug}/?plan=${plan.slug}`);
	await expect(chip).toHaveAttribute('data-plan-step', `${steps.length}/${steps.length}`);
	await expect(nav.getByRole('link', { name: 'Plan' })).toHaveAttribute('href', new RegExp(`/plans/${plan.slug}/$`));

	// Without ?plan, or with a plan that doesn't include the problem, it's the usual by-number nav.
	await page.goto(`problems/${steps[1].slug}/`);
	await expect(page.getByRole('navigation', { name: 'Neighbouring problems' })).toBeVisible();
	await expect(chip).toHaveCount(0);
	const outside = index.problems.find((p) => !steps.some((s) => s.slug === p.slug))!;
	await page.goto(`problems/${outside.slug}/?plan=${plan.slug}`);
	await expect(page.getByRole('navigation', { name: 'Neighbouring problems' })).toBeVisible();
	await expect(chip).toHaveCount(0);
});

test('an accepted answer in a plan offers the next step', async ({ page }) => {
	await page.goto(`problems/${steps[0].slug}/?plan=${plan.slug}`);
	await expect(page.locator('.cm-content')).toBeVisible();
	await expect(page.locator('[data-engine]')).toHaveAttribute('data-engine', 'ready', { timeout: 60_000 });
	await page.locator('.cm-content').focus();
	await page.keyboard.press('ControlOrMeta+a');
	await page.keyboard.insertText(compiled(steps[0].slug).solution);
	await page.keyboard.press('ControlOrMeta+Shift+Enter');
	await expect(page.locator('[data-verdict="accepted"]')).toBeVisible({ timeout: 20_000 });
	await expect(page.getByRole('link', { name: 'Next in plan →' })).toHaveAttribute(
		'href',
		new RegExp(`/problems/${steps[1].slug}/\\?plan=${plan.slug}$`)
	);
});

// Chunk 21d: the plan page sits in the wide column beside its summary card, and the steps hang on
// a rail whose nodes repeat the status (decoratively; the status text stays).
test.describe('a plan page at 1440 × 900', () => {
	test.use({ viewport: { width: 1440, height: 900 } });

	const sameDifficulty = (p: (typeof index.plans)[number]) =>
		new Set(planSteps(p, index.problems).map((s) => s.difficulty)).size === 1;

	test('summary beside the steps, a rail of nodes, section counts, muted solved titles', async ({ page }) => {
		const mixedPlan = index.plans.find((p) => !sameDifficulty(p) && p.sections.filter((s) => s.title).length > 1);
		const subject = mixedPlan ?? plan;
		const st = planSteps(subject, index.problems);
		await seed(page, { [st[0].slug]: 'solved', [st[1].slug]: 'solved', [st[3].slug]: 'attempted' });
		await page.goto(`plans/${subject.slug}/`);
		await expect(page.locator('article[data-ready]')).toBeVisible();

		// The summary card is at the right of the steps, its top level with the title block's.
		const summary = await page.locator('.summary').boundingBox();
		const steps = await page.locator('.steps').first().boundingBox();
		const intro = await page.locator('.intro').boundingBox();
		expect(summary!.x).toBeGreaterThan(steps!.x + steps!.width);
		expect(Math.abs(summary!.y - intro!.y)).toBeLessThan(40);
		expect(steps!.width).toBeGreaterThan(700);

		// One node per step, hidden from screen readers; its state follows the step's status.
		const node = (slug: string) => page.locator(`[data-step="${slug}"] [data-node]`);
		await expect(page.locator('[data-node]')).toHaveCount(st.length);
		await expect(node(st[0].slug)).toHaveAttribute('aria-hidden', 'true');
		await expect(node(st[0].slug)).toHaveClass(/node--solved/);
		await expect(node(st[1].slug)).toHaveClass(/node--solved/);
		await expect(node(st[2].slug)).toHaveClass(/node--next/);
		await expect(node(st[3].slug)).toHaveClass(/node--attempted/);
		await expect(node(st[4].slug)).toHaveClass(/node--todo/);
		// The status is still text, right-aligned in its row.
		await expect(page.locator(`[data-step="${st[0].slug}"] [data-status]`)).toHaveText(/Solved/);
		const row = await page.locator(`[data-step="${st[0].slug}"]`).boundingBox();
		const status = await page.locator(`[data-step="${st[0].slug}"] [data-status]`).boundingBox();
		expect(row!.x + row!.width - (status!.x + status!.width)).toBeLessThan(24);

		// Solved titles step back to the muted colour.
		const colour = (slug: string) =>
			page.locator(`[data-step="${slug}"] .ptitle`).evaluate((el) => getComputedStyle(el).color);
		expect(await colour(st[0].slug)).not.toBe(await colour(st[4].slug));

		// Each titled section shows "solved / steps" beside its heading.
		const first = subject.sections[0];
		const inFirst = first.problems.length;
		const solvedInFirst = first.problems.filter((s) => s === st[0].slug || s === st[1].slug).length;
		await expect(page.locator('[data-section-solved]').first()).toHaveAttribute(
			'data-section-solved',
			`${solvedInFirst}/${inFirst}`
		);
		await expect(page.locator('[data-section-solved]').first()).toContainText(`${solvedInFirst} / ${inFirst} solved`);
		// A mixed plan keeps its difficulty pills.
		if (mixedPlan) await expect(page.locator('.steps .pill')).toHaveCount(st.length);
	});

	test('a plan of one difficulty drops the per-step pill', async ({ page }) => {
		const single = index.plans.find(sameDifficulty);
		test.skip(!single, 'every plan mixes difficulties');
		await page.goto(`plans/${single!.slug}/`);
		await expect(page.locator('article[data-ready]')).toBeVisible();
		await expect(page.locator('[data-step]')).toHaveCount(planSteps(single!, index.problems).length);
		await expect(page.locator('.steps .pill')).toHaveCount(0);
		// The summary still says which difficulty it is.
		await expect(page.locator('[data-plan-mix]')).toContainText(planSteps(single!, index.problems)[0].difficulty);
	});

	test('Tab reaches Continue before the steps', async ({ page }) => {
		test.skip(test.info().project.name === 'webkit', 'Tab skips buttons and links in WebKit on macOS');
		await page.goto(`plans/${plan.slug}/`);
		await expect(page.locator('article[data-ready]')).toBeVisible();
		await page.getByRole('link', { name: 'All study plans' }).focus();
		await page.keyboard.press('Tab');
		await expect(page.getByRole('link', { name: 'Start the plan' })).toBeFocused();
		await page.keyboard.press('Tab');
		await expect(page.locator(`[data-step="${steps[0].slug}"] a`)).toBeFocused();
	});
});
