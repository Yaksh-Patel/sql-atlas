// Chunk 11: accessibility. axe (WCAG 2.1 A/AA) on every page and on the states Lighthouse never
// sees (filters open, each workspace tab, Run, wrong and accepted Submit, the shortcuts dialog,
// progress with activity), in both themes; then the keyboard paths a mouse user never tries.
// Each test gets a fresh browser context (empty storage).
import { readFileSync } from 'node:fs';
import AxeBuilder from '@axe-core/playwright';
import { expect, test, type Page } from '@playwright/test';
import type { CompiledProblem, ProblemIndex } from '../src/lib/problems/types';

test.describe.configure({ timeout: 120_000 });
// WebKit on macOS, like Safari, moves Tab only between text fields unless the system's "Keyboard
// navigation" setting is on (Option+Tab reaches the rest), and Playwright can't turn it on. Tests
// that walk the page with Tab skip WebKit; Firefox gets the equivalent pref (playwright.config.ts).
const tabSkipsControls = () => test.info().project.name === 'webkit';
// Rows and panels fade in; axe would read colours mid-fade. Reduced motion makes every
// transition instant (src/lib/motion.ts and base.css), so each scan sees the settled page.
test.use({ reducedMotion: 'reduce' });

const index = JSON.parse(readFileSync('static/data/index.json', 'utf8')) as ProblemIndex;
const byId = [...index.problems].sort((a, b) => a.id - b.id);
const withHints = byId.find((p) => p.hints.length >= 2)!;
const compiled = (slug: string) =>
	JSON.parse(readFileSync(`static/data/problems/${slug}.json`, 'utf8')) as CompiledProblem;

const THEMES = ['light', 'dark'] as const;
type Theme = (typeof THEMES)[number];

/** Pins the theme before any page script runs (the no-flash script reads the same key). */
async function useTheme(page: Page, theme: Theme) {
	await page.addInitScript((t) => {
		const key = 'sql-atlas:v1:prefs';
		let prefs: Record<string, unknown> = {};
		try {
			prefs = JSON.parse(localStorage.getItem(key) ?? '{}') ?? {};
		} catch {
			/* a broken value is replaced */
		}
		localStorage.setItem(key, JSON.stringify({ ...prefs, theme: t }));
	}, theme);
}

/** Runs axe on the page as it is now and fails with a readable list of what it found. */
async function scan(page: Page, state: string) {
	const { violations } = await new AxeBuilder({ page })
		.withTags(['wcag2a', 'wcag2aa', 'wcag21a', 'wcag21aa'])
		.analyze();
	const found = violations.flatMap((v) =>
		v.nodes.map((n) => `${v.id} (${v.impact}): ${n.target.join(' ')}\n    ${n.failureSummary?.replace(/\n/g, '\n    ')}`)
	);
	expect.soft(found, `axe violations on ${state}`).toEqual([]);
}

async function openProblem(page: Page, slug: string) {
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
	const panel = page.locator('[data-submission]');
	const before = (await panel.count()) ? Number(await panel.getAttribute('data-submission')) : 0;
	await type(page, sql);
	await page.keyboard.press('ControlOrMeta+Shift+Enter');
	await expect(page.locator(`[data-submission="${before + 1}"] [data-verdict="${verdict}"]`)).toBeVisible({
		timeout: 20_000
	});
}

/** One solved and one attempted problem, with submissions, as the store writes them. */
async function seedProgress(page: Page) {
	const [a, b] = byId;
	await page.evaluate(
		({ a, b, aCode }) => {
			const now = new Date().toISOString();
			localStorage.setItem(
				'sql-atlas:v1:progress',
				JSON.stringify({
					version: 1,
					progress: {
						[a]: { status: 'solved', firstSolvedAt: now, lastAttemptAt: now, runs: 2, submits: 1, bestCode: aCode },
						[b]: { status: 'attempted', lastAttemptAt: now, runs: 1, submits: 1 }
					}
				})
			);
			localStorage.setItem(
				`sql-atlas:v1:subs:${a}`,
				JSON.stringify([{ at: now, verdict: 'accepted', code: aCode, passed: 6, total: 6, ms: 12 }])
			);
			localStorage.setItem(
				`sql-atlas:v1:subs:${b}`,
				JSON.stringify([{ at: now, verdict: 'wrong', code: 'SELECT 1', passed: 0, total: 6 }])
			);
		},
		{ a: a.slug, b: b.slug, aCode: compiled(a.slug).solution }
	);
}

