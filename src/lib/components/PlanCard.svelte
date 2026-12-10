<script lang="ts">
	// One study plan as a tile on /plans/ (chunk 12g): the title, then a small table of solved /
	// total per difficulty the plan has, a Total row, and the shared segmented bar. No blurb here:
	// it lives on the plan's own page. Progress is read after mount; before it, everything is 0.
	import { resolve } from '$app/paths';
	import type { Plan } from '#lib/problems/types.js';
	import type { PlanTally } from '#lib/plans.js';
	import DifficultyBar from './DifficultyBar.svelte';

	let { plan, tally, mounted }: { plan: Plan; tally: PlanTally; mounted: boolean } = $props();

	const LABELS = { easy: 'Easy', medium: 'Medium', hard: 'Hard' } as const;
	const ZERO = { easy: 0, medium: 0, hard: 0 };

	const solvedBy = $derived(mounted ? tally.solvedBy : ZERO);
	const rows = $derived(
		(['easy', 'medium', 'hard'] as const)
			.filter((d) => tally[d] > 0)
			.map((d) => ({ d, solved: solvedBy[d], total: tally[d] }))
	);
	const solved = $derived(mounted ? tally.solved : 0);
</script>

<a
	class="plan-card"
	href={`${resolve('/plans/[slug]', { slug: plan.slug })}/`}
	data-plan={plan.slug}
>
	<span class="head">
		<span class="title">{plan.title}</span>
		<span class="go" aria-hidden="true">→</span>
	</span>

	<span class="table">
		{#each rows as r (r.d)}
			<span class="row">
				<span class="label label--{r.d}">{LABELS[r.d]}</span>
				<span class="num"><span class="n">{r.solved}</span> / <span class="n">{r.total}</span></span>
			</span>
		{/each}
		<span class="row row--total">
			<span class="label">Total</span>
			<span class="num" data-plan-solved><span class="n">{solved}</span> / <span class="n">{tally.total}</span></span>
		</span>
	</span>

	<DifficultyBar solved={solvedBy} total={tally.total} size="md" />
</a>

<style>
	.plan-card {
		display: flex;
		flex-direction: column;
		gap: 18px;
		height: 100%;
		padding: 22px 24px 24px;
		border: 1px solid var(--border);
		border-radius: var(--radius);
		background: var(--surface);
		color: var(--text);
		transition:
			border-color 0.18s var(--ease),
			transform 0.18s var(--ease),
			box-shadow 0.18s var(--ease);
	}
	.plan-card:hover {
		border-color: var(--accent-line);
		color: var(--text);
		transform: translateY(-2px);
		box-shadow: 0 12px 30px -20px var(--shadow);
	}
	.head {
		display: flex;
		align-items: baseline;
		justify-content: space-between;
		gap: 12px;
		/* Titles run to one or two lines; the table below starts at the same height in every tile. */
		min-height: 2.6em;
	}
	.title {
		font-family: var(--font-display);
		font-size: 1.3rem;
		font-weight: 600;
		line-height: 1.25;
		letter-spacing: -0.01em;
	}
	.go {
		font-size: 1.1rem;
		color: var(--text-faint);
		transition:
			color 0.18s var(--ease),
			transform 0.18s var(--ease);
	}
	.plan-card:hover .go {
		color: var(--accent);
		transform: translateX(3px);
	}
	.table {
		display: grid;
		gap: 6px;
		/* Pushes the table and bar to the bottom, so tiles in a row line up. */
		margin-top: auto;
		font-size: 0.92rem;
	}
	.row {
		display: flex;
		align-items: baseline;
		justify-content: space-between;
		gap: 16px;
	}
	.label {
		font-weight: 500;
	}
	.label--easy {
		color: var(--easy);
	}
	.label--medium {
		color: var(--medium);
	}
	.label--hard {
		color: var(--hard);
	}
	.num {
		color: var(--text-muted);
		font-variant-numeric: tabular-nums;
		white-space: nowrap;
	}
	/* Each number gets two digits' width; solved right-aligned, total left-aligned, so the slashes
	   line up down the column and no gap opens after them. */
	.n {
		display: inline-block;
		min-width: 2ch;
		text-align: right;
	}
	.num .n:last-child {
		text-align: left;
	}
	.num .n:first-child {
		color: var(--text);
	}
	.row--total {
		margin-top: 4px;
		padding-top: 10px;
		border-top: 1px solid var(--border-soft);
	}
	.row--total .label,
	.row--total .num .n:first-child {
		font-weight: 600;
	}
</style>
