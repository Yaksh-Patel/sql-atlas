<script lang="ts">
	// One study plan (chunk 12e): intro, progress, Continue, then the steps in order under their
	// section headings. Problem links carry ?plan=<slug>, so the workspace shows the step and
	// moves within the plan.
	import { onMount } from 'svelte';
	import { fade } from 'svelte/transition';
	import { resolve } from '$app/paths';
	import { ms } from '#lib/motion.js';
	import { progress, type ProblemProgress } from '#lib/progress/index.js';
	import { nextStep, planSteps, planTally } from '#lib/plans.js';
	import PageMeta from '#lib/components/PageMeta.svelte';
	import Ring from '#lib/components/Ring.svelte';
	import DifficultyBar from '#lib/components/DifficultyBar.svelte';
	import type { ProblemMeta } from '#lib/problems/types.js';
	import type { PageProps } from './$types';

	const LEVELS = ['easy', 'medium', 'hard'] as const;
	const ZERO = { easy: 0, medium: 0, hard: 0 };

	let { data }: PageProps = $props();
	const index = $derived(data.index);
	const plan = $derived(data.plan);

	let prog = $state.raw<Record<string, ProblemProgress>>({});
	let mounted = $state(false);
	onMount(() => {
		prog = progress.all();
		mounted = true;
		return progress.subscribe(() => (prog = progress.all()));
	});

	const bySlug = $derived(new Map(index.problems.map((p) => [p.slug, p])));
	const steps = $derived(planSteps(plan, index.problems));
	const tally = $derived(planTally(steps, prog));
	const next = $derived(nextStep(steps, prog));
	const started = $derived(mounted && tally.solved + tally.attempted > 0);

	// Sections with their first step's number, so numbering runs on across headings.
	const sections = $derived.by(() => {
		let n = 0;
		return plan.sections.map((s) => {
			const items = s.problems.flatMap((slug) => bySlug.get(slug) ?? []);
			const start = n + 1;
			n += items.length;
			return { title: s.title, items, start };
		});
	});

	const num = (id: number) => String(id).padStart(4, '0');
	const stepHref = (p: ProblemMeta) => `${resolve('/problems/[slug]', { slug: p.slug })}/?plan=${plan.slug}`;
	const statusOf = (slug: string) => (mounted ? prog[slug]?.status : undefined);
</script>

<PageMeta title="{plan.title} · Study plans · SQL Atlas" description={plan.blurb} />