for (const theme of THEMES) {
	test.describe(`axe, ${theme} theme`, () => {
		// axe reads the DOM and computed styles, which don't differ between engines here, and
		// Playwright's Firefox crashes after several axe runs in one tab. Chrome is enough.
		test.skip(({ browserName }) => browserName !== 'chromium', 'axe runs in Chrome only');
		test.beforeEach(({ page }) => useTheme(page, theme));

		test('home, about, 404 and progress, empty and with activity', async ({ page }) => {
			await page.goto('');
			await expect(page.locator('html')).toHaveAttribute('data-theme', theme);
			await expect(page.locator('[data-next="start"]')).toBeVisible();
			await expect(page.locator('[data-home-plans] [data-plan-row]')).toHaveCount(index.plans.length);
			await scan(page, 'home (first visit)');
			await page.goto('about/');
			await scan(page, 'about');
			await page.goto('no-such-page/');
			await expect(page.locator('h1')).toBeVisible();
			await scan(page, '404');
			await page.goto('progress/');
			await expect(page.locator('h1')).toBeVisible();
			await scan(page, 'progress (empty)');

			await seedProgress(page);
			await page.reload();
			await expect(page.getByRole('heading', { name: 'Recent submissions' })).toBeVisible();
			await page.getByLabel(/Type reset/i).fill('reset');
			await scan(page, 'progress (with activity, reset armed)');
			await page.goto('');
			await expect(page.locator('[data-next="continue"]')).toBeVisible();
			await expect(page.locator('[data-home-solved] .big')).toHaveText('1');
			await scan(page, 'home (with activity)');
		});

		test('study plans: the list, a plan with progress, a problem opened from a plan', async ({ page }) => {
			const plan = index.plans[0];
			await page.goto('plans/');
			await expect(page.locator('article[data-ready]')).toBeVisible();
			await scan(page, 'plans');
			await page.goto(`plans/${plan.slug}/`);
			await expect(page.locator('article[data-ready]')).toBeVisible();
			await scan(page, 'plan (first visit)');
			const [a, b] = plan.sections[0].problems;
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
				},
				{ a, b }
			);
			await page.reload();
			await expect(page.locator('[data-plan-next]')).toBeVisible();
			await scan(page, 'plan (with progress)');
			await page.goto(`problems/${b}/?plan=${plan.slug}`);
			await expect(page.locator('[data-plan-step]')).toBeVisible();
			await scan(page, 'workspace (opened from a plan)');
		});

		test('problem list: default, filtered, every filter open', async ({ page }) => {
			await page.goto('problems/');
			await expect(page.locator('section[data-ready]')).toBeVisible();
			await scan(page, 'list (default)');

			await page.getByRole('group', { name: 'Difficulty' }).getByRole('button', { name: /^Medium/ }).click();
			for (const name of ['Category', 'Domain', 'Status']) {
				await page.getByRole('button', { name: new RegExp(`^${name}`) }).click();
				await expect(page.getByRole('group', { name: `${name} filter` })).toBeVisible();
				await page.getByRole('group', { name: `${name} filter` }).getByRole('checkbox').first().check();
				await scan(page, `list (${name} open, with picks)`);
				await page.keyboard.press('Escape');
			}
			await expect(page.getByRole('button', { name: 'Clear all' })).toBeVisible();
			await scan(page, 'list (filtered)');

			// A filter set that matches nothing shows the empty state.
			await page.goto('problems/?q=zzzzzz-no-match');
			await expect(page.getByText('No problems match.')).toBeVisible();
			await scan(page, 'list (no match)');
		});

		test('workspace: every tab, Run, wrong and accepted Submit, shortcuts', async ({ page }) => {
			const p = compiled(withHints.slug);
			await openProblem(page, withHints.slug);
			await scan(page, 'workspace (description)');

			const tab = (name: string) => page.getByRole('tablist', { name: 'Problem details' }).getByRole('tab', { name });
			await tab('Tables').click();
			await scan(page, 'workspace (tables)');
			await tab('Hints').click();
			await page.getByRole('button', { name: 'Show hint 1' }).click();
			await expect(page.locator('[data-hint="1"] p')).toBeVisible();
			await scan(page, 'workspace (hints, one revealed)');
			await tab('Solution').click();
			await scan(page, 'workspace (solution gate)');
			await page.getByRole('button', { name: 'Show solution' }).click();
			await scan(page, 'workspace (solution)');

			// Run: the result table and the match line.
			await type(page, p.solution);
			await page.keyboard.press('ControlOrMeta+Enter');
			await expect(page.locator('[data-match]')).toBeVisible({ timeout: 20_000 });
			await scan(page, 'workspace (after Run)');

			// Run with an error.
			await type(page, 'SELECT nope FROM');
			await page.keyboard.press('ControlOrMeta+Enter');
			await expect(page.locator('[data-run="error"]')).toBeVisible({ timeout: 20_000 });
			await scan(page, 'workspace (Run error)');

			// Wrong answer: the verdict, the diff and the test's input tables.
			const wrong = `SELECT * FROM (${p.solution.replace(/;\s*$/, '')}) s LIMIT 1`;
			await submit(page, wrong, 'wrong');
			await scan(page, 'workspace (wrong answer)');
			await page.getByLabel('Show only differing rows').check();
			await scan(page, 'workspace (wrong answer, differing rows only)');
			// Chunk 21c: the results maximised, and what the test checks shown in full.
			const max = page.getByRole('button', { name: 'Maximise results' });
			await max.click();
			await expect(max).toHaveAttribute('aria-pressed', 'true');
			const more = page.getByRole('button', { name: 'more' });
			if (await more.count()) await more.click();
			await scan(page, 'workspace (wrong answer, results maximised)');
			await max.click();

			await submit(page, p.solution, 'accepted');
			await scan(page, 'workspace (accepted)');

			await tab(/^Submissions/).click();
			await page.locator('.sub summary').first().click();
			await scan(page, 'workspace (submissions, one open)');

			await page.getByRole('button', { name: 'Keyboard shortcuts' }).click();
			await expect(page.getByRole('dialog', { name: 'Keyboard shortcuts' })).toBeVisible();
			await scan(page, 'workspace (shortcuts dialog)');
			await page.keyboard.press('Escape');

			// The find panel inside the editor.
			await page.locator('.cm-content').focus();
			await page.keyboard.press('ControlOrMeta+f');
			await expect(page.locator('.cm-search')).toBeVisible();
			await scan(page, 'workspace (find panel)');
			await page.keyboard.press('Escape');

			// Focus mode hides the problem pane.
			await page.getByRole('button', { name: 'Focus mode' }).click();
			await scan(page, 'workspace (focus mode)');
		});

		test('workspace: a slow Submit, running again and "Correct, but too slow"', async ({ page }) => {
			const slug = 'credits-and-debits-per-account';
			// Right, but 6 s on the large last test: long enough to scan while it runs again.
			const slow = compiled(slug)
				.solution.replace(/;\s*$/, '')
				.replace(
					'WHERE account_id IS NOT NULL',
					'WHERE account_id IS NOT NULL AND CASE WHEN (SELECT count(*) FROM transactions) > 1000 THEN (SELECT pg_sleep(6)) IS NOT NULL ELSE true END'
				);
			await openProblem(page, slug);
			await type(page, slow);
			await page.keyboard.press('ControlOrMeta+Shift+Enter');
			await expect(page.locator('[data-checking]')).toBeVisible({ timeout: 30_000 });
			await scan(page, 'workspace (Submit running a test again)');
			await expect(page.locator('[data-verdict="slow"]')).toBeVisible({ timeout: 30_000 });
			await scan(page, 'workspace (correct, but too slow)');
		});

		test('workspace: the custom test tab, empty, created, run, and with bad rows', async ({ page }) => {
			const p = compiled(withHints.slug);
			await openProblem(page, withHints.slug);
			const results = (name: string) =>
				page.getByRole('tablist', { name: 'Results' }).getByRole('tab', { name, exact: true });
			await results('Custom test').click();
			await scan(page, 'workspace (custom test, none yet)');
			await page.locator('[data-custom-create]').click();
			await expect(page.locator('[data-custom-editor] .cm-content')).toBeVisible();
			await scan(page, 'workspace (custom test, created)');

			// A wrong query beside the reference solution's output.
			const main = page.locator('#pane-editor .cm-content');
			await main.focus();
			await page.keyboard.press('ControlOrMeta+a');
			await page.keyboard.insertText(`SELECT * FROM (${p.solution.replace(/;\s*$/, '')}) s LIMIT 1`);
			await page.locator('[data-custom-run]').click();
			await expect(page.locator('#rpanel-output [data-match]')).toBeVisible({ timeout: 20_000 });
			await scan(page, 'workspace (custom test, run)');

			await results('Custom test').click();
			const rows = page.locator('[data-custom-editor] .cm-content');
			await rows.focus();
			await page.keyboard.press('ControlOrMeta+a');
			await page.keyboard.insertText('DELETE FROM nothing;');
			await page.locator('[data-custom-run]').click();
			await expect(page.locator('[data-custom-error]')).toBeVisible({ timeout: 20_000 });
			await scan(page, 'workspace (custom test, bad rows)');
		});
	});
}

