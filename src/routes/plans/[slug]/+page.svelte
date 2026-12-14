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

	/** One difficulty through the whole plan (SQL basics, the Hard set): the per-step pill says nothing. */
	const mixed = $derived(LEVELS.filter((d) => tally[d] > 0).length > 1);
	/** Solved steps per section, for the "3 / 5" beside each heading. */
	const sectionSolved = (items: ProblemMeta[]) => items.filter((p) => statusOf(p.slug) === 'solved').length;

	const num = (id: number) => String(id).padStart(4, '0');
	const stepHref = (p: ProblemMeta) => `${resolve('/problems/[slug]', { slug: p.slug })}/?plan=${plan.slug}`;
	const statusOf = (slug: string) => (mounted ? prog[slug]?.status : undefined);
</script>

<PageMeta title="{plan.title} · Study plans · SQL Atlas" description={plan.blurb} />

<article class="wrap plan" data-ready={mounted || undefined}>
	<a class="back" href={`${resolve('/plans')}/`}>
		<svg viewBox="0 0 16 16" aria-hidden="true"><path d="M10 3 5 8l5 5" /></svg>
		All study plans
	</a>

	<!-- Two columns (chunk 21d): the intro and the steps at the left, the summary card at the right
	     (sticky). The card comes before the steps in the DOM, so Continue is the first stop after
	     the intro, as it is to the eye. -->
	<div class="layout">
		<header class="intro">
			<span class="kicker">Study plan</span>
			<h1>{plan.title}</h1>
			<p class="lede">{plan.blurb}</p>
		</header>

		<div class="side">
			<div class="summary">
				<div class="sum-top">
					<Ring value={mounted ? tally.solved : 0} total={tally.total} label="Solved" size={84} />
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
			</div>
		</div>

		<div class="body">
			{#each sections as s, i (i)}
				{@const done = sectionSolved(s.items)}
				<section
					class="section"
					aria-labelledby={s.title ? `sec-${i}` : undefined}
					aria-label={s.title ? undefined : 'Steps'}
				>
					{#if s.title}
						<div class="sec-head">
							<h2 id="sec-{i}">{s.title}</h2>
							<span class="sec-n" class:sec-done={done === s.items.length} data-section-solved="{done}/{s.items.length}"
								>{#if done === s.items.length}<span aria-hidden="true">{'✓ '}</span>{/if}{done} / {s.items.length}<span
									class="visually-hidden">{' solved'}</span
								></span
							>
						</div>
					{/if}
					<ol class="steps" class:mixed start={s.start}>
						{#each s.items as p, j (p.slug)}
							{@const st = statusOf(p.slug)}
							{@const isNext = mounted && next?.problem.slug === p.slug}
							<li
								class:next={isNext}
								class:solved={st === 'solved'}
								data-step={p.slug}
								style:--i={Math.min(s.start + j - 1, 10)}
							>
								<!-- The rail's node: decorative, the status text says the same. -->
								<span class="node node--{isNext ? 'next' : (st ?? 'todo')}" aria-hidden="true" data-node>
									{#if st === 'solved'}<svg viewBox="0 0 12 12"><path d="M2.6 6.3 5 8.6l4.4-5" /></svg>{/if}
								</span>
								<span class="n" aria-hidden="true">{s.start + j}</span>
								<a class="step" href={stepHref(p)}>
									<span class="pnum">{num(p.id)}</span>
									<span class="ptitle">{p.title}</span>
								</a>
								{#if mixed}<span class="pill pill--{p.difficulty}">{p.difficulty}</span>{/if}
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
		</div>
	</div>
</article>

<style>
	.plan {
		padding-top: 48px;
		padding-bottom: 96px;
	}
	.back {
		display: inline-flex;
		align-items: center;
		gap: 6px;
		margin-bottom: 18px;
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

	/* ---- Layout: intro and steps at the left, the summary card (about 4 / 12) beside them ---- */
	.layout {
		display: grid;
		grid-template-columns: minmax(0, 1fr) clamp(280px, 31%, 360px);
		grid-template-areas:
			'intro side'
			'body side';
		grid-template-rows: auto 1fr;
		column-gap: 28px;
	}
	.intro {
		grid-area: intro;
	}
	.side {
		grid-area: side;
	}
	.body {
		grid-area: body;
	}
	.kicker {
		display: block;
	}
	h1 {
		margin: 10px 0 12px;
		font-size: 2.4rem;
	}
	.lede {
		max-width: var(--measure);
		margin: 0;
		font-size: 1.05rem;
		color: var(--text-muted);
	}

	/* The plan's hero surface: stays in view while the steps scroll. */
	.summary {
		position: sticky;
		top: calc(var(--header-h) + 20px);
		display: grid;
		gap: 18px;
		padding: 20px 22px 22px;
		border: 1px solid var(--accent-line);
		border-radius: var(--radius);
		background: linear-gradient(160deg, var(--accent-soft), var(--surface) 75%);
		box-shadow: var(--card-depth);
	}
	.sum-top {
		display: flex;
		align-items: center;
		gap: 20px;
	}
	.summary :global(.ring) {
		margin: 0;
	}
	.mix {
		display: grid;
		gap: 6px;
		flex: 1;
		min-width: 0;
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
	.go {
		display: grid;
		gap: 12px;
		justify-items: start;
		padding-top: 16px;
		border-top: 1px solid var(--accent-line);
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

	/* ---- Sections: heading with its solved count, then the steps on a rail ---- */
	.sec-head {
		display: flex;
		align-items: baseline;
		justify-content: space-between;
		gap: 16px;
		margin: 34px 0 12px;
	}
	.sec-head h2 {
		margin: 0;
		font-size: 1.2rem;
	}
	.sec-n {
		font-family: var(--font-mono);
		font-size: 0.8rem;
		font-variant-numeric: tabular-nums;
		color: var(--text-muted);
		white-space: nowrap;
	}
	.sec-done {
		color: var(--pass);
		font-weight: 600;
	}
	.section:not(:has(.sec-head)) {
		margin-top: 30px;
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
		/* The rail: a 2 px line through 20 px nodes, centred 10 px in from the row's padding. */
		--pad: 18px;
		--node: 20px;
		--rail: color-mix(in srgb, var(--text-faint) 32%, transparent);
	}
	.steps li {
		position: relative;
		display: grid;
		grid-template-columns: var(--node) 22px minmax(0, 1fr) 5.6rem;
		align-items: center;
		gap: 12px;
		padding: 11px var(--pad);
		border-top: 1px solid var(--border-soft);
		transition: background var(--dur-feedback) var(--ease);
		animation: step-in 280ms var(--ease) backwards;
		animation-delay: calc(var(--i, 0) * 22ms);
	}
	.steps.mixed li {
		grid-template-columns: var(--node) 22px minmax(0, 1fr) auto 5.6rem;
	}
	@keyframes step-in {
		from {
			opacity: 0;
			transform: translateY(6px);
		}
	}
	.steps li:first-child {
		border-top: 0;
	}
	/* The line runs from node to node (above and below each node, stopping at its edge), so a
	   hollow node needs no fill. The stretch below a solved step is green: progress flows down. */
	.steps li::before,
	.steps li::after {
		content: '';
		position: absolute;
		left: calc(var(--pad) + var(--node) / 2 - 1px);
		width: 2px;
		background: var(--rail);
		transition: background var(--dur-entry) var(--ease);
	}
	.steps li::before {
		top: -1px;
		bottom: calc(50% + var(--node) / 2);
	}
	.steps li::after {
		top: calc(50% + var(--node) / 2);
		bottom: 0;
	}
	.steps li:first-child::before,
	.steps li:last-child::after {
		display: none;
	}
	.steps li.solved::after,
	.steps li.solved + li::before {
		background: var(--pass);
	}
	.steps li:hover {
		background: var(--bg-alt);
	}
	.steps li.next {
		background: var(--accent-soft);
	}

	.node {
		position: relative;
		display: grid;
		place-items: center;
		box-sizing: border-box;
		width: var(--node);
		height: var(--node);
		border: 2px solid color-mix(in srgb, var(--text-faint) 60%, transparent);
		border-radius: 50%;
		transition:
			background var(--dur-entry) var(--ease),
			border-color var(--dur-entry) var(--ease);
	}
	.node--solved {
		border-color: var(--pass);
		background: var(--pass);
	}
	.node svg {
		width: 12px;
		height: 12px;
		fill: none;
		stroke: var(--on-pass);
		stroke-width: 1.9;
		stroke-linecap: round;
		stroke-linejoin: round;
		animation: node-pop 320ms var(--ease-spring) backwards;
		animation-delay: calc(var(--i, 0) * 22ms + 120ms);
	}
	/* ◐: the left half filled. */
	.node--attempted {
		border-color: var(--warn);
		background: linear-gradient(90deg, var(--warn) 50%, transparent 50%);
	}
	/* Where Continue goes: an accent ring with a dot, and one soft pulse when it arrives. */
	.node--next {
		border-color: var(--accent);
		background: radial-gradient(circle, var(--accent) 0 3px, transparent 3.5px);
		box-shadow: 0 0 0 3px color-mix(in srgb, var(--accent) 16%, transparent);
		animation: node-pulse 900ms var(--ease) 320ms 1 backwards;
	}
	@keyframes node-pop {
		from {
			opacity: 0;
			transform: scale(0.4);
		}
	}
	@keyframes node-pulse {
		0% {
			box-shadow: 0 0 0 0 color-mix(in srgb, var(--accent) 45%, transparent);
		}
		70% {
			box-shadow: 0 0 0 9px color-mix(in srgb, var(--accent) 0%, transparent);
		}
		100% {
			box-shadow: 0 0 0 3px color-mix(in srgb, var(--accent) 16%, transparent);
		}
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
		transition: color var(--dur-feedback) var(--ease);
	}
	/* Done steps step back, so the eye lands on what is left. */
	.solved .ptitle {
		color: var(--text-muted);
	}
	.pill {
		text-transform: capitalize;
	}
	.st {
		justify-self: end;
		font-size: 0.8rem;
		font-weight: 600;
		white-space: nowrap;
	}
	.st--solved {
		color: var(--pass);
	}
	.st--attempted {
		color: var(--warn);
	}
	@media (prefers-reduced-motion: reduce) {
		.steps li,
		.node svg,
		.node--next {
			animation: none;
		}
	}
</style>
