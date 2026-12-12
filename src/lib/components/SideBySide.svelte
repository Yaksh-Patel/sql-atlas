<script lang="ts">
	// Your output beside the expected output for one test, differences marked. Used by a wrong
	// Submit, by a Run on a chosen test, and by a Run on a custom test (where the other side is
	// the reference solution's output on the same rows). Each side has its own coloured, labelled frame (✗ red
	// for yours, ✓ green for expected) so the two never read as one at a glance (Yaksh,
	// 2026-12-06); the label carries the meaning, the colour only helps.
	import type { ResultSet } from '#lib/engine/session.js';
	import { diffMarks, type CompareFailure } from '#lib/verdict.js';
	import ResultTable from './ResultTable.svelte';

	let {
		user,
		expected,
		failure,
		test
	}: {
		user: ResultSet;
		expected: ResultSet;
		/** The failed comparison, or null when the outputs match. */
		failure: CompareFailure | null;
		/** 1-based test number, for the tables' names, or a custom test. */
		test: number | 'custom';
	} = $props();

	const custom = $derived(test === 'custom');
	const where = $derived(custom ? 'the custom test' : `test ${test}`);

	const marks = $derived(failure ? diffMarks(failure) : null);
	const hasMarks = $derived(!!marks && marks.user.size + marks.expected.size > 0);
	let onlyDiff = $state(false);
</script>

<div class="cmp">
	<div class="sbs" data-sides>
		<div class="side side--user" class:match={!failure}>
			<!-- The filter sits in this side's header bar (chunk 21c), so the tables start right under
			     a verdict's header. -->
			<div class="shead">
				<h4><span class="icon" aria-hidden="true">{failure ? '✗' : '✓'}</span> Your output</h4>
				{#if hasMarks}
					<label class="only">
						<input type="checkbox" bind:checked={onlyDiff} />
						Show only differing rows
					</label>
				{/if}
			</div>
			<ResultTable
				data={user}
				maxHeight="320px"
				numbered
				marks={marks?.user}
				markCell={marks?.cell}
				onlyMarked={onlyDiff}
				label="Your output on {where}"
			/>
		</div>
		<div class="side side--expected">
			<div class="shead">
				<h4>
					<span class="icon" aria-hidden="true">✓</span>
					{custom ? 'Reference solution' : 'Expected'}
				</h4>
			</div>
			<ResultTable
				data={expected}
				maxHeight="320px"
				numbered
				marks={marks?.expected}
				markCell={marks?.cell}
				onlyMarked={onlyDiff}
				label={custom ? 'Reference solution output on the custom test' : `Expected output on ${where}`}
			/>
		</div>
	</div>
	{#if hasMarks}
		<p class="legend">
			<span><b>+</b> in your output, not {custom ? "in the reference's" : 'expected'}</span>
			<span><b>−</b> {custom ? "in the reference's" : 'expected'}, missing from yours</span>
			{#if marks?.user && [...marks.user.values()].includes('changed')}<span><b>~</b> out of order</span
				>{/if}
		</p>
	{/if}
	{#if failure?.diff?.truncated}
		<p class="muted">Only the first 50 differences on each side are marked.</p>
	{/if}
</div>

<style>
	.only {
		display: inline-flex;
		align-items: center;
		gap: 6px;
		margin-left: auto;
		font-size: 0.76rem;
		line-height: 1.2;
		color: var(--text);
		white-space: nowrap;
		cursor: pointer;
	}
	.only input {
		accent-color: var(--accent);
	}
	/* The container is the wrapper: a container query can't measure its own element. */
	.cmp {
		display: grid;
		gap: 12px;
		container-type: inline-size;
	}
	.sbs {
		display: grid;
		gap: 12px;
	}
	@container (min-width: 620px) {
		.sbs {
			grid-template-columns: minmax(0, 1fr) minmax(0, 1fr);
		}
	}
	/* One frame per side: a tinted header bar in the side's colour joined to its table. */
	.side {
		--c: var(--fail);
		--c-soft: var(--fail-soft);
		min-width: 0;
		border: 1px solid var(--c);
		border-radius: var(--radius-sm);
		overflow: hidden;
	}
	.side--user.match,
	.side--expected {
		--c: var(--pass);
		--c-soft: var(--pass-soft);
	}
	.side :global(.rt) {
		border: 0;
		border-radius: 0;
	}
	.shead {
		display: flex;
		flex-wrap: wrap;
		align-items: center;
		gap: 4px 12px;
		min-height: 31px;
		padding: 4px 12px;
		border-bottom: 1px solid var(--c);
		background: var(--c-soft);
	}
	h4 {
		display: flex;
		align-items: center;
		gap: 6px;
		color: var(--c);
		font-family: var(--font-mono);
		font-size: 0.72rem;
		font-weight: 600;
		letter-spacing: 0.06em;
		text-transform: uppercase;
	}
	.icon {
		font-family: var(--font-body);
		font-size: 0.85rem;
		letter-spacing: 0;
	}
	.legend {
		display: flex;
		flex-wrap: wrap;
		gap: 16px;
		font-size: 0.76rem;
		color: var(--text-muted);
	}
	.legend b {
		font-family: var(--font-mono);
		color: var(--text);
	}
	.muted {
		font-size: 0.82rem;
		color: var(--text-muted);
	}
</style>