// ---- Keyboard ----

test('the skip link is the first stop and moves focus to the main content', async ({ page }) => {
	test.skip(tabSkipsControls(), 'Tab skips buttons and links in WebKit on macOS');
	await page.goto('problems/');
	await expect(page.locator('section[data-ready]')).toBeVisible();
	await page.keyboard.press('Tab');
	const skip = page.getByRole('link', { name: 'Skip to content' });
	await expect(skip).toBeFocused();
	await expect(skip).toBeInViewport();
	await page.keyboard.press('Enter');
	await expect(page.locator('main')).toBeFocused();
	// The next Tab lands inside main, not back in the header.
	await page.keyboard.press('Tab');
	expect(await page.evaluate(() => !!document.activeElement?.closest('main'))).toBe(true);
});

test('home: Tab goes from the top line through the three tiles to the topics, in reading order', async ({ page }) => {
	test.skip(tabSkipsControls(), 'Tab skips buttons and links in WebKit on macOS');
	await page.goto('');
	await expect(page.locator('[data-next="start"]')).toBeVisible();
	await page.getByRole('link', { name: 'Browse problems', exact: true }).focus();
	const order = [
		page.locator('[data-next="start"]'),
		page.getByRole('link', { name: 'Start solving', exact: true }),
		page.locator('.tiles a[href$="/progress/"]'),
		page.locator('[data-home-plans]'),
		page.locator('.cats a').first()
	];
	for (const stop of order) {
		await page.keyboard.press('Tab');
		await expect(stop).toBeFocused();
	}
});

