<script lang="ts">
	// Every study plan as a card (chunk 12e). Progress is read after mount, like every page.
	import { onMount } from 'svelte';
	import { progress, type ProblemProgress } from '#lib/progress/index.js';
	import { planSteps, planTally } from '#lib/plans.js';
	import PageMeta from '#lib/components/PageMeta.svelte';
	import PlanCard from '#lib/components/PlanCard.svelte';
	import type { PageProps } from './$types';

	let { data }: PageProps = $props();
	const index = $derived(data.index);

	let prog = $state.raw<Record<string, ProblemProgress>>({});
	let mounted = $state(false);
	onMount(() => {
		prog = progress.all();
		mounted = true;
		return progress.subscribe(() => (prog = progress.all()));
	});

	const cards = $derived(index.plans.map((plan) => ({ plan, tally: planTally(planSteps(plan, index.problems), prog) })));
</script>

<PageMeta
	title="Study plans · SQL Atlas"
	description="Ordered paths through the SQL Atlas problems: SQL basics, window functions, dates and time, an interview warm-up and the Hard set."
/>

<article class="wrap plans" data-ready={mounted || undefined}>
	<span class="kicker">Study plans</span>
	<h1>Study plans</h1>
	<p class="lede">
		Paths through the problems in a sensible order, each building on the one before. Your progress
		counts in every plan a problem belongs to, and nothing needs signing up for.
	</p>

	<ul class="grid">
		{#each cards as c (c.plan.slug)}
			<li><PlanCard plan={c.plan} tally={c.tally} {mounted} /></li>
		{/each}
	</ul>
</article>

<style>
	.plans {
		padding-top: 72px;
		padding-bottom: 96px;
	}
	h1 {
		margin: 12px 0 16px;
		font-size: 2.5rem;
	}
	.lede {
		max-width: var(--measure);
		font-size: 1.05rem;
		color: var(--text-muted);
	}
	.grid {
		display: grid;
		grid-template-columns: repeat(auto-fill, minmax(320px, 1fr));
		gap: 16px;
		margin: 36px 0 0;
		padding: 0;
		list-style: none;
	}
</style>
