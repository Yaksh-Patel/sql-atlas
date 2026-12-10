<script lang="ts">
	// The result of a Submit: Accepted with a small celebration, or the first failing test with
	// what it checks, the reason, your output beside the expected output (differences marked),
	// and that test's input tables. Not a live region: the workspace announces one short line
	// ([data-announce]) instead of reading the tables out.
	import type { SampleTable, CompiledTest } from '#lib/problems/types.js';
	import { reasonHint, seconds, type SubmitVerdict } from '#lib/verdict.js';
	import type { ErrorHelp as Help } from '#lib/errors/explain.js';
	import ErrorHelp from './ErrorHelp.svelte';
	import ResultTable from './ResultTable.svelte';
	import SideBySide from './SideBySide.svelte';

	let {
		verdict,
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
		verdict: SubmitVerdict;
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

	const fmtMs = (ms: number) => (ms < 10 ? ms.toFixed(1) : Math.round(ms).toLocaleString('en'));
	const failed = $derived('test' in verdict ? tests[verdict.test] : null);
	const hint = $derived(verdict.kind === 'wrong' ? reasonHint(verdict.failure.reason) : null);

	// Confetti: fixed angles and distances so the burst looks the same every time.
	const BITS = Array.from({ length: 14 }, (_, i) => ({
		a: (360 / 14) * i + (i % 2 ? 9 : -9),
		d: 34 + ((i * 7) % 4) * 9,
		c: ['var(--pass)', 'var(--accent)', 'var(--accent-2)', 'var(--medium)'][i % 4]
	}));
</script>

{#snippet where()}
	{#if failed && 'test' in verdict}
		<p class="where">
			Test {verdict.test + 1} of {verdict.total}{verdict.test === 0 ? ' (the example)' : ''}
			· <span class="name">{failed.name}</span>
		</p>
		<p class="checks"><b>What it checks:</b> {failed.checks}</p>
		{#if (onruntest && verdict.test > 0) || oncopytest}
			{@const n = verdict.test}
			<div class="try" data-try>
				<div class="try-buttons">
					{#if onruntest && n > 0}
						<button type="button" class="btn btn--sm" data-run-test onclick={() => onruntest(n)}
							>Run on this test</button
						>
					{/if}
					{#if oncopytest}
						<button
							type="button"
							class="btn btn--sm"
							class:confirm={confirmCopy}
							data-copy-test
							onclick={() => copy(n)}
							>{confirmCopy ? 'Click again to replace your custom test' : 'Copy to custom test'}</button
						>
					{/if}
				</div>
				<span>
					{#if n > 0 && onruntest}
						<b>Run on this test</b> to change your query and see what moves.
					{:else}
						Run already uses the example.
					{/if}
					{#if oncopytest}
						<b>Copy to custom test</b> to change its rows too.
					{/if}
				</span>
			</div>
		{/if}
	{/if}
{/snippet}

{#snippet inputTables()}
	{#if failed && 'test' in verdict}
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

<div class="verdict" data-verdict={verdict.kind}>
	{#if verdict.kind === 'accepted'}
		<div class="accepted">
			<div class="badge" aria-hidden="true">
				{#each BITS as b, i (i)}
					<span class="bit" style:--a="{b.a}deg" style:--d="{b.d}px" style:background={b.c}></span>
				{/each}
				<svg viewBox="0 0 48 48"
					><circle cx="24" cy="24" r="21" /><path d="m14.5 24.5 6.5 6.5 13-14" /></svg
				>
			</div>
			<div>
				<h3>Accepted</h3>
				<p class="sub">
					All {verdict.total} tests passed · {fmtMs(verdict.ms)} ms in total
				</p>
				<div class="next">
					{#if nextHref}
						<a class="btn btn--sm btn--primary" href={nextHref}>{nextLabel}</a>
					{/if}
					<a class="btn btn--sm" href={listHref}>All problems</a>
				</div>
			</div>
		</div>
	{:else if verdict.kind === 'wrong'}
		<div class="head head--fail">
			<h3><span aria-hidden="true">✗</span> Wrong answer</h3>
			{@render where()}
		</div>
		<p class="reason" data-reason={verdict.failure.reason.kind}>{verdict.failure.message}</p>
		{#if hint}<p class="hint">{hint}</p>{/if}

		<SideBySide
			user={verdict.result}
			expected={tests[verdict.test].expected}
			failure={verdict.failure}
			test={verdict.test + 1}
		/>
		{@render inputTables()}
	{:else if verdict.kind === 'error'}
		<div class="head head--fail">
			<h3><span aria-hidden="true">✗</span> Error</h3>
			{@render where()}
		</div>
		<div class="box box--fail">
			{#if verdict.line !== null}<p class="pos">Line {verdict.line}, column {verdict.column}</p>{/if}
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
		<div class="head head--warn">
			<h3><span aria-hidden="true">✓</span> Correct, but too slow</h3>
			<p class="where">
				Your output is right on all {verdict.total} tests, but the limit is {verdict.limit} s per
				test, and this doesn't count as solved.
			</p>
		</div>
		<ul class="slow" data-slow>
			{#each verdict.slow as t (t.test)}
				<li>
					Test {t.test + 1}{t.test === 0 ? ' (the example)' : ''} ·
					<span class="name">{tests[t.test].name}</span> took <b>{seconds(t.ms)} s</b>
				</li>
			{/each}
		</ul>
		<p class="hint">
			The usual cause is work that grows with the square of the rows: a subquery that runs again
			for every row, or a table joined to itself to compare every pair. Look for a way to read
			each table once, such as a window function, or a <code>GROUP BY</code> before the join.
		</p>
	{:else if verdict.kind === 'timeout'}
		<div class="head head--warn">
			<h3>Time limit exceeded</h3>
			{@render where()}
		</div>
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
		<div class="head head--fail">
			<h3>PostgreSQL couldn't run your query</h3>
		</div>
		<p>{verdict.message} Submit again to retry, or reload the page.</p>
	{:else}
		<div class="box box--warn">
			<p class="pos">{verdict.message}</p>
		</div>
	{/if}
</div>

<style>
	.verdict {
		display: grid;
		grid-template-columns: minmax(0, 1fr);
		gap: 12px;
		container-type: inline-size;
	}
	h3 {
		font-size: 1.05rem;
		letter-spacing: -0.01em;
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

	/* ---- Accepted ---- */
	.accepted {
		display: flex;
		align-items: center;
		gap: 20px;
		padding: 18px 20px;
		border-radius: var(--radius);
		background: var(--pass-soft);
	}
	.accepted h3 {
		font-size: 1.3rem;
		color: var(--pass);
	}
	.sub {
		margin-top: 2px;
		font-size: 0.86rem;
		color: var(--text-muted);
	}
	.next {
		display: flex;
		gap: 8px;
		margin-top: 12px;
	}
	.badge {
		position: relative;
		width: 56px;
		height: 56px;
		flex: none;
	}
	.badge svg {
		position: relative;
		width: 100%;
		height: 100%;
		fill: none;
		stroke: var(--pass);
		stroke-width: 3;
		stroke-linecap: round;
		stroke-linejoin: round;
	}
	.badge circle {
		stroke-dasharray: 132;
		animation: draw 0.5s var(--ease) both;
	}
	.badge path {
		stroke-dasharray: 34;
		animation: draw 0.35s 0.35s var(--ease) both;
	}
	@keyframes draw {
		from {
			stroke-dashoffset: var(--len, 132);
		}
		to {
			stroke-dashoffset: 0;
		}
	}
	.badge path {
		--len: 34;
	}
	.bit {
		position: absolute;
		left: 50%;
		top: 50%;
		width: 6px;
		height: 6px;
		margin: -3px;
		border-radius: 2px;
		opacity: 0;
		animation: burst 0.75s 0.3s var(--ease) both;
	}
	@keyframes burst {
		0% {
			opacity: 1;
			transform: rotate(var(--a)) translateY(0) scale(1);
		}
		100% {
			opacity: 0;
			transform: rotate(var(--a)) translateY(calc(-1 * var(--d))) scale(0.6);
		}
	}
	@media (prefers-reduced-motion: reduce) {
		.badge circle,
		.badge path {
			animation: none;
		}
		.bit {
			display: none;
		}
	}

	/* ---- Failures ---- */
	.head {
		display: grid;
		gap: 4px;
	}
	.head--fail h3 {
		color: var(--fail);
	}
	.head--warn h3 {
		color: var(--warn);
	}
	.where {
		font-size: 0.86rem;
		color: var(--text-muted);
	}
	.name {
		color: var(--text);
		font-weight: 500;
	}
	.checks {
		font-size: 0.86rem;
		color: var(--text-muted);
	}
	.checks b {
		color: var(--text);
		font-weight: 500;
	}
	.try {
		display: flex;
		flex-wrap: wrap;
		align-items: center;
		gap: 6px 10px;
		margin-top: 4px;
		font-size: 0.82rem;
		color: var(--text-muted);
	}
	.try-buttons {
		display: flex;
		flex-wrap: wrap;
		gap: 8px;
	}
	.try b {
		font-weight: 600;
		color: var(--text);
	}
	.try .confirm {
		border-color: var(--fail);
		color: var(--fail);
	}
	.reason {
		padding: 8px 12px;
		border-radius: var(--radius-sm);
		background: var(--fail-soft);
		color: var(--fail);
		font-size: 0.86rem;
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
	}
	.box--fail .pos {
		color: var(--fail);
	}
	.box--warn .pos {
		color: var(--warn);
	}
	.msg {
		margin: 0;
		font-family: var(--font-mono);
		font-size: 0.8rem;
		white-space: pre-wrap;
	}
</style>