test('every focusable element shows a visible focus indicator, in both themes', async ({ page }) => {
	test.skip(tabSkipsControls(), 'Tab skips buttons and links in WebKit on macOS');
	test.setTimeout(180_000);
	for (const theme of THEMES) {
		await page.goto('');
		await page.evaluate((t) => localStorage.setItem('sql-atlas:v1:prefs', JSON.stringify({ theme: t })), theme);
		for (const path of ['', 'problems/', `problems/${byId[0].slug}/`, 'progress/', 'about/', 'no-such-page/']) {
			await page.goto(path);
			await expect(page.locator('html')).toHaveAttribute('data-theme', theme);
			if (path.startsWith('problems/') && path !== 'problems/') await expect(page.locator('.cm-content')).toBeVisible();
			// Tab through the page; every stop must draw an outline or a box-shadow ring.
			const seen = new Set<string>();
			for (let i = 0; i < 100; i++) {
				await page.keyboard.press('Tab');
				const probe = () => page.evaluate(async () => {
					// Two frames, so colour transitions (instant under reduced motion) have settled.
					await new Promise((r) => requestAnimationFrame(() => requestAnimationFrame(r)));
					const el = document.activeElement as HTMLElement | null;
					if (!el || el === document.body) return null;
					const drawn = (cs: CSSStyleDeclaration) =>
						(cs.outlineStyle !== 'none' && parseFloat(cs.outlineWidth) >= 1) ||
						(cs.boxShadow !== 'none' && cs.boxShadow !== '');
					let ring = drawn(getComputedStyle(el));
					const editor = el.classList.contains('cm-content');
					// The editor frames itself (.cm-editor.cm-focused), not its contenteditable.
					if (editor) ring = drawn(getComputedStyle(el.closest('.cm-editor')!));
					// A splitter's ring is its own line and grip turning accent (Splitter.svelte).
					if (el.getAttribute('role') === 'separator') {
						const probe = document.createElement('span');
						probe.style.color = 'var(--accent)';
						document.body.append(probe);
						const accent = getComputedStyle(probe).color;
						probe.remove();
						ring = getComputedStyle(el, '::before').backgroundColor === accent;
					}
					// Document position keeps two links with the same text apart.
					const at = [...document.querySelectorAll('*')].indexOf(el);
					const id = `${at} ${el.tagName.toLowerCase()}.${[...el.classList].join('.')}:${(el.textContent ?? '').trim().slice(0, 30)}`;
					return { id, ring, editor };
				});
				let info = await probe();
				// Under a loaded machine a style can lag the focus change; look again before failing.
				for (let k = 0; info && !info.ring && k < 10; k++) {
					await page.waitForTimeout(100);
					info = await probe();
				}
				if (!info || seen.has(info.id)) break; // wrapped around
				seen.add(info.id);
				expect(info.ring, `${theme} ${path || 'home'}: ${info.id} has no focus outline`).toBe(true);
				if (info.editor) await page.keyboard.press('Escape'); // so the next Tab leaves it
			}
			expect(seen.size, `${path || 'home'} has focusable elements`).toBeGreaterThan(3);
		}
	}
});

