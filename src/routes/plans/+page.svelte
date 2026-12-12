<script lang="ts">
	// Every study plan as a tile (chunk 12e; decluttered in 12g: no kicker or lede; 21b put each
	// plan's blurb and its next step on the tile). Progress is read after mount, like every page.
	import { onMount } from 'svelte';
	import { progress, type ProblemProgress } from '#lib/progress/index.js';
	import { nextStep, planSteps, planTally } from '#lib/plans.js';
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

	const cards = $derived(
		index.plans.map((plan) => {
			const steps = planSteps(plan, index.problems);
			return { plan, tally: planTally(steps, prog), next: nextStep(steps, prog) };
		})
	);
</script>

<PageMeta
	title="Study plans · SQL Atlas"
	description="Ordered paths through the SQL Atlas problems, each building on the one before: SQL basics, window functions, dates and time, an interview warm-up and the Hard set. Your progress counts in every plan a problem belongs to."
/>

<article class="wrap plans" data-ready={mounted || undefined}>
	<h1>Study plans</h1>

	<ul class="grid">
		{#each cards as c (c.plan.slug)}
			<li><PlanCard plan={c.plan} tally={c.tally} next={c.next} {mounted} /></li>
		{/each}
	</ul>
</article>

<style>
	.plans {
		padding-top: 72px;
		padding-bottom: 96px;
	}
	h1 {
		margin: 0;
		font-size: 2.5rem;
	}
	/* Three tiles a row at desktop widths (≥ 1024 px leaves room for three 300 px tiles). */
	.grid {
		display: grid;
		grid-template-columns: repeat(auto-fill, minmax(300px, 1fr));
		gap: 20px;
		margin: 32px 0 0;
		padding: 0;
		list-style: none;
	}
</style>
