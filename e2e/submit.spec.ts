// Chunk 7: Submit, verdicts and the diff view, against every pilot's reference, alternative
// solutions and traps. The build's own matrix (Node + PGlite) says which test each trap fails
// first; the browser must stop at the same one.
import { readFileSync, readdirSync } from 'node:fs';
import { expect, test, type Page } from '@playwright/test';
import { buildProblems } from '../tools/lib/build';
import type { CompiledProblem, ProblemIndex } from '../src/lib/problems/types';

const ENGINE_READY_MS = 60_000;
test.describe.configure({ timeout: 90_000 });

const index = JSON.parse(readFileSync('static/data/index.json', 'utf8')) as ProblemIndex;
const pilots = [...index.problems].sort((a, b) => a.id - b.id);
const folderOf = (id: number) => readdirSync('problems').find((d) => d.startsWith(String(id).padStart(4, '0')))!;
const compiled = (slug: string) =>
	JSON.parse(readFileSync(`static/data/problems/${slug}.json`, 'utf8')) as CompiledProblem;
const sqlFiles = (dir: string) =>
	readdirSync(dir)
		.filter((f) => f.endsWith('.sql'))
		.sort()
		.map((f) => ({ name: f.replace(/\.sql$/, ''), sql: readFileSync(`${dir}/${f}`, 'utf8') }));

/** trap name → first failing test id, per problem folder (computed once per worker). */
let matrix: Promise<Map<string, Map<string, string>>> | undefined;
function firstFailures() {
	matrix ??= trapCatches().then(
		(catches) =>
			new Map(
				Object.entries(catches).map(([folder, traps]) => [
					folder,
					new Map(Object.entries(traps).map(([trap, tests]) => [trap, tests[0]]))
				])
			)
	);
	return matrix;
}

/** folder → trap → the ids of the tests it fails. */
async function trapCatches(): Promise<Record<string, Record<string, string[]>>> {
	// CI's "Compile problems" step writes this file (build-problems --traps-json) from the same
	// build that made static/data, which saves every worker a full rebuild (~40 s of CPU each).
	const file = process.env.E2E_TRAPS_JSON;
	if (file) return JSON.parse(readFileSync(file, 'utf8'));
	// Gate 10 (speed) is off: under parallel browsers a busy CPU pushed a correct query past
	// 1 s, the build dropped that problem, and its trap test crashed (CI, 2026-12-06). The real
	// build enforces gate 10 in CI's "Compile problems" step.
	const report = await buildProblems({ problemsDir: 'problems', outDir: null, maxQueryMs: Infinity });
	return Object.fromEntries(
		report.summaries.map((s) => [s.folder, Object.fromEntries(s.catches.map((c) => [c.trap, c.tests]))])
	);
}

async function open(page: Page, slug: string) {
	await page.goto(`problems/${slug}/`);
	await expect(page.locator('.cm-content')).toBeVisible();
	await expect(page.locator('[data-engine]')).toHaveAttribute('data-engine', 'ready', {
		timeout: ENGINE_READY_MS
	});
}

/** Types `sql` and presses Submit, without waiting for the verdict. */
async function submitOnly(page: Page, sql: string) {
	await page.locator('.cm-content').focus();
	await page.keyboard.press('ControlOrMeta+a');
	await page.keyboard.insertText(sql);
	await page.keyboard.press('ControlOrMeta+Shift+Enter');
}

/** Submits and returns the new verdict (never the previous one still on screen). */
async function submit(page: Page, sql: string) {
	const panel = page.locator('[data-submission]');
	const before = (await panel.count()) ? Number(await panel.getAttribute('data-submission')) : 0;
	await page.locator('.cm-content').focus(); // not click(): an open suggestion list can cover the middle
	await page.keyboard.press('ControlOrMeta+a');
	// Firefox's driver rejects insertText(''), so an empty editor is a Backspace over the selection.
	if (sql) await page.keyboard.insertText(sql);
	else await page.keyboard.press('Backspace');
	await page.keyboard.press('ControlOrMeta+Shift+Enter');
	const verdict = page.locator(`[data-submission="${before + 1}"] [data-verdict]`);
	await expect(verdict).toBeVisible({ timeout: 20_000 });
	return verdict;
}