test('workspace splitters move with the arrow keys and say where they are', async ({ page }) => {
	await page.goto(`problems/${byId[0].slug}/`);
	await expect(page.locator('.cm-content')).toBeVisible();
	const left = page.getByRole('separator', { name: 'Resize problem and editor panes' });
	await expect(left).toHaveAttribute('aria-orientation', 'vertical');
	await expect(left).toHaveAttribute('aria-valuemin', '0');
	await expect(left).toHaveAttribute('aria-valuemax', '100');
	const pane = page.locator('#pane-left');
	const width = async () => (await pane.boundingBox())!.width;
	const now = Number(await left.getAttribute('aria-valuenow'));
	const w0 = await width();
	await left.focus();
	await page.keyboard.press('ArrowRight');
	await expect.poll(width).toBeGreaterThan(w0);
	await expect.poll(async () => Number(await left.getAttribute('aria-valuenow'))).toBeGreaterThan(now);
	await page.keyboard.press('Home');
	await expect(left).toHaveAttribute('aria-valuenow', '0');
	await page.keyboard.press('End');
	await expect(left).toHaveAttribute('aria-valuenow', '100');
	await page.keyboard.press('Enter'); // back to the default
	await expect.poll(async () => Math.abs((await width()) - w0)).toBeLessThan(2);

	const mid = page.getByRole('separator', { name: 'Resize editor and results' });
	await expect(mid).toHaveAttribute('aria-orientation', 'horizontal');
	const editor = page.locator('#pane-editor');
	const h0 = (await editor.boundingBox())!.height;
	await mid.focus();
	await page.keyboard.press('Shift+ArrowUp');
	await expect.poll(async () => (await editor.boundingBox())!.height).toBeLessThan(h0 - 32);
});