<article class="wrap wrap--read plan" data-ready={mounted || undefined}>
	<a class="back" href={`${resolve('/plans')}/`}>
		<svg viewBox="0 0 16 16" aria-hidden="true"><path d="M10 3 5 8l5 5" /></svg>
		All study plans
	</a>
	<span class="kicker">Study plan</span>
	<h1>{plan.title}</h1>
	<p class="lede">{plan.blurb}</p>

	<div class="summary">
		<Ring value={mounted ? tally.solved : 0} total={tally.total} label="Solved" size={84} />
		<div class="go">
			{#if next}
				<p class="next-line" data-plan-next={next.problem.slug}>
					{#if started}
						Next up: step {next.step}, <b>{next.problem.title}</b>
					{:else}
						Starts with <b>{next.problem.title}</b>
					{/if}
				</p>
				<a class="btn btn--primary" href={stepHref(next.problem)}>{started ? 'Continue' : 'Start the plan'}</a>
			{:else}
				<p class="next-line done" data-plan-done in:fade={{ duration: ms(160) }}>
					<span aria-hidden="true">✓</span> Plan complete: you've solved all {tally.total} problems.
				</p>
				<a class="btn" href={`${resolve('/plans')}/`}>Pick another plan</a>
			{/if}
		</div>
		<div class="mix" data-plan-mix>
			{#each LEVELS.filter((d) => tally[d] > 0) as d (d)}
				<span class="mix-row">
					<span class="pill-text pill-text--{d}">{d}</span>
					<span class="mix-n">{mounted ? tally.solvedBy[d] : 0} / {tally[d]}</span>
				</span>
			{/each}
			<DifficultyBar solved={mounted ? tally.solvedBy : ZERO} total={tally.total} />
		</div>
	</div>

	{#each sections as s, i (i)}
		<section class="section" aria-labelledby={s.title ? `sec-${i}` : undefined} aria-label={s.title ? undefined : 'Steps'}>
			{#if s.title}<h2 id="sec-{i}">{s.title}</h2>{/if}
			<ol class="steps" start={s.start}>
				{#each s.items as p, j (p.slug)}
					{@const st = statusOf(p.slug)}
					{@const isNext = mounted && next?.problem.slug === p.slug}
					<li class:next={isNext} data-step={p.slug}>
						<span class="n" aria-hidden="true">{s.start + j}</span>
						<a class="step" href={stepHref(p)}>
							<span class="pnum">{num(p.id)}</span>
							<span class="ptitle">{p.title}</span>
						</a>
						<span class="pill pill--{p.difficulty}">{p.difficulty}</span>
						<span class="st st--{st ?? 'todo'}" data-status={st ?? 'todo'}>
							{#if st === 'solved'}<span aria-hidden="true">✓</span> Solved
							{:else if st === 'attempted'}<span aria-hidden="true">◐</span> Attempted
							{:else}<span class="visually-hidden">Not started</span>{/if}
						</span>
					</li>
				{/each}
			</ol>
		</section>
	{/each}
</article>

<style>
	.plan {
		padding-top: 56px;
		padding-bottom: 96px;
	}
	.back {
		display: inline-flex;
		align-items: center;
		gap: 6px;
		margin-bottom: 22px;
		font-size: 0.88rem;
		color: var(--text-muted);
	}
	.back:hover {
		color: var(--accent);
	}
	.back svg {
		width: 14px;
		height: 14px;
		fill: none;
		stroke: currentColor;
		stroke-width: 1.8;
	}
	.kicker {
		display: block;
	}
	h1 {
		margin: 12px 0 14px;
		font-size: 2.4rem;
	}
	.lede {
		max-width: var(--measure);
		font-size: 1.05rem;
		color: var(--text-muted);
	}
	.summary {
		display: flex;
		align-items: center;
		gap: 24px;
		margin: 28px 0 8px;
		padding: 18px 22px;
		border: 1px solid var(--accent-line);
		border-radius: var(--radius);
		background: linear-gradient(135deg, var(--accent-soft), var(--surface) 70%);
		box-shadow: var(--card-depth);
	}
	.summary :global(.ring) {
		margin: 0;
	}
	.go {
		display: grid;
		gap: 10px;
		justify-items: start;
	}
	.mix {
		display: grid;
		gap: 6px;
		width: 190px;
		margin-left: auto;
		font-size: 0.86rem;
	}
	.mix-row {
		display: flex;
		justify-content: space-between;
	}
	.pill-text {
		text-transform: capitalize;
	}
	.pill-text--easy {
		color: var(--easy);
	}
	.pill-text--medium {
		color: var(--medium);
	}
	.pill-text--hard {
		color: var(--hard);
	}
	.mix-n {
		font-variant-numeric: tabular-nums;
		color: var(--text-muted);
	}
	.mix :global(.bar) {
		margin-top: 4px;
	}
	.next-line {
		margin: 0;
		color: var(--text-muted);
	}
	.next-line b {
		color: var(--text);
		font-weight: 600;
	}
	.done {
		color: var(--pass);
		font-weight: 500;
	}
	.section h2 {
		margin: 36px 0 12px;
		font-size: 1.2rem;
	}
	.section:not(:has(h2)) {
		margin-top: 28px;
	}
	.steps {
		margin: 0;
		padding: 0;
		list-style: none;
		border: 1px solid var(--border);
		border-radius: var(--radius);
		background: var(--surface);
		overflow: hidden;
		box-shadow: var(--card-depth);
	}
	.steps li {
		display: grid;
		grid-template-columns: 28px minmax(0, 1fr) auto 104px;
		align-items: center;
		gap: 14px;
		padding: 11px 16px;
		border-top: 1px solid var(--border-soft);
		transition: background 0.18s var(--ease);
	}
	.steps li:first-child {
		border-top: 0;
	}
	.steps li:hover {
		background: var(--bg-alt);
	}
	.steps li.next {
		background: var(--accent-soft);
	}
	.n {
		font-family: var(--font-mono);
		font-size: 0.78rem;
		color: var(--text-muted);
		text-align: right;
	}
	.step {
		display: flex;
		align-items: baseline;
		gap: 10px;
		min-width: 0;
		color: var(--text);
	}
	.step:hover .ptitle {
		color: var(--accent);
	}
	.pnum {
		font-family: var(--font-mono);
		font-size: 0.76rem;
		color: var(--text-muted);
	}
	.ptitle {
		overflow: hidden;
		text-overflow: ellipsis;
		white-space: nowrap;
		font-weight: 500;
		transition: color 0.18s var(--ease);
	}
	.pill {
		text-transform: capitalize;
	}
	.st {
		font-size: 0.8rem;
		font-weight: 600;
	}
	.st--solved {
		color: var(--pass);
	}
	.st--attempted {
		color: var(--warn);
	}
</style>