for (const meta of pilots) {
	const folder = folderOf(meta.id);
	const p = compiled(meta.slug);

	test(`${meta.slug}: the reference and every alternative are accepted`, async ({ page }) => {
		await open(page, meta.slug);
		for (const sql of [p.solution, ...sqlFiles(`problems/${folder}/alt`).map((a) => a.sql)]) {
			const v = await submit(page, sql);
			await expect(v).toHaveAttribute('data-verdict', 'accepted');
			await expect(v).toContainText(`All ${p.tests.length} tests passed`);
			await expect(page.locator('.strip [data-state="passed"]')).toHaveCount(p.tests.length);
		}
	});

	test(`${meta.slug}: every trap fails at the test the build says it fails first`, async ({ page }) => {
		const first = (await firstFailures()).get(folder);
		if (!first) throw new Error(`the build dropped ${folder}; run npm run build:problems -- --check`);
		await open(page, meta.slug);
		for (const trap of sqlFiles(`problems/${folder}/traps`)) {
			const at = p.tests.findIndex((t) => t.id === first.get(trap.name));
			expect(at, `${trap.name} has a first failing test`).toBeGreaterThanOrEqual(0);
			const v = await submit(page, trap.sql);
			await expect(v, trap.name).toHaveAttribute('data-verdict', /^(wrong|error)$/);

			// The strip: everything before the failure passed, the failure failed, the rest skipped.
			const states = await page.locator('.strip [data-state]').evaluateAll((els) =>
				els.map((e) => e.getAttribute('data-state'))
			);
			expect(states, trap.name).toEqual(
				p.tests.map((_, i) => (i < at ? 'passed' : i === at ? 'failed' : 'skipped'))
			);

			// The failure screen names the test and what it checks, and gives a reason.
			const t = p.tests[at];
			await expect(v).toContainText(`Test ${at + 1} of ${p.tests.length}`);
			await expect(v).toContainText(t.name);
			await expect(v).toContainText(t.checks);
			if ((await v.getAttribute('data-verdict')) === 'wrong') {
				await expect(v.locator('[data-reason]')).not.toBeEmpty();
				await expect(v.getByRole('region', { name: `Expected output on test ${at + 1}` })).toBeVisible();
				await expect(v.getByRole('region', { name: `Your output on test ${at + 1}` })).toBeVisible();
				// That test's input tables load from the engine.
				for (const tbl of p.sampleTables) {
					await expect(v.getByRole('region', { name: `Test ${at + 1} input: ${tbl.name}` })).toBeAttached();
				}
			}
		}
	});
}

test('a wrong answer marks the differing rows, with symbols, and can show only those', async ({ page }) => {
	// The reference with one group's revenue off by one: exactly one row differs.
	const meta = pilots[0];
	const p = compiled(meta.slug);
	await open(page, meta.slug);
	const sql = `SELECT payment_method, orders,
       CASE WHEN payment_method = 'card' THEN revenue + 1 ELSE revenue END AS revenue
FROM (${p.solution.replace(/;\s*$/, '')}) s`;
	const v = await submit(page, sql);
	await expect(v).toHaveAttribute('data-verdict', 'wrong');
	await expect(v).toContainText('Test 1 of');
	const yours = v.getByRole('region', { name: /^Your output/ });
	const expected = v.getByRole('region', { name: /^Expected output/ });
	await expect(yours.locator('tbody tr.m')).toHaveCount(1);
	await expect(yours.locator('tr.m--extra .sym')).toHaveText('+');
	await expect(yours.locator('tr.m--extra')).toContainText('card');
	await expect(expected.locator('tr.m--missing .sym')).toHaveText('−');

	const total = p.tests[0].expected.rows.length;
	expect(total).toBeGreaterThan(1);
	await expect(yours.locator('tbody tr')).toHaveCount(total);
	await v.getByLabel('Show only differing rows').check();
	await expect(yours.locator('tbody tr')).toHaveCount(1);
	await expect(expected.locator('tbody tr')).toHaveCount(1);
});