test('workspace by keyboard: tabs with arrows, editor in and out, Run, dialog focus', async ({ page }) => {
	const meta = byId[0];
	await openProblem(page, meta.slug);

	// Problem tabs: arrows move the selection and focus, as in the ARIA tabs pattern.
	const desc = page.getByRole('tab', { name: 'Description' });
	await desc.focus();
	await page.keyboard.press('ArrowRight');
	const tables = page.getByRole('tab', { name: 'Tables' });
	await expect(tables).toBeFocused();
	await expect(tables).toHaveAttribute('aria-selected', 'true');
	await expect(page.getByRole('tabpanel', { name: 'Tables' })).toBeVisible();
	await page.keyboard.press('End');
	await expect(page.getByRole('tab', { name: /^Notes/ })).toBeFocused();
	await page.keyboard.press('Home');
	await expect(desc).toBeFocused();
	await page.keyboard.press('ArrowLeft'); // wraps
	await expect(page.getByRole('tab', { name: /^Notes/ })).toBeFocused();
	await page.keyboard.press('ArrowLeft');
	await expect(page.getByRole('tab', { name: /^Submissions/ })).toBeFocused();

	// The editor takes Tab for indentation; Escape then Tab leaves it.
	await page.locator('.cm-content').focus();
	await page.keyboard.press('ControlOrMeta+a');
	await page.keyboard.insertText('SELECT 1');
	await page.keyboard.press('Tab');
	await expect(page.locator('.cm-content')).toBeFocused();
	await page.keyboard.press('Escape');
	await page.keyboard.press('Tab');
	await expect(page.locator('.cm-content')).not.toBeFocused();
	await page.keyboard.press('Shift+Tab');
	await expect(page.locator('.cm-content')).toBeFocused();

	// Run from the keyboard, and the result is announced in one short line.
	await page.keyboard.press('ControlOrMeta+a');
	await page.keyboard.insertText(compiled(meta.slug).solution);
	await page.keyboard.press('ControlOrMeta+Enter');
	const live = page.locator('[data-announce]');
	await expect(live).toHaveAttribute('aria-live', 'polite');
	await expect(live).toContainText(/rows?/, { timeout: 20_000 });
	await expect(live).toContainText('matches the expected output');

	// The shortcuts dialog: opens on its button, focus moves in, Escape closes, focus returns.
	const opener = page.getByRole('button', { name: 'Keyboard shortcuts' });
	await opener.focus();
	await page.keyboard.press('Enter');
	const dialog = page.getByRole('dialog', { name: 'Keyboard shortcuts' });
	await expect(dialog).toBeVisible();
	expect(await dialog.evaluate((d) => d.contains(document.activeElement))).toBe(true);
	// Tab stays inside the modal dialog.
	for (let i = 0; i < 3; i++) {
		await page.keyboard.press('Tab');
		expect(await dialog.evaluate((d) => d.contains(document.activeElement) || document.activeElement === document.body)).toBe(true);
	}
	await page.keyboard.press('Escape');
	await expect(dialog).toBeHidden();
	await expect(opener).toBeFocused();
});

test('a Submit verdict is announced once, briefly', async ({ page }) => {
	const meta = byId[0];
	await openProblem(page, meta.slug);
	await submit(page, 'SELECT 1', 'wrong');
	const live = page.locator('[data-announce]');
	await expect(live).toContainText(/Wrong answer on test 1 of \d+/);
	// The big results panel itself is not a live region (it would read out whole tables).
	await expect(page.locator('#rpanel-tests')).not.toHaveAttribute('aria-live', /.+/);
	await submit(page, compiled(meta.slug).solution, 'accepted');
	await expect(live).toContainText(/Accepted: all \d+ tests passed/);
});

