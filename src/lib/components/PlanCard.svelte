<script lang="ts">
	// One study plan as a tile on /plans/ (chunk 12g; 21b added the blurb and the footer): the
	// title, the plan's one-line pitch, solved / total per difficulty the plan has, the shared
	// segmented bar, then a footer that goes straight to the next step ("Continue: step 7 →")
	// beside the plan's total. The title link covers the tile (stretched), so the footer can be
	// a link of its own without nesting one link in another. Progress is read after mount;
	// before it, everything is 0 and the footer offers step 1.
	import { resolve } from '$app/paths';
	import type { Plan, ProblemMeta } from '#lib/problems/types.js';
	import type { PlanTally } from '#lib/plans.js';
	import DifficultyBar from './DifficultyBar.svelte';

	let {
		plan,
		tally,
		next,
		mounted
	}: {
		plan: Plan;
		tally: PlanTally;
		/** The first unsolved step, or null when the plan is done. */
		next: { problem: ProblemMeta; step: number } | null;
		mounted: boolean;
	} = $props();

	const LABELS = { easy: 'Easy', medium: 'Medium', hard: 'Hard' } as const;
	const ZERO = { easy: 0, medium: 0, hard: 0 };

	const solvedBy = $derived(mounted ? tally.solvedBy : ZERO);
	const rows = $derived(
		(['easy', 'medium', 'hard'] as const)
			.filter((d) => tally[d] > 0)
			.map((d) => ({ d, solved: solvedBy[d], total: tally[d] }))
	);
	const solved = $derived(mounted ? tally.solved : 0);
	const started = $derived(mounted && tally.solved + tally.attempted > 0);
	const done = $derived(mounted && !next);
</script>

<div class="plan-card" data-plan={plan.slug}>
	<span class="head">
		<a class="title" href={`${resolve('/plans/[slug]', { slug: plan.slug })}/`}>{plan.title}</a>
		<span class="go" aria-hidden="true">→</span>
	</span>
	<p class="blurb">{plan.blurb}</p>

	<span class="table">
		{#each rows as r (r.d)}
			<span class="row">
				<span class="label label--{r.d}">{LABELS[r.d]}</span>
				<span class="num"><span class="n">{r.solved}</span> / <span class="n">{r.total}</span></span>
			</span>
		{/each}
	</span>

	<DifficultyBar solved={solvedBy} total={tally.total} size="md" />

	<span class="foot">
		{#if done}
			<span class="complete" data-plan-complete><span aria-hidden="true">✓</span> Plan complete</span>
		{:else if next}
			<a
				class="cont"
				data-plan-continue={next.step}
				href={`${resolve('/problems/[slug]', { slug: next.problem.slug })}/?plan=${plan.slug}`}
				>{started ? 'Continue' : 'Start'}: step {next.step}<span class="visually-hidden"
					>, {next.problem.title}</span
				><span class="arrow" aria-hidden="true">→</span></a
			>
		{/if}
		<span class="total"
			><span class="num" data-plan-solved><span class="n">{solved}</span> / <span class="n">{tally.total}</span></span> solved</span
		>
	</span>
</div>

<style>
	.plan-card {
		position: relative;
		display: flex;
		flex-direction: column;
		gap: 16px;
		height: 100%;
		padding: 22px 24px 0;
		border: 1px solid var(--border);
		border-radius: var(--radius);
		background: var(--surface);
		color: var(--text);
		box-shadow: var(--card-depth);
		transition:
			border-color var(--dur-feedback) var(--ease),
			transform var(--dur-feedback) var(--ease),
			box-shadow var(--dur-feedback) var(--ease);
	}
	/* The tile lifts on hover (DESIGN.md → Motion), and shows the title link's focus ring. */
	.plan-card:hover {
		border-color: var(--accent-line);
		transform: translateY(var(--lift));
		box-shadow: var(--lift-shadow);
	}
	.plan-card:has(.title:focus-visible) {
		outline: 2px solid var(--accent);
		outline-offset: 3px;
	}
	.head {
		display: flex;
		align-items: baseline;
		justify-content: space-between;
		gap: 12px;
	}
	.title {
		font-family: var(--font-display);
		font-size: 1.3rem;
		font-weight: 600;
		line-height: 1.25;
		letter-spacing: -0.01em;
		color: var(--text);
	}
	.title:hover {
		color: var(--text);
	}
	.title:focus-visible {
		outline: none;
	}
	/* The whole tile is the title link's hit area; the footer link sits above it. */
	.title::after {
		content: '';
		position: absolute;
		inset: 0;
		border-radius: inherit;
	}
	.go {
		font-size: 1.1rem;
		color: var(--text-faint);
		transition:
			color var(--dur-feedback) var(--ease),
			transform var(--dur-feedback) var(--ease);
	}
	.plan-card:hover .go {
		color: var(--accent);
		transform: translateX(3px);
	}
	.blurb {
		display: -webkit-box;
		-webkit-line-clamp: 3;
		line-clamp: 3;
		-webkit-box-orient: vertical;
		overflow: hidden;
		margin: -6px 0 0;
		font-size: 0.88rem;
		line-height: 1.55;
		color: var(--text-muted);
	}
	.table {
		display: grid;
		gap: 6px;
		/* Pushes the table, bar and footer to the bottom, so tiles in a row line up. */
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
	/* Footer: the next step (or "Plan complete") and the plan's total. */
	.foot {
		display: flex;
		align-items: center;
		justify-content: space-between;
		gap: 12px;
		margin: 2px -24px 0;
		padding: 12px 24px 14px;
		border-top: 1px solid var(--border-soft);
		font-size: 0.86rem;
	}
	.cont {
		position: relative;
		z-index: 1;
		display: inline-flex;
		align-items: center;
		gap: 6px;
		font-weight: 500;
		color: var(--accent);
	}
	.cont:hover {
		color: var(--accent-hover);
	}
	.arrow {
		transition: transform var(--dur-feedback) var(--ease);
	}
	.cont:hover .arrow,
	.cont:focus-visible .arrow {
		transform: translateX(3px);
	}
	.complete {
		font-weight: 500;
		color: var(--pass);
	}
	.total {
		margin-left: auto;
		color: var(--text-muted);
		white-space: nowrap;
	}
	.total .num .n:first-child {
		font-weight: 600;
	}
</style>