test('a failed test can be run with Run, beside its expected output, until going back', async ({ page }) => {
	// Yaksh (2026-12-06): after a wrong answer, try changes against the failing test's data.
	const meta = pilots[0];
	const p = compiled(meta.slug);
	const folder = folderOf(meta.id);
	const trap = readFileSync(`problems/${folder}/traps/count-customers.sql`, 'utf8');
	const at = p.tests.findIndex((t) => t.id === '05-repeat-customers');
	expect(at).toBeGreaterThan(0);
	await open(page, meta.slug);
	const v = await submit(page, trap);
	await expect(v).toHaveAttribute('data-verdict', 'wrong');
	await expect(v).toContainText(`Test ${at + 1} of`);

	// The two sides are labelled frames, told apart by text as well as colour.
	await expect(v.locator('.side--user h4')).toHaveText(/✗\s*Your output/);
	await expect(v.locator('.side--expected h4')).toHaveText(/✓\s*Expected/);

	await v.getByRole('button', { name: 'Run on this test' }).click();
	const banner = page.locator('[data-run-on]');
	await expect(banner).toContainText(`Run uses test ${at + 1}`);
	await expect(banner).toContainText(p.tests[at].name);
	const run = page.locator('[data-run="ok"]');
	await expect(run.locator('[data-match]')).toHaveAttribute('data-match', 'false');
	await expect(run.locator('[data-match]')).toContainText(`Doesn't match test ${at + 1}`);
	await expect(run.getByRole('region', { name: `Expected output on test ${at + 1}` })).toBeVisible();
	await expect(run).toContainText(`on test ${at + 1}'s data`);

	// Fixing the query and running again checks the same test.
	await page.locator('.cm-content').focus();
	await page.keyboard.press('ControlOrMeta+a');
	await page.keyboard.insertText(p.solution);
	await page.keyboard.press('ControlOrMeta+Enter');
	await expect(run.locator('[data-match]')).toHaveAttribute('data-match', 'true');
	await expect(run.locator('[data-match]')).toContainText(`expected output for test ${at + 1}`);
	await expect(run.locator('.side--user h4')).toHaveText(/✓\s*Your output/);

	// Back to the example: the banner goes and Run checks the example again.
	await banner.getByRole('button', { name: 'Back to the example' }).click();
	await expect(banner).toHaveCount(0);
	await expect(run.locator('[data-match]')).toContainText('expected output for the example');
	await expect(run.locator('[data-sides]')).toHaveCount(0);
});

test('a wide failure screen scrolls inside the results pane, never the page', async ({ page }) => {
	// The narrowest supported window, with the problem pane open: the tightest results pane.
	await page.setViewportSize({ width: 1024, height: 760 });
	const meta = pilots.find((m) => m.ordered)!;
	await open(page, meta.slug);
	const trap = sqlFiles(`problems/${folderOf(meta.id)}/traps`)[0].sql;
	const v = await submit(page, trap);
	await expect(v).toHaveAttribute('data-verdict', 'wrong');
	const overflow = await page.evaluate(() => {
		const d = document.documentElement;
		return [d.scrollWidth > d.clientWidth, d.scrollHeight > d.clientHeight];
	});
	expect(overflow).toEqual([false, false]);
	await expect(page.getByRole('button', { name: 'Submit' })).toBeInViewport();
	await expect(page.getByRole('button', { name: 'Focus mode' })).toBeInViewport();
});

test('a wrong row order is explained on an ordered problem', async ({ page }) => {
	const meta = pilots.find((m) => m.ordered)!;
	const p = compiled(meta.slug);
	await open(page, meta.slug);
	// The reference without its ORDER BY, rows reversed: right rows, wrong order.
	const reversed = `SELECT * FROM (${p.solution.replace(/;\s*$/, '')}) s ORDER BY 1 DESC, 2 DESC`;
	const v = await submit(page, reversed);
	await expect(v).toHaveAttribute('data-verdict', 'wrong');
	await expect(v.locator('[data-reason]')).toHaveAttribute('data-reason', /wrong-order|value-mismatch|rows-differ/);
	await expect(v).toContainText(/ORDER BY|order/);
});

test('Submit shows Accepted with a link to the next problem', async ({ page }) => {
	const meta = pilots[0];
	await open(page, meta.slug);
	const v = await submit(page, compiled(meta.slug).solution);
	await expect(v.getByRole('heading', { name: 'Accepted' })).toBeVisible();
	await v.getByRole('link', { name: 'Next problem →' }).click();
	await expect(page).toHaveURL(new RegExp(pilots[1].slug));
	// A new problem starts with an empty results pane.
	await expect(page.locator('[data-verdict]')).toHaveCount(0);
});

