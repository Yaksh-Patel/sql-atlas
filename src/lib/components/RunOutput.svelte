<script lang="ts">
	// What a Run produced: the user's output with a "matches the example" line (or, when Run was
	// pointed at a test from a failed Submit, that test's expected output beside it; or, on a
	// custom test, the reference solution's output beside it), or the error, timeout or engine
	// problem in plain words.
	import type { RunOutcome } from '#lib/engine/client.svelte.js';
	import { MAX_RESULT_ROWS, type ResultSet } from '#lib/engine/session.js';
	import type { CompareResult } from '#lib/grader/compare.js';
	import type { ErrorHelp as Help } from '#lib/errors/explain.js';
	import ErrorHelp from './ErrorHelp.svelte';
	import ResultTable from './ResultTable.svelte';
	import SideBySide from './SideBySide.svelte';

	let {
		outcome,
		match,
		selection = null,
		test = null,
		custom = null,
		waiting,
		help = null
	}: {
		outcome: RunOutcome | null;
		/** Comparison with the sample's expected output, for an `ok` outcome. */
		match: CompareResult | null;
		/** The editor lines that ran, when Run executed a selection (no example check then). */
		selection?: { from: number; to: number } | null;
		/** The test this Run used, when not the example: its 1-based number and expected output. */
		test?: { n: number; expected: ResultSet } | null;
		/** Set when this Run used the custom test: the reference solution's outcome on it. */
		custom?: { reference: RunOutcome | null } | null;
		/** Shown while a Run waits for the engine. */
		waiting?: string | null;
		/** What an `error` outcome means and what to try (chunk 12h), when the catalogue knows it. */
		help?: Help | null;
	} = $props();

	const fmtMs = (ms: number) => (ms < 10 ? ms.toFixed(1) : Math.round(ms).toLocaleString('en'));
	const where = $derived(custom ? 'the custom test' : test ? `test ${test.n}` : 'the example');
	const ref = $derived(custom?.reference ?? null);
	function meta(rows: number, ms: number): string {
		// The table's footer already counts the rows.
		const time = `Ran in ${fmtMs(ms)} ms on ${where}'s data`;
		return rows > MAX_RESULT_ROWS
			? `More than ${MAX_RESULT_ROWS.toLocaleString('en')} rows (answers never need that many) · ${time}`
			: time;
	}
</script>

{#if waiting}
	<p class="note" data-run="waiting">{waiting}</p>
{:else if !outcome}
	<!-- Nothing to show yet. Screen readers hear results from the workspace's one live line ([data-announce]), not from here. -->
{:else if outcome.kind === 'ok'}
	<div class="ok" data-run="ok">
		{#if selection}
			<p class="sel" data-ran-selection>
				Ran the selection ({selection.from === selection.to
					? `line ${selection.from}`
					: `lines ${selection.from}–${selection.to}`}). Run with nothing selected to check the whole
				query against {custom ? 'the reference solution on the custom test' : where}.
			</p>
		{/if}
		{#if match}
			<p class="verdict" class:pass={match.pass} class:fail={!match.pass} data-match={match.pass}>
				<span class="mark" aria-hidden="true">{match.pass ? '✓' : '✗'}</span>
				{#if match.pass}
					{custom ? 'Matches the reference solution on the custom test.' : `Matches the expected output for ${where}.`}
				{:else}
					{custom ? "Doesn't match the reference solution on the custom test:" : `Doesn't match ${where}:`}
					{match.message}
				{/if}
			</p>
		{/if}
		{#if custom && !selection && ref && ref.kind !== 'ok'}
			<div class="box box--warn" data-reference={ref.kind}>
				<p class="head">The reference solution doesn't handle this input</p>
				{#if ref.kind === 'error'}
					<pre class="msg">{ref.message}</pre>
					<p>So there is nothing to compare with. Your output is below.</p>
				{:else if ref.kind === 'timeout'}
					<p>It ran past {ref.seconds} s on these rows, so there is nothing to compare with.</p>
				{:else}
					<p>{ref.message}</p>
				{/if}
			</div>
		{/if}
		{#if custom && match && ref?.kind === 'ok'}
			<SideBySide user={outcome.result} expected={ref.result} failure={match.pass ? null : match} test="custom" />
		{:else if test && match}
			<SideBySide
				user={outcome.result}
				expected={test.expected}
				failure={match.pass ? null : match}
				test={test.n}
			/>
		{:else}
			<ResultTable data={outcome.result} label="Your output" />
		{/if}
		<p class="meta">{meta(outcome.result.rows.length, outcome.ms)}</p>
	</div>
{:else if outcome.kind === 'error'}
	<div class="box box--fail" data-run="error">
		<p class="head">
			Error{#if selection}<span class="where"> in the selection</span>{/if}{#if outcome.line !== null}<span class="where"
					>{` · line ${outcome.line}, column ${outcome.column}`}</span
				>{/if}
		</p>
		<pre class="msg">{outcome.message}</pre>
		{#if help}<ErrorHelp {help} />{/if}
	</div>
{:else if outcome.kind === 'invalid'}
	<div class="box box--warn" data-run="invalid">
		<p class="head">{outcome.message}</p>
	</div>
{:else if outcome.kind === 'timeout'}
	<div class="box box--warn" data-run="timeout">
		<p class="head">Stopped after {outcome.seconds} s</p>
		<p>
			The query ran too long, so PostgreSQL was restarted. The usual cause is a join without a
			matching condition, which pairs every row with every other row, or a recursive CTE whose
			recursive part never stops. Check your <code>ON</code> clauses (and the recursive part's
			<code>WHERE</code>) and run again.
		</p>
	</div>
{:else}
	<div class="box box--fail" data-run="engine">
		<p class="head">PostgreSQL couldn't run your query</p>
		<p>{outcome.message} Run again to retry, or reload the page.</p>
	</div>
{/if}

<style>
	.note {
		color: var(--text-muted);
		font-size: 0.88rem;
	}
	.ok {
		display: grid;
		grid-template-columns: minmax(0, 1fr);
		gap: 10px;
	}
	.verdict {
		display: flex;
		align-items: baseline;
		gap: 8px;
		padding: 8px 12px;
		border-radius: var(--radius-sm);
		font-size: 0.86rem;
	}
	.verdict.pass {
		background: var(--pass-soft);
		color: var(--pass);
	}
	.verdict.fail {
		background: var(--fail-soft);
		color: var(--fail);
	}
	.mark {
		font-weight: 700;
	}
	.sel {
		padding: 8px 12px;
		border-radius: var(--radius-sm);
		background: var(--accent-soft);
		font-size: 0.86rem;
	}
	.meta {
		font-family: var(--font-mono);
		font-size: 0.72rem;
		color: var(--text-muted);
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
	.box--warn {
		border-color: var(--warn);
		background: var(--warn-soft);
	}
	.head {
		font-weight: 600;
	}
	.box--fail .head {
		color: var(--fail);
	}
	.box--warn .head {
		color: var(--warn);
	}
	.where {
		font-weight: 500;
	}
	.msg {
		margin: 0;
		font-family: var(--font-mono);
		font-size: 0.8rem;
		white-space: pre-wrap;
		color: var(--text);
	}
</style>
