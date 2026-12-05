<script lang="ts">
	import { onMount } from 'svelte';
	import { fade } from 'svelte/transition';
	import { resolve } from '$app/paths';
	import DesktopNotice from '#lib/components/DesktopNotice.svelte';
	import EngineChip from '#lib/components/EngineChip.svelte';
	import RunOutput from '#lib/components/RunOutput.svelte';
	import SqlEditor from '#lib/components/SqlEditor.svelte';
	import TestStrip from '#lib/components/TestStrip.svelte';
	import Verdict from '#lib/components/Verdict.svelte';
	import { progress } from '#lib/progress/index.js';
	import type { SampleTable } from '#lib/problems/types.js';
	import { submitAll, type SubmitVerdict, type TestState } from '#lib/verdict.js';
	import { engine, type RunOutcome } from '#lib/engine/client.svelte.js';
	import { compare, type CompareResult } from '#lib/grader/compare.js';
	import ResultTable from '#lib/components/ResultTable.svelte';
	import SchemaCard from '#lib/components/SchemaCard.svelte';
	import Splitter from '#lib/components/Splitter.svelte';
	import { ms } from '#lib/motion.js';
	import { EDITOR_FONT, editorFontSize, readPrefs, writePrefs } from '#lib/prefs.js';
	import type { PageProps } from './$types';

	let { data }: PageProps = $props();
	const p = $derived(data.problem);
	const m = $derived(p.meta);
	const num = (id: number) => String(id).padStart(4, '0');
	const catLabel = $derived(new Map(data.categories.map((c) => [c.slug, c.label])));
	const domainLabel = $derived(new Map(data.domains.map((d) => [d.slug, d.label])));
	const listHref = (query: string) => `${resolve('/problems')}/?${query}`;
	const problemHref = (slug: string) => `${resolve('/problems/[slug]', { slug })}/`;
	const sampleRows = $derived(new Map(p.sampleTables.map((t) => [t.name, t.data.rows.length])));
	const tableTypes = $derived(
		new Map(p.tables.map((t) => [t.name, t.columns.map((c) => c.type)]))
	);
	const sample = $derived(p.tests[0]);
	const hidden = $derived(p.tests.length - 1);

	// ---- Panes: sizes are fractions of the container, clamped to the minimum widths ----
	const MIN_LEFT = 320;
	const MIN_RIGHT = 420;
	const MIN_EDITOR = 120;
	const MIN_RESULTS = 120;
	const BAR = 8; // splitter thickness
	const DEFAULT_LEFT = 0.42;
	const DEFAULT_EDITOR = 0.56;

	let leftFrac = $state(DEFAULT_LEFT);
	let editorFrac = $state(DEFAULT_EDITOR);
	let focus = $state(false);
	let panesW = $state(0);
	let rightH = $state(0);

	const clamp = (v: number, lo: number, hi: number) => Math.max(lo, Math.min(Math.max(lo, hi), v));
	const leftMax = $derived(panesW - MIN_RIGHT - BAR);
	const leftPx = $derived(clamp(leftFrac * panesW, MIN_LEFT, leftMax));
	const editorMax = $derived(rightH - MIN_RESULTS - BAR);
	const editorPx = $derived(clamp(editorFrac * rightH, MIN_EDITOR, editorMax));

	let saveTimer: ReturnType<typeof setTimeout> | undefined;
	function save() {
		clearTimeout(saveTimer);
		saveTimer = setTimeout(
			() => writePrefs({ panes: { left: leftFrac, editor: editorFrac, focus } }),
			150
		);
	}
	function resizeLeft(px: number) {
		if (panesW) leftFrac = clamp(px, MIN_LEFT, leftMax) / panesW;
		save();
	}
	function resizeEditor(px: number) {
		if (rightH) editorFrac = clamp(px, MIN_EDITOR, editorMax) / rightH;
		save();
	}
	function toggleFocus() {
		focus = !focus;
		save();
	}

	onMount(() => {
		const saved = readPrefs().panes;
		const frac = (v: unknown, d: number) =>
			typeof v === 'number' && v > 0 && v < 1 ? v : d;
		leftFrac = frac(saved?.left, DEFAULT_LEFT);
		editorFrac = frac(saved?.editor, DEFAULT_EDITOR);
		focus = saved?.focus === true;
		fontSize = editorFontSize(readPrefs());
		mac = /Mac|iPhone|iPad/.test(navigator.platform || navigator.userAgent);
		// Same query as the CSS below: narrow or touch-only screens get the notice, not the
		// workspace, so they must not download and boot a ~400 MB engine.
		const narrow = matchMedia('(max-width: 1023.98px), (hover: none) and (pointer: coarse)');
		const sync = () => (desktop = !narrow.matches);
		sync();
		narrow.addEventListener('change', sync);
		mounted = true;
		const off = progress.subscribe(() => progVersion++);
		addEventListener('pagehide', flushDraft);
		return () => {
			narrow.removeEventListener('change', sync);
			removeEventListener('pagehide', flushDraft);
			off();
			flushDraft();
			clearTimeout(saveTimer);
			clearTimeout(resetTimer);
		};
	});

	// ---- Progress: status badge and drafts ----
	// Read only after mount: the prerendered HTML knows nothing of this browser's progress.
	let mounted = $state(false);
	let progVersion = $state(0);
	const status = $derived.by(() => {
		void progVersion;
		return mounted ? progress.get(m.slug)?.status : undefined;
	});

	/** The editor's text when the problem opens: this browser's draft, else the starter. */
	const openingDoc = $derived(progress.getDraft(m.slug) ?? p.starter);

	const DRAFT_DELAY = 400;
	let draftTimer: ReturnType<typeof setTimeout> | undefined;
	let pendingDraft: { slug: string; code: string; starter: string } | null = null;
	function onEdit(code: string) {
		pendingDraft = { slug: m.slug, code, starter: p.starter };
		clearTimeout(draftTimer);
		draftTimer = setTimeout(flushDraft, DRAFT_DELAY);
	}
	/** Saves the pending draft now (also on leaving the problem or the page). */
	function flushDraft() {
		clearTimeout(draftTimer);
		if (!pendingDraft) return;
		const { slug, code, starter } = pendingDraft;
		pendingDraft = null;
		if (code === starter) progress.clearDraft(slug);
		else progress.saveDraft(slug, code);
	}

	// ---- Left pane tabs ----
	const TABS = [
		{ id: 'description', label: 'Description' },
		{ id: 'tables', label: 'Tables' }
	] as const;
	type TabId = (typeof TABS)[number]['id'];
	let tab: TabId = $state('description');
	let leftBody: HTMLElement | undefined = $state();

	function selectTab(id: TabId) {
		tab = id;
		leftBody?.scrollTo({ top: 0 });
	}
	function tabKey(e: KeyboardEvent) {
		const i = TABS.findIndex((t) => t.id === tab);
		const next =
			e.key === 'ArrowRight'
				? (i + 1) % TABS.length
				: e.key === 'ArrowLeft'
					? (i - 1 + TABS.length) % TABS.length
					: -1;
		if (next === -1) return;
		e.preventDefault();
		selectTab(TABS[next].id);
		document.getElementById(`tab-${TABS[next].id}`)?.focus();
	}

	// Reset the tab when moving to another problem (prev/next keep this component).
	let lastSlug = '';
	$effect.pre(() => {
		if (m.slug !== lastSlug) {
			lastSlug = m.slug;
			tab = 'description';
			leftBody?.scrollTo({ top: 0 });
		}
	});

	// ---- Editor and Run ----
	let editor: SqlEditor | undefined = $state();
	let fontSize = $state<number>(EDITOR_FONT.default);
	let mac = $state(true);
	let running = $state(false);
	let submitting = $state(false);
	const busy = $derived(running || submitting);
	let outcome: RunOutcome | null = $state(null);
	let match: CompareResult | null = $state(null);
	let resultsTab: 'output' | 'tests' = $state('output');
	let testStates: TestState[] = $state([]);
	let verdict: SubmitVerdict | null = $state(null);
	let inputs: SampleTable[] | null = $state(null);
	/** Counts submissions on this page; tests use it to tell a new verdict from the last one. */
	let submissions = $state(0);
	let confirmReset = $state(false);
	let resetTimer: ReturnType<typeof setTimeout> | undefined;

	let desktop = $state(false);

	// Start the engine as soon as the workspace shows (the user reads the problem meanwhile),
	// and load this problem's test datasets into it, again whenever the problem changes.
	$effect(() => {
		if (!desktop) return;
		engine.start();
		engine.use({ slug: p.meta.slug, schemaSql: p.schemaSql, tests: p.tests.map((t) => t.setupSql) });
	});

	// A new problem starts with a clean output pane.
	let outputSlug = '';
	$effect.pre(() => {
		if (m.slug !== outputSlug) {
			outputSlug = m.slug;
			flushDraft();
			outcome = null;
			match = null;
			verdict = null;
			inputs = null;
			testStates = [];
			resultsTab = 'output';
			confirmReset = false;
		}
	});

	const waiting = $derived.by(() => {
		if (!busy) return null;
		const s = engine.status;
		if (s.state === 'downloading')
			return `Waiting for PostgreSQL to load (${s.total ? Math.floor((s.loaded / s.total) * 100) : 0}%)…`;
		if (s.state === 'idle' || s.state === 'starting') return 'Waiting for PostgreSQL to start…';
		if (s.state === 'restarting') return 'Waiting for PostgreSQL to restart…';
		return null;
	});

	async function run() {
		if (busy || !editor) return;
		const slug = m.slug;
		const sql = editor.getDoc();
		running = true;
		resultsTab = 'output';
		editor.markError(null);
		try {
			const r = await engine.run(sql, 0);
			if (slug !== m.slug) return; // moved to another problem meanwhile
			outcome = r;
			match =
				r.kind === 'ok'
					? compare(r.result, p.tests[0].expected, {
							ordered: m.ordered,
							compareColumnNames: m.compareColumnNames,
							floatTolerance: m.floatTolerance
						})
					: null;
			if (r.kind === 'error') editor.markError(r.line);
			if (r.kind === 'ok' || r.kind === 'error') progress.recordRun(slug, sql);
		} finally {
			running = false;
		}
	}

	const compareOpts = $derived({
		ordered: m.ordered,
		compareColumnNames: m.compareColumnNames,
		floatTolerance: m.floatTolerance
	});

	async function submit() {
		if (busy || !editor) return;
		const slug = m.slug;
		const sql = editor.getDoc();
		const tests = p.tests;
		submitting = true;
		submissions++;
		resultsTab = 'tests';
		verdict = null;
		inputs = null;
		testStates = tests.map(() => 'pending');
		editor.markError(null);
		try {
			const v = await submitAll({
				expected: tests.map((t) => t.expected),
				compare: compareOpts,
				run: (i) => engine.run(sql, i),
				onTest: (i, state) => {
					if (slug === m.slug) testStates[i] = state;
				},
				// Each test takes about a millisecond; a short beat lets the strip tick in visibly.
				pause: () => new Promise((r) => setTimeout(r, ms(70)))
			});
			if (slug !== m.slug) return;
			verdict = v;
			if (v.kind === 'error') editor.markError(v.line);
			if (v.kind === 'accepted') {
				progress.recordSubmit(slug, sql, v.kind, { passed: v.total, total: v.total, ms: v.ms });
			} else if (v.kind === 'wrong' || v.kind === 'error' || v.kind === 'timeout') {
				progress.recordSubmit(slug, sql, v.kind, { passed: v.test, total: v.total });
			}
			if (v.kind === 'wrong' || v.kind === 'error') inputs = await loadInputs(slug, v.test);
		} finally {
			submitting = false;
		}
	}

	/** The failing test's tables, read back from the engine (the example's come with the page). */
	async function loadInputs(slug: string, test: number): Promise<SampleTable[] | null> {
		if (test === 0) return p.sampleTables;
		const out: SampleTable[] = [];
		for (const t of p.sampleTables) {
			const r = await engine.run(`SELECT * FROM "${t.name}"`, test);
			if (slug !== m.slug) return null;
			if (r.kind === 'ok') out.push({ name: t.name, data: r.result });
		}
		return out;
	}

	function selectResults(id: 'output' | 'tests') {
		resultsTab = id;
	}
	function resultsKey(e: KeyboardEvent) {
		if (e.key !== 'ArrowRight' && e.key !== 'ArrowLeft') return;
		e.preventDefault();
		const next = resultsTab === 'output' ? 'tests' : 'output';
		resultsTab = next;
		document.getElementById(`rtab-${next}`)?.focus();
	}

	function resizeFont(delta: number) {
		fontSize = Math.max(EDITOR_FONT.min, Math.min(EDITOR_FONT.max, fontSize + delta));
		writePrefs({ editorFontSize: fontSize });
	}

	function reset() {
		if (!confirmReset) {
			confirmReset = true;
			clearTimeout(resetTimer);
			resetTimer = setTimeout(() => (confirmReset = false), 4000);
			return;
		}
		clearTimeout(resetTimer);
		confirmReset = false;
		editor?.setDoc(p.starter);
	}

	const runKeys = $derived(mac ? '⌘↵' : 'Ctrl+↵');
	const submitKeys = $derived(mac ? '⌘⇧↵' : 'Ctrl+Shift+↵');