test('a failure has a compact header: the diff starts right under it, the help is a tooltip', async ({ page }) => {
	// Chunk 21c: title and strip on one line, then the test and the reason, then what it checks
	// and two small buttons; the diff no further than ~120 px below the results tab bar.
	await page.setViewportSize({ width: 1440, height: 900 });
	const meta = pilots[0];
	const trap = readFileSync(`problems/${folderOf(meta.id)}/traps/count-customers.sql`, 'utf8');
	await open(page, meta.slug);
	const v = await submit(page, trap);
	await expect(v).toHaveAttribute('data-verdict', 'wrong');
	// The verdict animates in: measure once the layout has settled, not mid-animation.
	const tablist = page.getByRole('tablist', { name: 'Results' });
	await expect
		.poll(async () => {
			const tabsBottom = (await tablist.boundingBox())!;
			const diffTop = (await v.locator('[data-sides]').boundingBox())!;
			return diffTop.y - (tabsBottom.y + tabsBottom.height);
		})
		.toBeLessThanOrEqual(125);
	// The strip sits in the title's row, at its right.
	const titleEl = v.getByRole('heading', { name: /Wrong answer/ });
	const stripEl = v.getByRole('list', { name: /^Tests:/ });
	await expect
		.poll(async () => {
			const title = (await titleEl.boundingBox())!;
			const strip = (await stripEl.boundingBox())!;
			return Math.abs(strip.y + strip.height / 2 - (title.y + title.height / 2));
		})
		.toBeLessThan(6);
	const title = (await titleEl.boundingBox())!;
	const strip = (await stripEl.boundingBox())!;
	expect(strip.x).toBeGreaterThan(title.x + title.width);
	// The help sentence: a tooltip on each button, and still text for screen readers.
	const run = v.getByRole('button', { name: 'Run on this test' });
	await expect(run).toHaveAttribute('title', /change your query/);
	await expect(v.locator('[data-try] .visually-hidden')).toContainText('Run on this test to change your query');
	// What it checks: one line, with "more" showing the rest when it's cut.
	const checks = v.locator('.checks');
	await expect(checks).toContainText(compiled(meta.slug).tests.find((t) => t.id === '05-repeat-customers')!.checks);
	const more = v.getByRole('button', { name: 'more' });
	if (await more.count()) {
		const h = (await checks.boundingBox())!.height;
		await more.click();
		await expect(v.getByRole('button', { name: 'less' })).toHaveAttribute('aria-expanded', 'true');
		expect((await checks.boundingBox())!.height).toBeGreaterThan(h);
	}
});

test('Accepted: a first solve gets confetti and the status pop; a re-submit only the ring', async ({ page }) => {
	const meta = pilots[0];
	await open(page, meta.slug);
	const v = await submit(page, compiled(meta.slug).solution);
	await expect(v).toHaveAttribute('data-verdict', 'accepted');
	await expect(v.locator('[data-accepted-ring]')).toHaveAttribute('aria-hidden', 'true');
	// Every pill flips to solid green; the counts land on the real numbers.
	await expect(v.getByRole('list', { name: /^Tests:/ })).toHaveClass(/celebrate/);
	const total = compiled(meta.slug).tests.length;
	await expect(v.locator('.sub')).toContainText(`${total} / ${total} tests passed`);
	const confetti = page.locator('[data-confetti]');
	await expect(confetti).toHaveAttribute('aria-hidden', 'true');
	await expect.poll(() => confetti.locator('.c').count()).toBeGreaterThan(20);
	await expect(page.locator('[data-status="solved"]')).toHaveClass(/pop/);
	// It never blocks a click, and is gone after the moment.
	await expect(confetti).toHaveCSS('pointer-events', 'none');
	await expect(confetti).toHaveCount(0, { timeout: 4_000 });

	const again = await submit(page, compiled(meta.slug).solution);
	await expect(again).toHaveAttribute('data-verdict', 'accepted');
	await expect(again.locator('[data-accepted-ring]')).toBeVisible();
	await expect(page.locator('[data-confetti]')).toHaveCount(0);
});

