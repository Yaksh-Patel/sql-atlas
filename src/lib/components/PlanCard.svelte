<script lang="ts">
	// One study plan as a card: title, blurb, size and difficulty mix, and (once hydrated) how far
	// this browser has got. Used on /plans/ and in the home page's band.
	import { resolve } from '$app/paths';
	import type { Plan } from '#lib/problems/types.js';
	import type { PlanTally } from '#lib/plans.js';

	let {
		plan,
		tally,
		mounted,
		compact = false
	}: { plan: Plan; tally: PlanTally; mounted: boolean; compact?: boolean } = $props();

	const pct = $derived(tally.total ? Math.round((tally.solved / tally.total) * 100) : 0);
	const mix = $derived(
		(['easy', 'medium', 'hard'] as const).filter((d) => tally[d] > 0).map((d) => ({ d, n: tally[d] }))
	);
</script>

<a class="plan-card" class:compact href={`${resolve('/plans/[slug]', { slug: plan.slug })}/`} data-plan={plan.slug}>
	<span class="top">
		<span class="title">{plan.title}</span>
		<span class="go" aria-hidden="true">→</span>
	</span>
	{#if !compact}<span class="blurb">{plan.blurb}</span>{/if}
	<span class="mix">
		<span class="count">{tally.total} problems</span>
		{#each mix as m (m.d)}
			<span class="dot dot--{m.d}">{m.n} {m.d}</span>
		{/each}
	</span>
	<span class="foot">
		<span class="track" aria-hidden="true"><span style:width="{mounted ? pct : 0}%"></span></span>
		<span class="n" data-plan-solved>{mounted ? tally.solved : 0}/{tally.total} solved</span>
	</span>
</a>

<style>
	.plan-card {
		display: grid;
		align-content: start;
		gap: 10px;
		height: 100%;
		padding: 18px 20px;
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
	.compact {
		padding: 14px 16px;
		gap: 8px;
	}
	.top {
		display: flex;
		align-items: baseline;
		justify-content: space-between;
		gap: 12px;
	}
	.title {
		font-family: var(--font-display);
		font-size: 1.12rem;
		font-weight: 600;
		letter-spacing: -0.01em;
	}
	.compact .title {
		font-size: 1rem;
	}
	.go {
		color: var(--text-faint);
		transition: transform 0.18s var(--ease);
	}
	.plan-card:hover .go {
		color: var(--accent);
		transform: translateX(3px);
	}
	.blurb {
		font-size: 0.9rem;
		color: var(--text-muted);
	}
	.mix {
		display: flex;
		flex-wrap: wrap;
		gap: 4px 12px;
		font-family: var(--font-mono);
		font-size: 0.74rem;
		color: var(--text-muted);
	}
	.count {
		color: var(--text);
	}
	.dot::before {
		content: '';
		display: inline-block;
		width: 7px;
		height: 7px;
		margin-right: 5px;
		border-radius: 50%;
		vertical-align: 1px;
	}
	.dot--easy::before {
		background: var(--easy);
	}
	.dot--medium::before {
		background: var(--medium);
	}
	.dot--hard::before {
		background: var(--hard);
	}
	.foot {
		display: grid;
		grid-template-columns: minmax(0, 1fr) auto;
		align-items: center;
		gap: 10px;
		margin-top: 2px;
	}
	.track {
		height: 5px;
		border-radius: 999px;
		background: var(--bg-alt);
		overflow: hidden;
	}
	.track span {
		display: block;
		height: 100%;
		border-radius: inherit;
		background: var(--accent);
		transition: width 0.6s var(--ease);
	}
	.n {
		font-family: var(--font-mono);
		font-size: 0.74rem;
		color: var(--text-muted);
	}
</style>