</script>

<svelte:head>
	<title>{num(m.id)} · {m.title} · SQL Atlas</title>
	<meta
		name="description"
		content="{m.title}: a {m.difficulty} PostgreSQL practice problem ({m.categories
			.map((c) => catLabel.get(c) ?? c)
			.join(', ')}). Graded in your browser."
	/>
</svelte:head>

<div class="narrow">
	<DesktopNotice />
</div>

<div class="ws">
	<div class="bar">
		<a class="back" href={`${resolve('/problems')}/`}>
			<svg viewBox="0 0 16 16" aria-hidden="true"><path d="M10 3 5 8l5 5" /></svg>
			Problems
		</a>
		<h1>
			<span class="num">{num(m.id)}</span>
			<span class="title">{m.title}</span>
		</h1>
		<span class="pill pill--{m.difficulty}">{m.difficulty}</span>
		{#if status}
			<span class="status status--{status}" data-status={status} in:fade={{ duration: ms(160) }}
				><span aria-hidden="true">{status === 'solved' ? '✓' : '◐'}</span>
				{status === 'solved' ? 'Solved' : 'Attempted'}</span
			>
		{/if}
		<nav class="pn" aria-label="Neighbouring problems">
			{#if data.prev}
				<a class="btn btn--sm" href={problemHref(data.prev.slug)} title="{num(data.prev.id)} · {data.prev.title}"
					><svg viewBox="0 0 16 16" aria-hidden="true"><path d="M10 3 5 8l5 5" /></svg>Prev</a
				>
			{:else}
				<span class="btn btn--sm off" aria-disabled="true"
					><svg viewBox="0 0 16 16" aria-hidden="true"><path d="M10 3 5 8l5 5" /></svg>Prev</span
				>
			{/if}
			{#if data.next}
				<a class="btn btn--sm" href={problemHref(data.next.slug)} title="{num(data.next.id)} · {data.next.title}"
					>Next<svg viewBox="0 0 16 16" aria-hidden="true"><path d="m6 3 5 5-5 5" /></svg></a
				>
			{:else}
				<span class="btn btn--sm off" aria-disabled="true"
					>Next<svg viewBox="0 0 16 16" aria-hidden="true"><path d="m6 3 5 5-5 5" /></svg></span
				>
			{/if}
		</nav>
	</div>

	<div
		class="panes"
		class:focus
		bind:clientWidth={panesW}
		style:--left="{leftFrac * 100}%"
		style:grid-template-columns={focus
			? '1fr'
			: panesW
				? `${leftPx}px ${BAR}px minmax(0, 1fr)`
				: undefined}
	>
		{#if !focus}
			<section class="left" id="pane-left" aria-label="Problem" in:fade={{ duration: ms(160) }}>
				<div class="tabs" role="tablist" aria-label="Problem details" tabindex="-1" onkeydown={tabKey}>
					{#each TABS as t (t.id)}
						<button
							type="button"
							role="tab"
							id="tab-{t.id}"
							aria-selected={tab === t.id}
							aria-controls="panel-{t.id}"
							tabindex={tab === t.id ? 0 : -1}
							class:on={tab === t.id}
							onclick={() => selectTab(t.id)}>{t.label}</button
						>
					{/each}
				</div>

				<div class="body" bind:this={leftBody}>
					{#if tab === 'description'}
						<div role="tabpanel" id="panel-description" aria-labelledby="tab-description" class="panel">
							<div class="tags">
								{#each m.categories as c (c)}
									<a class="tag" href={listHref(`cat=${c}`)}>{catLabel.get(c) ?? c}</a>
								{/each}
								<a class="tag tag--domain" href={listHref(`domain=${m.domain}`)}
									>{domainLabel.get(m.domain) ?? m.domain}</a
								>
							</div>

							<!-- Compiled at build time from the repo's own markdown. -->
							<div class="prose">{@html p.statementHtml}</div>

							<ul class="rules" aria-label="How this problem is graded">
								<li>
									<b>Row order</b>
									{m.ordered ? 'must match: the statement asks for an ORDER BY' : "doesn't matter"}
								</li>
								<li>
									<b>Column names</b>
									{m.compareColumnNames ? 'must match' : "don't matter; column order does"}
								</li>
								<li><b>Tests</b> 1 sample + {hidden} hidden</li>
							</ul>

							<h2>Tables</h2>
							<div class="schemas">
								{#each p.tables as t (t.name)}
									<SchemaCard table={t} />
								{/each}
							</div>

							<h2>Example input</h2>
							{#each p.sampleTables as t (t.name)}
								<h3><code>{t.name}</code></h3>
								<ResultTable
									data={t.data}
									maxHeight="300px"
									types={tableTypes.get(t.name)}
									label="Example input: {t.name}"
								/>
							{/each}

							<h2>Expected output</h2>
							<ResultTable data={sample.expected} maxHeight="300px" label="Expected output for the example" />
							<p class="checks">{sample.checks}</p>

							<p class="added">Added {m.added}</p>
						</div>
					{:else}
						<div role="tabpanel" id="panel-tables" aria-labelledby="tab-tables" class="panel">
							<p class="lead">
								Every table with the example's rows. Hidden tests use the same tables with different
								data.
							</p>
							{#each p.sampleTables as t (t.name)}
								{@const info = p.tables.find((x) => x.name === t.name)}
								<div class="tbl">
									{#if info}<SchemaCard table={info} rows={sampleRows.get(t.name)} />{/if}
									<ResultTable data={t.data} types={tableTypes.get(t.name)} label="Rows of {t.name}" />
								</div>
							{/each}
							<details class="ddl">
								<summary>CREATE TABLE statements</summary>
								<pre><code>{p.schemaSql}</code></pre>
							</details>
						</div>
					{/if}
				</div>
			</section>

			<Splitter
				axis="x"
				value={leftPx}
				min={MIN_LEFT}
				max={leftMax}
				onresize={resizeLeft}
				onreset={() => resizeLeft(DEFAULT_LEFT * panesW)}
				label="Resize problem and editor panes"
				controls="pane-left"
			/>
		{/if}

		<section
			class="right"
			aria-label="Editor and results"
			bind:clientHeight={rightH}
			style:grid-template-rows={rightH ? `${editorPx}px ${BAR}px minmax(0, 1fr)` : undefined}
		>
			<div class="editor" id="pane-editor">
				<div class="toolbar">
					<EngineChip status={engine.status} version={engine.version} source={engine.bootSource} />
					<div class="tools">
						<div class="font" role="group" aria-label="Editor font size">
							<button
								type="button"
								class="icon"
								title="Smaller text"
								disabled={fontSize <= EDITOR_FONT.min}
								onclick={() => resizeFont(-1)}
								><span class="visually-hidden">Smaller text</span><span aria-hidden="true" class="a a--sm"
									>A</span
								></button
							>
							<span class="size" aria-live="polite">{fontSize}px</span>
							<button
								type="button"
								class="icon"
								title="Larger text"
								disabled={fontSize >= EDITOR_FONT.max}
								onclick={() => resizeFont(1)}
								><span class="visually-hidden">Larger text</span><span aria-hidden="true" class="a">A</span
								></button
							>
						</div>
						<button
							type="button"
							class="btn btn--sm reset"
							class:confirm={confirmReset}
							title="Replace your query with the starter code"
							onclick={reset}>{confirmReset ? 'Click again to reset' : 'Reset'}</button
						>
					</div>
					<button
						type="button"
						class="icon"
						aria-pressed={focus}
						title={focus ? 'Show the problem' : 'Focus mode: hide the problem'}
						onclick={toggleFocus}
					>
						<span class="visually-hidden">Focus mode</span>
						{#if focus}
							<svg viewBox="0 0 16 16" aria-hidden="true"
								><path d="M6 2v4H2M10 2v4h4M6 14v-4H2M10 14v-4h4" /></svg
							>
						{:else}
							<svg viewBox="0 0 16 16" aria-hidden="true"
								><path d="M2 6V2h4M14 6V2h-4M2 10v4h4M14 10v4h-4" /></svg
							>
						{/if}
					</button>
				</div>
				{#key m.slug}
					<SqlEditor
						bind:this={editor}
						doc={openingDoc}
						tables={p.tables}
						{fontSize}
						onchange={onEdit}
						onrun={run}
						onsubmit={submit}
					/>
				{/key}
			</div>

			<Splitter
				axis="y"
				value={editorPx}
				min={MIN_EDITOR}
				max={editorMax}
				onresize={resizeEditor}
				onreset={() => resizeEditor(DEFAULT_EDITOR * rightH)}
				label="Resize editor and results"
				controls="pane-editor"
			/>

			<div class="results">
				<div class="toolbar">
					<div class="rtabs" role="tablist" aria-label="Results" tabindex="-1" onkeydown={resultsKey}>
						{#each [{ id: 'output', label: 'Output' }, { id: 'tests', label: 'Test results' }] as const as t (t.id)}
							<button
								type="button"
								role="tab"
								id="rtab-{t.id}"
								class="rtab"
								class:on={resultsTab === t.id}
								aria-selected={resultsTab === t.id}
								aria-controls="rpanel-{t.id}"
								tabindex={resultsTab === t.id ? 0 : -1}
								onclick={() => selectResults(t.id)}>{t.label}</button
							>
						{/each}
					</div>
				</div>
				{#if resultsTab === 'output'}
					<div
						class="out"
						id="rpanel-output"
						role="tabpanel"
						aria-labelledby="rtab-output"
						aria-live="polite"
						aria-busy={running}
					>
						{#if outcome || (running && waiting)}
							<RunOutput {outcome} {match} waiting={running ? waiting : null} />
						{:else}
							<p class="empty">
								Run your query to see its output here. Run uses the example's data; Submit checks
								every hidden test too.
							</p>
						{/if}
					</div>
				{:else}
					<div
						class="out"
						id="rpanel-tests"
						role="tabpanel"
						aria-labelledby="rtab-tests"
						aria-live="polite"
						aria-busy={submitting}
					>
						{#if testStates.length}
							<div class="tests" data-submission={submissions}>
								<TestStrip states={testStates} />
								{#if submitting && waiting}
									<p class="empty">{waiting}</p>
								{:else if verdict}
									<Verdict
										{verdict}
										tests={p.tests}
										{inputs}
										{tableTypes}
										nextHref={data.next ? problemHref(data.next.slug) : null}
										listHref={`${resolve('/problems')}/`}
									/>
								{/if}
							</div>
						{:else}
							<p class="empty">
								Submit to check your query against every test: the example and {hidden} hidden ones.
							</p>
						{/if}
					</div>
				{/if}
				<div class="actions">
					<span class="kbd-hint"
						><kbd>{runKeys}</kbd> run on the example · <kbd>{submitKeys}</kbd> submit</span
					>
					<button
						type="button"
						class="btn btn--sm run"
						class:busy={running}
						aria-keyshortcuts={mac ? 'Meta+Enter' : 'Control+Enter'}
						aria-disabled={busy}
						onclick={run}
					>
						{#if running}<span class="spin" aria-hidden="true"></span>{/if}
						Run
					</button>
					<button
						type="button"
						class="btn btn--sm btn--primary submit"
						class:busy={submitting}
						aria-keyshortcuts={mac ? 'Meta+Shift+Enter' : 'Control+Shift+Enter'}
						aria-disabled={busy}
						onclick={submit}
					>
						{#if submitting}<span class="spin" aria-hidden="true"></span>{/if}
						Submit
					</button>
				</div>
			</div>
		</section>
	</div>
</div>

<style>
	/* Desktop only: below 1024 px or on touch-only devices, the notice replaces the workspace. */
	.narrow {
		display: none;
	}
	@media (max-width: 1023.98px), (hover: none) and (pointer: coarse) {
		.narrow {
			display: block;
		}
		.ws {
			display: none !important;
		}
	}

	.ws {
		display: flex;
		flex-direction: column;
		/* Fills <main>, which the layout sizes to the window below the header. */
		height: 100%;
	}

	/* ---- Problem bar ---- */
	.bar {
		display: flex;
		align-items: center;
		gap: 14px;
		height: 50px;
		padding: 0 16px 0 12px;
		border-top: 1px solid var(--border-soft);
		border-bottom: 1px solid var(--border);
		background: var(--surface);
		flex: none;
	}
	.back {
		display: inline-flex;
		align-items: center;
		gap: 4px;
		padding: 4px 8px;
		border-radius: var(--radius-sm);
		color: var(--text-muted);
		font-size: 0.86rem;
		font-weight: 500;
	}
	.back:hover {
		background: var(--bg-alt);
	}
	svg {
		width: 14px;
		height: 14px;
		fill: none;
		stroke: currentColor;
		stroke-width: 1.7;
		stroke-linecap: round;
		stroke-linejoin: round;
		flex: none;
	}
	h1 {
		display: flex;
		align-items: baseline;
		gap: 10px;
		min-width: 0;
		font-size: 1.02rem;
		letter-spacing: -0.01em;
	}
	.num {
		font-family: var(--font-mono);
		font-size: 0.8rem;
		font-weight: 500;
		color: var(--text-muted);
	}
	.title {
		overflow: hidden;
		white-space: nowrap;
		text-overflow: ellipsis;
	}
	.bar .pill {
		text-transform: capitalize;
		flex: none;
	}
	.status {
		flex: none;
		font-size: 0.8rem;
		font-weight: 600;
		white-space: nowrap;
	}
	.status--solved {
		color: var(--pass);
	}
	.status--attempted {
		color: var(--warn);
	}
	.pn {
		display: flex;
		gap: 6px;
		margin-left: auto;
		flex: none;
	}
	:global(.btn.btn--sm) {
		height: 32px;
		padding: 0 12px;
		gap: 6px;
		font-size: 0.84rem;
	}
	.off {
		opacity: 0.45;
		pointer-events: none;
	}

	/* ---- Panes ---- */
	.panes {
		flex: 1;
		min-height: 0;
		display: grid;
		/* Before the width is measured (first paint), CSS does the clamping. */
		grid-template-columns: clamp(320px, var(--left), calc(100% - 428px)) 8px minmax(0, 1fr);
		background: var(--bg);
	}
	.panes.focus {
		grid-template-columns: 1fr;
	}
	.left,
	.right {
		min-width: 0;
		min-height: 0;
	}
	.left {
		display: flex;
		flex-direction: column;
		background: var(--surface);
	}
	.tabs {
		display: flex;
		gap: 2px;
		height: 42px;
		padding: 0 10px;
		border-bottom: 1px solid var(--border);
		flex: none;
	}
	.tabs button {
		position: relative;
		padding: 0 12px;
		border: 0;
		background: none;
		color: var(--text-muted);
		font-size: 0.86rem;
		font-weight: 500;
		cursor: pointer;
	}
	.tabs button:hover {
		color: var(--text);
	}
	.tabs button.on {
		color: var(--text);
	}
	.tabs button::after {
		content: '';
		position: absolute;
		left: 10px;
		right: 10px;
		bottom: -1px;
		height: 2px;
		border-radius: 2px;
		background: var(--accent);
		transform: scaleX(0);
		transition: transform 0.2s var(--ease);
	}
	.tabs button.on::after {
		transform: scaleX(1);
	}
	.tabs button:focus-visible {
		outline-offset: -4px;
	}
	.body {
		flex: 1;
		min-height: 0;
		overflow-y: auto;
		overscroll-behavior: contain;
	}
	.panel {
		padding: 20px 24px 40px;
	}
	.tags {
		display: flex;
		flex-wrap: wrap;
		gap: 6px;
		margin-bottom: 18px;
	}
	.tag {
		padding: 2px 10px;
		border: 1px solid var(--border);
		border-radius: 999px;
		color: var(--text-muted);
		font-size: 0.76rem;
	}
	.tag:hover {
		border-color: var(--accent);
		color: var(--accent);
	}
	.tag--domain {
		border-style: dashed;
	}
	.rules {
		display: grid;
		gap: 4px;
		margin-top: 20px;
		padding: 12px 14px;
		border-radius: var(--radius-sm);
		background: var(--bg-alt);
		list-style: none;
		font-size: 0.84rem;
		color: var(--text-muted);
	}
	.rules b {
		display: inline-block;
		min-width: 112px;
		color: var(--text);
		font-weight: 500;
	}
	.panel h2 {
		margin: 28px 0 10px;
		font-family: var(--font-mono);
		font-size: 0.74rem;
		font-weight: 500;
		letter-spacing: 0.08em;
		text-transform: uppercase;
		color: var(--accent);
	}
	.panel h3 {
		margin: 14px 0 6px;
		font-size: 0.86rem;
		font-weight: 500;
	}
	.schemas {
		display: grid;
		gap: 10px;
	}
	.checks {
		margin-top: 8px;
		font-size: 0.82rem;
		color: var(--text-muted);
	}
	.added {
		margin-top: 28px;
		font-family: var(--font-mono);
		font-size: 0.72rem;
		color: var(--text-faint);
	}
	.lead {
		margin-bottom: 16px;
		font-size: 0.88rem;
		color: var(--text-muted);
	}
	.tbl {
		display: grid;
		gap: 8px;
		margin-bottom: 26px;
	}
	.ddl summary {
		cursor: pointer;
		font-size: 0.86rem;
		font-weight: 500;
		color: var(--accent);
	}
	.ddl pre {
		margin-top: 10px;
		padding: 12px 14px;
		border: 1px solid var(--border-soft);
		border-radius: var(--radius-sm);
		background: var(--code-bg);
		font-size: 0.8rem;
		line-height: 1.6;
		overflow-x: auto;
	}

	/* ---- Right pane ---- */
	.right {
		display: grid;
		/* minmax(0, …): wide results scroll inside their pane instead of widening it. */
		grid-template-columns: minmax(0, 1fr);
		grid-template-rows: 56% 8px minmax(0, 1fr);
	}
	.editor,
	.results {
		display: flex;
		flex-direction: column;
		min-height: 0;
		background: var(--surface);
	}
	.toolbar {
		display: flex;
		align-items: center;
		gap: 10px;
		height: 42px;
		padding: 0 10px 0 16px;
		border-bottom: 1px solid var(--border);
		flex: none;
	}
	.tools {
		display: flex;
		align-items: center;
		gap: 8px;
		margin-left: auto;
	}
	.font {
		display: flex;
		align-items: center;
	}
	.font .icon {
		margin-left: 0;
	}
	.icon:disabled {
		opacity: 0.4;
		cursor: default;
	}
	.a {
		font-family: var(--font-display);
		font-size: 0.95rem;
		font-weight: 600;
		line-height: 1;
	}
	.a--sm {
		font-size: 0.72rem;
	}
	.size {
		min-width: 34px;
		text-align: center;
		font-family: var(--font-mono);
		font-size: 0.7rem;
		color: var(--text-faint);
	}
	.reset.confirm {
		border-color: var(--fail);
		color: var(--fail);
	}
	.icon {
		display: grid;
		place-items: center;
		width: 30px;
		height: 30px;
		border: 1px solid transparent;
		border-radius: var(--radius-sm);
		background: none;
		color: var(--text-muted);
		cursor: pointer;
	}
	.icon:hover,
	.icon[aria-pressed='true'] {
		border-color: var(--border);
		color: var(--accent);
	}
	.rtabs {
		display: flex;
		gap: 14px;
		height: 100%;
	}
	.rtab {
		position: relative;
		padding: 0 4px;
		height: 100%;
		display: grid;
		place-items: center;
		border: 0;
		background: none;
		font-size: 0.86rem;
		font-weight: 500;
		color: var(--text-faint);
		cursor: pointer;
	}
	.rtab:hover {
		color: var(--text);
	}
	.rtab:focus-visible {
		outline-offset: -4px;
	}
	.tests {
		display: grid;
		grid-template-columns: minmax(0, 1fr);
		gap: 14px;
	}
	.rtab.on {
		color: var(--text);
	}
	.rtab.on::after {
		content: '';
		position: absolute;
		left: 0;
		right: 0;
		bottom: -1px;
		height: 2px;
		background: var(--accent);
	}
	.out {
		flex: 1;
		min-height: 0;
		overflow: auto;
		padding: 16px;
	}
	.empty {
		color: var(--text-faint);
		font-size: 0.88rem;
	}
	.actions {
		display: flex;
		align-items: center;
		justify-content: flex-end;
		gap: 8px;
		height: 52px;
		padding: 0 12px;
		border-top: 1px solid var(--border);
		flex: none;
	}
	.kbd-hint {
		margin-right: auto;
		font-size: 0.78rem;
		color: var(--text-faint);
	}
	kbd {
		padding: 1px 6px;
		border: 1px solid var(--border);
		border-bottom-width: 2px;
		border-radius: 4px;
		background: var(--surface-2);
		font-family: var(--font-mono);
		font-size: 0.72rem;
		color: var(--text-muted);
	}
	.run,
	.submit {
		min-width: 76px;
	}
	.run.busy,
	.submit.busy {
		cursor: progress;
	}
	.spin {
		width: 12px;
		height: 12px;
		border: 2px solid currentColor;
		border-right-color: transparent;
		border-radius: 50%;
		animation: spin 0.7s linear infinite;
	}
	@keyframes spin {
		to {
			transform: rotate(360deg);
		}
	}
	@media (prefers-reduced-motion: reduce) {
		.spin {
			animation-duration: 2s;
		}
	}
	.actions .btn:disabled {
		opacity: 0.5;
		cursor: not-allowed;
	}
</style>