test('filter popovers open, close on Escape and give focus back', async ({ page }) => {
	test.skip(tabSkipsControls(), 'Tab skips buttons and links in WebKit on macOS');
	await page.goto('problems/');
	await expect(page.locator('section[data-ready]')).toBeVisible();
	const trigger = page.getByRole('button', { name: /^Domain/ });
	await trigger.focus();
	await page.keyboard.press('Enter');
	await expect(trigger).toHaveAttribute('aria-expanded', 'true');
	await page.keyboard.press('Tab');
	const first = page.getByRole('group', { name: 'Domain filter' }).getByRole('checkbox').first();
	await expect(first).toBeFocused();
	await page.keyboard.press('Space');
	await expect(first).toBeChecked();
	await expect(page).toHaveURL(/domain=/);
	await page.keyboard.press('Escape');
	await expect(trigger).toHaveAttribute('aria-expanded', 'false');
	await expect(trigger).toBeFocused();

	// The count of matching problems is the only live text, not the whole filter row.
	await expect(page.locator('[data-shown]')).toHaveAttribute('aria-live', 'polite');
	await expect(page.locator('[data-shown]').locator('..')).not.toHaveAttribute('aria-live', /.+/);

	// `/` jumps to search from anywhere on the page.
	await page.locator('body').click({ position: { x: 5, y: 400 } });
	await page.keyboard.press('/');
	await expect(page.getByRole('searchbox', { name: 'Search problems' })).toBeFocused();
});

test('buttons that disappear when pressed hand focus on, never to the page', async ({ page }) => {
	test.skip(tabSkipsControls(), 'Tab skips buttons and links in WebKit on macOS');
	// Hints: the revealed hint takes focus; the next button is one Tab away.
	await page.goto(`problems/${withHints.slug}/`);
	await expect(page.locator('.cm-content')).toBeVisible();
	await page.getByRole('tab', { name: 'Hints' }).click();
	await page.getByRole('button', { name: 'Show hint 1' }).focus();
	await page.keyboard.press('Enter');
	await expect(page.locator('[data-hint="1"] p')).toBeFocused();
	await page.keyboard.press('Tab');
	await expect(page.getByRole('button', { name: 'Show hint 2' })).toBeFocused();

	// Solution: the reference solution's heading takes focus.
	await page.getByRole('tab', { name: 'Solution' }).click();
	await page.getByRole('button', { name: 'Show solution' }).focus();
	await page.keyboard.press('Enter');
	await expect(page.getByRole('heading', { name: 'Reference solution' })).toBeFocused();

	// Filter chips: removing one focuses the next; removing the last focuses search.
	await page.goto('problems/?difficulty=easy,medium');
	await expect(page.locator('section[data-ready]')).toBeVisible();
	await page.getByRole('button', { name: /^Remove filter Easy/ }).focus();
	await page.keyboard.press('Enter');
	await expect(page.getByRole('button', { name: /^Remove filter Medium/ })).toBeFocused();
	await page.keyboard.press('Enter');
	await expect(page.getByRole('searchbox', { name: 'Search problems' })).toBeFocused();
	await expect(page).toHaveURL(/\/problems\/$/);

	// Match any / all is a radio group: arrows move the choice (it counts from two categories).
	const [c1, c2] = index.categories;
	await page.goto(`problems/?cat=${c1.slug},${c2.slug}`);
	await expect(page.locator('section[data-ready]')).toBeVisible();
	await page.getByRole('button', { name: /^Category/ }).click();
	const any = page.getByRole('radio', { name: 'Match any' });
	await expect(any).toHaveAttribute('tabindex', '0');
	await expect(page.getByRole('radio', { name: 'Match all' })).toHaveAttribute('tabindex', '-1');
	await any.focus();
	await page.keyboard.press('ArrowRight');
	await expect(page.getByRole('radio', { name: 'Match all' })).toBeFocused();
	await expect(page.getByRole('radio', { name: 'Match all' })).toHaveAttribute('aria-checked', 'true');
});
