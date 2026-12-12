<script lang="ts">
	// A Submit, from its first test to its verdict (chunk 21c). One header row holds the title
	// and the test strip (right-aligned); the strip stays in place from "Running test 3 of 7…"
	// to the verdict. A failure keeps its header compact (title; test and reason on one line;
	// what the test checks and two small actions) so the diff starts right below it. Accepted is
	// a moment of its own: a ring that draws in, a springing title, the pills flipping green and
	// the counts ticking up (the page adds confetti on a first solve). Not a live region: the
	// workspace announces one short line ([data-announce]) instead of reading the tables out.
	import type { Snippet } from 'svelte';
	import type { SampleTable, CompiledTest } from '#lib/problems/types.js';
	import { formatMs, reasonHint, seconds, type SubmitVerdict, type TestState } from '#lib/verdict.js';
	import type { ErrorHelp as Help } from '#lib/errors/explain.js';
	import { countUp } from '#lib/countup.js';
	import ErrorHelp from './ErrorHelp.svelte';
	import ResultTable from './ResultTable.svelte';
	import SideBySide from './SideBySide.svelte';
	import TestStrip from './TestStrip.svelte';

	let {
		verdict,
		states,
		pending,
		tests,
		inputs,
		tableTypes,
		nextHref,
		nextLabel = 'Next problem →',
		listHref,
		onruntest,
		oncopytest,
		customExists = false,
		help = null
	}: {
		/** null while the tests run. */
		verdict: SubmitVerdict | null;
		/** Each test's state, for the strip. */
		states: TestState[];
		/** Shown under the header while the tests run (waiting for the engine, a slow re-run). */
		pending?: Snippet;
		tests: CompiledTest[];
		/** The failing test's tables; null while they load. */
		inputs: SampleTable[] | null;
		tableTypes: Map<string, string[]>;
		/** The next problem, if there is one. */
		nextHref: string | null;
		/** Text of the next-problem button (a study plan says "Next in plan →"). */
		nextLabel?: string;
		listHref: string;
		/** Points Run at a test's data (shown for a failure past the example). */
		onruntest?: (test: number) => void;
		/** Copies a test's rows into the custom test (any failing test, the example too). */
		oncopytest?: (test: number) => void;
		/** A custom test exists, so copying replaces it (two clicks). */
		customExists?: boolean;
		/** For an `error` verdict: what it means and what to try (chunk 12h). */
		help?: Help | null;
	} = $props();

	let confirmCopy = $state(false);
	let copyTimer: ReturnType<typeof setTimeout> | undefined;
	function copy(test: number) {
		if (customExists && !confirmCopy) {
			confirmCopy = true;
			clearTimeout(copyTimer);
			copyTimer = setTimeout(() => (confirmCopy = false), 4000);
			return;
		}
		clearTimeout(copyTimer);
		confirmCopy = false;
		oncopytest?.(test);
	}

	const failed = $derived(verdict && 'test' in verdict ? tests[verdict.test] : null);
	const hint = $derived(verdict?.kind === 'wrong' ? reasonHint(verdict.failure.reason) : null);
	/** The test running now (1-based), or 0 before the first starts. */
	const runningAt = $derived(states.findIndex((s) => s === 'running' || s === 'checking') + 1);

	const TITLE: Record<Exclude<SubmitVerdict['kind'], 'accepted'>, { text: string; tone: string; mark?: string }> = {
		wrong: { text: 'Wrong answer', tone: 'fail', mark: '✗' },
		error: { text: 'Error', tone: 'fail', mark: '✗' },
		slow: { text: 'Correct, but too slow', tone: 'warn', mark: '✓' },
		timeout: { text: 'Time limit exceeded', tone: 'warn' },
		engine: { text: "PostgreSQL couldn't run your query", tone: 'fail' },
		invalid: { text: 'Nothing to submit', tone: 'warn' }
	};

	// "What it checks" is clamped to one line; a "more" button shows the rest when it's cut.
	let checksOpen = $state(false);
	let checksCut = $state(false);
	function clamp(node: HTMLElement) {
		const measure = () => (checksCut = checksOpen || node.scrollHeight > node.clientHeight + 1);
		const ro = new ResizeObserver(measure);
		ro.observe(node);
		measure();
		return { destroy: () => ro.disconnect() };
	}
	// A new failure starts clamped.
	$effect(() => {
		void verdict;
		checksOpen = false;
	});

	const tests1 = (n: number) => (v: number, done: boolean) => (done ? String(n) : String(Math.round(v)));
	const msCount = (v: number, done: boolean) => (done || v >= 10 ? formatMs(v) : v.toFixed(1));