test('Accepted under reduced motion: no confetti, nothing moving', async ({ page }) => {
	await page.emulateMedia({ reducedMotion: 'reduce' });
	const meta = pilots[1];
	await open(page, meta.slug);
	const v = await submit(page, compiled(meta.slug).solution);
	await expect(v).toHaveAttribute('data-verdict', 'accepted');
	await expect(page.locator('[data-confetti] .c')).toHaveCount(0);
	// The counts are written straight away, not counted up.
	const total = compiled(meta.slug).tests.length;
	await expect(v.locator('.sub')).toContainText(`${total} / ${total} tests passed`, { timeout: 100 });
});

test('a runaway query on Submit is run again with more time, Stop ends it as a time limit', async ({ page }) => {
	const meta = pilots[0];
	await open(page, meta.slug);
	await submitOnly(page, 'SELECT count(*) FROM orders a, orders b, generate_series(1, 1e9)');
	const checking = page.locator('[data-checking]');
	await expect(checking).toContainText('Test 1 went past the 3 s limit', { timeout: 20_000 });
	await expect(page.locator('[data-state="checking"]')).toHaveCount(1);
	await checking.getByRole('button', { name: 'Stop' }).click();
	const v = page.locator('[data-submission="1"] [data-verdict]');
	await expect(v).toHaveAttribute('data-verdict', 'timeout');
	await expect(v).toContainText('Time limit exceeded');
	await expect(v).toContainText('Test 1 of');
	await expect(v.locator('[data-timeout-note]')).toContainText('You stopped the second run');
	const again = await submit(page, compiled(meta.slug).solution);
	await expect(again).toHaveAttribute('data-verdict', 'accepted', { timeout: 20_000 });
});

test('a right answer past the time limit is "Correct, but too slow", and not solved', async ({ page }) => {
	const slug = 'credits-and-debits-per-account';
	const p = compiled(slug);
	const last = p.tests.length;
	// The reference, made to sleep 4 s, but only on the large generated test (the last one).
	const slow = p.solution
		.replace(/;\s*$/, '')
		.replace(
			'WHERE account_id IS NOT NULL',
			'WHERE account_id IS NOT NULL\n  AND CASE WHEN (SELECT count(*) FROM transactions) > 1000 THEN (SELECT pg_sleep(4)) IS NOT NULL ELSE true END'
		);
	expect(slow).toContain('pg_sleep');
	await open(page, slug);
	await submitOnly(page, slow);
	await expect(page.locator('[data-checking]')).toContainText(`Test ${last} went past`, { timeout: 30_000 });
	const v = page.locator('[data-submission="1"] [data-verdict]');
	await expect(v).toHaveAttribute('data-verdict', 'slow', { timeout: 30_000 });
	await expect(v.getByRole('heading', { name: 'Correct, but too slow' })).toBeVisible();
	await expect(v.locator('[data-slow] li')).toHaveCount(1);
	await expect(v.locator('[data-slow]')).toContainText(new RegExp(`Test ${last} · .* took [4-9]\\.\\d s`));
	await expect(page.locator('[data-state="slow"]')).toHaveCount(1);
	await expect(page.locator('[data-state="passed"]')).toHaveCount(last - 1);
	// Not solved; the submission is listed as too slow.
	await expect(page.locator('[data-status]')).toHaveAttribute('data-status', 'attempted');
	await page.getByRole('tab', { name: 'Submissions' }).click();
	await expect(page.locator('[data-sub]').first()).toHaveAttribute('data-sub', 'slow');
	await expect(page.locator('[data-sub]').first()).toContainText('Too slow');
});

test('the results tabs switch between Run output and Submit results', async ({ page }) => {
	const meta = pilots[0];
	await open(page, meta.slug);
	await submit(page, compiled(meta.slug).solution);
	await expect(page.getByRole('tab', { name: 'Test results' })).toHaveAttribute('aria-selected', 'true');
	await page.keyboard.press('ControlOrMeta+Enter');
	await expect(page.getByRole('tab', { name: 'Output' })).toHaveAttribute('aria-selected', 'true');
	await expect(page.locator('[data-match]')).toHaveAttribute('data-match', 'true');
	await page.getByRole('tab', { name: 'Test results' }).click();
	await expect(page.locator('[data-verdict]')).toHaveAttribute('data-verdict', 'accepted');
});