</script>

{#snippet failureHead(test: number, total: number, reason: Snippet | null)}
	<p class="where">
		<span>Test {test + 1} of {total}{test === 0 ? ' (the example)' : ''} · <span class="name">{failed?.name}</span></span
		>{#if reason}<span class="sep" aria-hidden="true">·</span>{@render reason()}{/if}
	</p>
	<div class="row3">
		<div class="checks-wrap">
			<p class="checks" class:open={checksOpen} use:clamp>
				<b>What it checks:</b>
				{failed?.checks}
			</p>
			{#if checksCut}
				<button type="button" class="more" aria-expanded={checksOpen} onclick={() => (checksOpen = !checksOpen)}
					>{checksOpen ? 'less' : 'more'}</button
				>
			{/if}
		</div>
		{#if (onruntest && test > 0) || oncopytest}
			<!-- The help sentence is each button's tooltip, and stays in the page for screen readers. -->
			<div class="try" data-try>
				{#if onruntest && test > 0}
					<button
						type="button"
						class="btn btn--sm btn--ghost"
						data-run-test
						title="Point Run at this test's data, to change your query and see what moves"
						onclick={() => onruntest(test)}>Run on this test</button
					>
				{/if}
				{#if oncopytest}
					<button
						type="button"
						class="btn btn--sm btn--ghost"
						class:confirm={confirmCopy}
						data-copy-test
						title={confirmCopy
							? 'This replaces the custom test you have'
							: "Copy this test's rows into the custom test, to change them too"}
						onclick={() => copy(test)}
						>{confirmCopy ? 'Click again to replace your custom test' : 'Copy to custom test'}</button
					>
				{/if}
				<span class="visually-hidden">
					{#if test > 0 && onruntest}
						Run on this test to change your query and see what moves.
					{:else}
						Run already uses the example.
					{/if}
					{#if oncopytest}
						Copy to custom test to change its rows too.
					{/if}
				</span>
			</div>
		{/if}
	</div>
{/snippet}

{#snippet inputTables()}
	{#if failed && verdict && 'test' in verdict}
		<details class="inputs" open>
			<summary>Input for test {verdict.test + 1}</summary>
			{#if inputs}
				{#each inputs as t (t.name)}
					<h4><code>{t.name}</code></h4>
					<ResultTable
						data={t.data}
						maxHeight="260px"
						types={tableTypes.get(t.name)}
						label="Test {verdict.test + 1} input: {t.name}"
					/>
				{/each}
			{:else}
				<p class="muted">Loading the tables…</p>
			{/if}
		</details>
	{/if}
{/snippet}

<div class="verdict" data-verdict={verdict?.kind}>
	{#if verdict?.kind === 'accepted'}
		<div class="accepted">
			<div class="ring" data-accepted-ring aria-hidden="true">
				<span class="halo"></span>
				<svg viewBox="0 0 72 72"
					><circle class="track" cx="36" cy="36" r="32" /><circle class="arc" cx="36" cy="36" r="32" /><path
						d="m24 37 8.5 8.5L49 28"
					/></svg
				>
			</div>
			<div class="atext">
				<h3>Accepted</h3>
				<p class="sub">
					<span aria-hidden="true"
						><b use:countUp={{ to: verdict.total, format: tests1(verdict.total), delay: 60 }}>{verdict.total}</b>
						/ {verdict.total} tests passed ·
						<b use:countUp={{ to: verdict.ms, format: msCount, delay: 60 }}>{formatMs(verdict.ms)}</b> ms</span
					><span class="visually-hidden">All {verdict.total} tests passed · {formatMs(verdict.ms)} ms in total</span>
				</p>
				<div class="next">
					{#if nextHref}
						<a class="btn btn--sm btn--primary" href={nextHref}>{nextLabel}</a>
					{/if}
					<a class="btn btn--sm" href={listHref}>All problems</a>
				</div>
			</div>
			<div class="astrip"><TestStrip {states} celebrate /></div>
		</div>
	{:else}
		{@const t = verdict ? TITLE[verdict.kind] : null}
		<div class="head">
			<div class="row1">
				{#if t}
					<h3 class="title title--{t.tone}">
						{#if t.mark}<span aria-hidden="true">{t.mark}</span>{/if}
						{t.text}
					</h3>
				{:else}
					<p class="title title--running">
						{runningAt ? `Running test ${runningAt} of ${states.length}` : 'Starting'}<span class="dots"
							aria-hidden="true"
						></span>
					</p>
				{/if}
				<TestStrip {states} />
			</div>

			{#if verdict?.kind === 'wrong'}
				{@const v = verdict}
				{#snippet reason()}
					<span class="reason" data-reason={v.failure.reason.kind}>{v.failure.message}</span>
				{/snippet}
				{@render failureHead(v.test, v.total, reason)}
			{:else if verdict?.kind === 'error'}
				{@const v = verdict}
				{#snippet pos()}
					<span class="reason">{v.line !== null ? `Line ${v.line}, column ${v.column}` : 'PostgreSQL refused it'}</span>
				{/snippet}
				{@render failureHead(v.test, v.total, pos)}
			{:else if verdict?.kind === 'timeout'}
				{@render failureHead(verdict.test, verdict.total, null)}
			{:else if verdict?.kind === 'slow'}
				<p class="where">
					Your output is right on all {verdict.total} tests, but the limit is {verdict.limit} s per
					test, and this doesn't count as solved.
				</p>
			{/if}
		</div>

		{#if !verdict}
			{@render pending?.()}
		{:else if verdict.kind === 'wrong'}
			<SideBySide
				user={verdict.result}
				expected={tests[verdict.test].expected}
				failure={verdict.failure}
				test={verdict.test + 1}
			/>
			{#if hint}<p class="hint">{hint}</p>{/if}
			{@render inputTables()}
		{:else if verdict.kind === 'error'}
			<div class="box box--fail">
				<pre class="msg">{verdict.message}</pre>
				{#if help}<ErrorHelp {help} />{/if}
			</div>
			{#if verdict.test > 0}
				<p class="hint">
					Your query ran on the earlier tests, so this test's data triggers it. Look at its input
					below.
				</p>
			{/if}
			{@render inputTables()}
		{:else if verdict.kind === 'slow'}
			<ul class="slow" data-slow>
				{#each verdict.slow as s (s.test)}
					<li>
						Test {s.test + 1}{s.test === 0 ? ' (the example)' : ''} ·
						<span class="name">{tests[s.test].name}</span> took <b>{seconds(s.ms)} s</b>
					</li>
				{/each}
			</ul>
			<p class="hint">
				The usual cause is work that grows with the square of the rows: a subquery that runs again
				for every row, or a table joined to itself to compare every pair. Look for a way to read
				each table once, such as a window function, or a <code>GROUP BY</code> before the join.
			</p>
		{:else if verdict.kind === 'timeout'}
			<p class="hint" data-timeout-note>
				The query ran past {verdict.seconds} s on this test, so PostgreSQL was restarted.
				{#if verdict.longer}
					It was then run again with up to {verdict.longer} s, to see whether it was right but slow,
					and still hadn't finished.
				{:else if verdict.stopped}
					You stopped the second run, which checks whether it is right but slow.
				{/if}
				The usual cause is a join without a matching condition, which pairs every row with every
				other row. Check your <code>ON</code> clauses.
			</p>
		{:else if verdict.kind === 'engine'}
			<p>{verdict.message} Submit again to retry, or reload the page.</p>
		{:else}
			<div class="box box--warn">
				<p class="pos">{verdict.message}</p>
			</div>
		{/if}
	{/if}
</div>

<style>
	.verdict {
		display: grid;
		grid-template-columns: minmax(0, 1fr);
		gap: 10px;
		container-type: inline-size;
	}
	h4 {
		margin-bottom: 6px;
		font-family: var(--font-mono);
		font-size: 0.72rem;
		font-weight: 500;
		letter-spacing: 0.06em;
		text-transform: uppercase;
		color: var(--text-muted);
	}
	.muted {
		font-size: 0.82rem;
		color: var(--text-muted);
	}

	/* ---- The compact header (failures, and while the tests run) ---- */
	.head {
		display: grid;
		gap: 3px;
	}
	.row1 {
		display: flex;
		flex-wrap: wrap;
		align-items: center;
		justify-content: space-between;
		gap: 6px 16px;
		min-height: 28px;
	}
	.title {
		display: flex;
		align-items: baseline;
		gap: 8px;
		font-family: var(--font-display);
		font-size: 1.25rem;
		font-weight: 600;
		line-height: 1.2;
		letter-spacing: -0.015em;
	}
	.title--fail {
		color: var(--fail);
	}
	.title--warn {
		color: var(--warn);
	}
	.title--running {
		font-weight: 500;
		color: var(--text-muted);
	}
	/* Three dots that fill in turn while the tests run. */
	.dots::after {
		content: '…';
		display: inline-block;
		width: 1.1em;
		overflow: hidden;
		vertical-align: bottom;
		animation: dots 0.9s steps(4, end) infinite;
	}
	@keyframes dots {
		from {
			width: 0;
		}
	}
	.where {
		font-size: 0.86rem;
		color: var(--text-muted);
	}
	.name {
		color: var(--text);
		font-weight: 500;
	}
	.sep {
		margin: 0 0.45em;
	}
	.reason {
		color: var(--fail);
		font-weight: 500;
	}
	.row3 {
		display: flex;
		align-items: center;
		gap: 8px 16px;
		margin-top: 2px;
	}
	.checks-wrap {
		position: relative;
		flex: 1;
		min-width: 0;
	}
	.checks {
		display: -webkit-box;
		-webkit-box-orient: vertical;
		-webkit-line-clamp: 1;
		line-clamp: 1;
		overflow: hidden;
		font-size: 0.82rem;
		line-height: 1.45;
		color: var(--text-muted);
	}
	.checks.open {
		display: block;
	}
	.checks b {
		color: var(--text);
		font-weight: 500;
	}
	/* Sits over the end of the line, on a fade, while the text is cut. */
	.more {
		position: absolute;
		right: 0;
		bottom: 0;
		padding: 0 2px 0 28px;
		border: 0;
		background: linear-gradient(to right, transparent, var(--surface) 22px);
		color: var(--accent);
		font-size: 0.8rem;
		font-weight: 500;
		line-height: 1.45;
		text-decoration: underline;
		text-underline-offset: 2px;
		cursor: pointer;
	}
	.checks.open + .more {
		position: static;
		padding: 0;
		background: none;
	}
	.try {
		display: flex;
		flex: none;
		gap: 6px;
	}
	/* Small ghost buttons: no fill or border until hovered. */
	.try .btn--ghost {
		height: 26px;
		padding: 0 10px;
		border-color: var(--border);
		background: transparent;
		color: var(--text-muted);
		font-size: 0.8rem;
	}
	.try .btn--ghost:hover {
		border-color: var(--accent);
		background: var(--accent-soft);
		color: var(--accent);
	}
	.try .confirm,
	.try .confirm:hover {
		border-color: var(--fail);
		background: var(--fail-soft);
		color: var(--fail);
	}
	@container (max-width: 560px) {
		.row3 {
			flex-wrap: wrap;
		}
	}

	.hint {
		font-size: 0.84rem;
		color: var(--text-muted);
	}
	.inputs summary {
		cursor: pointer;
		font-size: 0.86rem;
		font-weight: 500;
		color: var(--accent);
	}
	.inputs h4 {
		margin-top: 12px;
		text-transform: none;
		letter-spacing: 0;
		font-size: 0.8rem;
	}
	.box {
		display: grid;
		gap: 6px;
		padding: 12px 14px;
		border: 1px solid;
		border-radius: var(--radius-sm);
		font-size: 0.86rem;
	}
	.box--fail {
		border-color: var(--fail);
		background: var(--fail-soft);
	}
	.slow {
		margin: 0;
		padding-left: 1.2em;
		font-size: 0.9rem;
	}
	.slow .name {
		color: var(--text-muted);
	}
	.box--warn {
		border-color: var(--warn);
		background: var(--warn-soft);
	}
	.pos {
		font-weight: 600;
		color: var(--warn);
	}
	.msg {
		margin: 0;
		font-family: var(--font-mono);
		font-size: 0.8rem;
		white-space: pre-wrap;
	}

	/* ---- Accepted (chunk 21c) ---- */
	.accepted {
		position: relative;
		display: grid;
		grid-template-columns: auto minmax(0, 1fr) auto;
		grid-template-areas:
			'ring title strip'
			'ring sub sub'
			'ring next next';
		align-items: center;
		gap: 0 22px;
		padding: 20px 22px;
		border: 1px solid color-mix(in srgb, var(--pass) 28%, transparent);
		border-radius: var(--radius);
		background:
			radial-gradient(circle at 58px 50%, var(--pass-glow), transparent 170px),
			var(--pass-soft);
		animation: card-in var(--dur-entry) var(--ease) both;
	}
	@keyframes card-in {
		from {
			opacity: 0;
			transform: translateY(6px);
		}
	}
	.astrip {
		grid-area: strip;
	}
	.ring {
		grid-area: ring;
		position: relative;
		width: 72px;
		height: 72px;
	}
	.ring svg {
		position: relative;
		width: 100%;
		height: 100%;
		overflow: visible;
		fill: none;
		stroke-linecap: round;
		stroke-linejoin: round;
	}
	.ring .track {
		stroke: color-mix(in srgb, var(--pass) 18%, transparent);
		stroke-width: 4;
	}
	/* The ring draws round from the top (500 ms), then the tick (300 ms). */
	.ring .arc {
		stroke: var(--pass);
		stroke-width: 4;
		stroke-dasharray: 202;
		transform: rotate(-90deg);
		transform-origin: 36px 36px;
		animation: draw 0.5s var(--ease) both;
	}
	.ring path {
		stroke: var(--pass);
		stroke-width: 5;
		stroke-dasharray: 40;
		--len: 40;
		animation: draw 0.3s 0.32s var(--ease-spring) both;
	}
	@keyframes draw {
		from {
			stroke-dashoffset: var(--len, 202);
		}
		to {
			stroke-dashoffset: 0;
		}
	}
	/* When the ring closes, one soft ripple goes out from it. */
	.halo {
		position: absolute;
		inset: 0;
		border-radius: 50%;
		background: var(--pass-glow);
		opacity: 0;
		animation: halo 0.7s 0.42s var(--ease) both;
	}
	@keyframes halo {
		from {
			opacity: 1;
			transform: scale(0.9);
		}
		to {
			opacity: 0;
			transform: scale(1.9);
		}
	}
	.accepted h3 {
		grid-area: title;
		font-size: 1.75rem;
		line-height: 1.1;
		letter-spacing: -0.02em;
		color: var(--pass);
		transform-origin: left center;
		animation: spring-in 0.32s 0.06s var(--ease-spring) both;
	}
	@keyframes spring-in {
		from {
			opacity: 0;
			transform: scale(0.9);
		}
	}
	.atext {
		display: contents;
	}
	.sub {
		grid-area: sub;
		margin-top: 4px;
		font-size: 0.9rem;
		color: var(--text-muted);
		animation: fade-up var(--dur-entry) 0.1s var(--ease) both;
	}
	.sub b {
		font-family: var(--font-mono);
		font-weight: 600;
		font-variant-numeric: tabular-nums;
		color: var(--text);
	}
	.next {
		grid-area: next;
		display: flex;
		gap: 8px;
		margin-top: 14px;
		white-space: nowrap;
		animation: fade-up var(--dur-entry) 0.16s var(--ease) both;
	}
	@keyframes fade-up {
		from {
			opacity: 0;
			transform: translateY(4px);
		}
	}
	/* Narrow: the strip goes under the title. */
	@container (max-width: 600px) {
		.accepted {
			grid-template-columns: auto minmax(0, 1fr);
			grid-template-areas:
				'ring title'
				'ring strip'
				'ring sub'
				'ring next';
		}
		.astrip {
			margin-top: 8px;
		}
	}
	@media (prefers-reduced-motion: reduce) {
		.ring .arc,
		.ring path,
		.accepted,
		.accepted h3,
		.sub,
		.next,
		.dots::after {
			animation: none;
		}
		.halo {
			display: none;
		}
	}
</style>
