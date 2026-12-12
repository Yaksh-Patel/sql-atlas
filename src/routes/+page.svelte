<script lang="ts">
	import { onMount } from 'svelte';
	import { fade } from 'svelte/transition';
	import { resolve } from '$app/paths';
	import { ms } from '#lib/motion.js';
	import { progress, type ProblemProgress } from '#lib/progress/index.js';
	import { byCategory, byDifficulty, nextUp, overall, timeAgo } from '#lib/stats.js';
	import PageMeta from '#lib/components/PageMeta.svelte';
	import Ring from '#lib/components/Ring.svelte';
	import { planSteps, planTally } from '#lib/plans.js';
	import type { PageProps } from './$types';

	let { data }: PageProps = $props();
	const index = $derived(data.index);
	const problems = $derived(index.problems);

	// Progress is read after mount: the prerendered page shows a first-visit view.
	let prog = $state.raw<Record<string, ProblemProgress>>({});
	let mounted = $state(false);
	onMount(() => {
		prog = progress.all();
		mounted = true;
		return progress.subscribe(() => (prog = progress.all()));
	});

	const total = $derived(overall(problems, prog));
	const solved = $derived(mounted ? total.solved : 0);
	const levels = $derived(byDifficulty(problems, index.difficulties, prog));
	const cats = $derived(byCategory(problems, index.categories, prog));
	const next = $derived(nextUp(problems, prog));
	const plans = $derived(index.plans.map((plan) => ({ plan, tally: planTally(planSteps(plan, problems), prog) })));
	const started = $derived(mounted && total.solved + total.attempted > 0);
	// Rounded down, so the ring never reads 100 % with a problem still open.
	const overallPct = $derived(total.total ? Math.floor((solved / total.total) * 100) : 0);

	const num = (id: number) => String(id).padStart(4, '0');
	const problemHref = (slug: string) => `${resolve('/problems/[slug]', { slug })}/`;
	const listHref = (query = '') => `${resolve('/problems')}/${query ? `?${query}` : ''}`;
	const pct = (a: number, b: number) => (b ? Math.round((a / b) * 100) : 0);
	/** The Study plans tile's mini rings: circumference at r = 6. */
	const MINI_C = 2 * Math.PI * 6;
</script>

<PageMeta
	title="SQL Atlas · Practise SQL in your browser"
	description="Free PostgreSQL practice problems, graded in your browser against strict hidden tests. No sign-up."
/>

<section class="wrap top">
	<h1>Practise PostgreSQL in your browser</h1>
	<a class="btn btn--primary" href={listHref()}>Browse problems</a>
</section>

<section class="wrap tiles" aria-labelledby="you-h">
	<h2 id="you-h" class="visually-hidden">Where you are</h2>

	<div class="tile card next">
		{#if next.kind === 'continue'}
			<span class="kicker">Pick up where you left off</span>
			<a class="next-link" href={problemHref(next.problem.slug)} data-next="continue">
				<span class="num">{num(next.problem.id)}</span>
				<span class="next-title">{next.problem.title}</span>
			</a>
			<p class="meta">
				<span class="pill pill--{next.problem.difficulty}">{next.problem.difficulty}</span>
				Last tried {timeAgo(next.at)}
			</p>
			<a class="btn btn--primary go-btn" href={problemHref(next.problem.slug)}>Continue</a>
		{:else if next.kind === 'start'}
			<span class="kicker">{started ? 'Up next' : 'Start with'}</span>
			<a class="next-link" href={problemHref(next.problem.slug)} data-next="start">
				<span class="num">{num(next.problem.id)}</span>
				<span class="next-title">{next.problem.title}</span>
			</a>
			<p class="meta">
				<span class="pill pill--{next.problem.difficulty}">{next.problem.difficulty}</span>
				{next.problem.testCount} hidden tests
			</p>
			<a class="btn btn--primary go-btn" href={problemHref(next.problem.slug)}>Start solving</a>
		{:else}
			<span class="kicker">All done</span>
			<p class="next-title" data-next="done">Every problem solved</p>
			<p class="meta"><a href={`${resolve('/progress')}/`}>Back up your progress</a></p>
		{/if}
	</div>

	<a class="tile card stats" href={`${resolve('/progress')}/`}>
		<span class="tile-top">
			<span class="kicker">Your progress</span>
			<span class="go" aria-hidden="true">→</span>
		</span>
		<div class="overall">
			<Ring
				value={solved}
				total={total.total}
				label="All problems"
				size={84}
				caption={false}
				dashed={mounted && solved === 0}
			>
				<span class="ring-pct" data-home-pct>{overallPct}%</span>
			</Ring>
			<div class="solved" data-home-solved>
				<span class="count"><span class="big">{solved}</span> <span class="of">/ {total.total} solved</span></span>
				{#if started && total.attempted}
					<span class="att" in:fade={{ duration: ms(160) }}>{total.attempted} attempted</span>
				{/if}
				{#if mounted && solved === 0}
					<span class="att first" data-home-first in:fade={{ duration: ms(200), delay: ms(150) }}
						>Solve one to start the ring</span
					>
				{/if}
			</div>
		</div>
		<div class="levels-bars">
			{#each levels as d (d.slug)}
				<span class="lv-row">
					<span class="lv lv--{d.slug}">{d.label}</span>
					<span class="track" aria-hidden="true"
						><span class="fill fill--{d.slug}" style:width="{mounted ? pct(d.solved, d.total) : 0}%"></span></span
					>
					<span class="n">{mounted ? d.solved : 0}/{d.total}</span>
				</span>
			{/each}
		</div>
	</a>

	<a class="tile card plans" data-home-plans href={`${resolve('/plans')}/`}>
		<span class="tile-top">
			<span class="plans-title">Study plans</span>
			<span class="go" aria-hidden="true">→</span>
		</span>
		<span class="meta plan-count">{plans.length} {plans.length === 1 ? 'plan' : 'plans'}</span>
		<span class="plan-rows">
			{#each plans as c, i (c.plan.slug)}
				{@const done = mounted && c.tally.total > 0 && c.tally.solved === c.tally.total}
				<span class="plan-row" data-plan-row={c.plan.slug} data-solved="{mounted ? c.tally.solved : 0}/{c.tally.total}">
					<!-- A 16 px ring per plan (chunk 21b): how far along, at a glance. The numbers carry the meaning. -->
					<svg class="mini" class:done viewBox="0 0 16 16" aria-hidden="true" style:--i={i}>
						<circle class="mini-track" cx="8" cy="8" r="6" />
						<circle
							class="mini-arc"
							cx="8"
							cy="8"
							r="6"
							stroke-dasharray={MINI_C}
							stroke-dashoffset={MINI_C * (1 - (mounted && c.tally.total ? c.tally.solved / c.tally.total : 0))}
						/>
						{#if done}
							<g class="mini-done">
								<circle cx="8" cy="8" r="7.25" />
								<path d="M5 8.2 7.1 10.2 11 6" />
							</g>
						{/if}
					</svg>
					<span class="plan-name">{c.plan.title}</span>
					<span class="n">{mounted ? c.tally.solved : 0}/{c.tally.total}</span>
				</span>
			{/each}
		</span>
	</a>
</section>

<section class="wrap block" aria-labelledby="cat-h">
	<h2 id="cat-h">Practise by topic</h2>
	<ul class="cats">
		{#each cats as c (c.slug)}
			<li>
				<a class="cat card" href={listHref(`cat=${c.slug}`)}>
					<span class="cat-label">{c.label}</span>
					<span class="cat-n">{mounted ? c.solved : 0}/{c.total}</span>
					<span class="cat-track" aria-hidden="true"
						><span style:width="{mounted ? pct(c.solved, c.total) : 0}%"></span></span
					>
				</a>
			</li>
		{/each}
	</ul>
</section>

<style>
	/* ---- Top line: a small title and the one call to action ---- */
	.top {
		display: flex;
		align-items: center;
		justify-content: space-between;
		gap: 24px;
		padding-top: 44px;
		padding-bottom: 22px;
	}
	h1 {
		margin: 0;
		font-size: 1.6rem;
		letter-spacing: -0.015em;
	}

	/* ---- Three equal tiles ---- */
	.tiles {
		display: grid;
		grid-template-columns: repeat(3, minmax(0, 1fr));
		gap: 18px;
	}
	.card {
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
	/* Tiles and topic cards lift on hover (DESIGN.md → Motion); a press settles them back. */
	a.card:hover {
		border-color: var(--accent-line);
		color: var(--text);
		transform: translateY(var(--lift));
		box-shadow: var(--lift-shadow);
	}
	a.card:active {
		transform: translateY(0);
		transition-duration: 60ms;
	}
	.tile {
		display: flex;
		flex-direction: column;
		gap: 14px;
		min-height: 232px;
		padding: 22px 24px;
	}
	.tile-top {
		display: flex;
		justify-content: space-between;
	}
	.go {
		color: var(--text-faint);
		transition:
			color var(--dur-feedback) var(--ease),
			transform var(--dur-feedback) var(--ease);
	}
	a.tile:hover .go {
		color: var(--accent);
		transform: translateX(3px);
	}

	/* Continue / Start: the page's hero tile, with a faint accent glow behind it. */
	.tiles {
		isolation: isolate;
	}
	.next {
		position: relative;
		border-color: var(--accent-line);
		background: linear-gradient(135deg, var(--accent-soft), var(--surface) 70%);
	}
	.next::before {
		content: '';
		position: absolute;
		inset: -48px -56px;
		z-index: -1;
		border-radius: 50%;
		background: radial-gradient(closest-side, var(--hero-glow), transparent);
		pointer-events: none;
	}
	.num {
		font-family: var(--font-mono);
		font-size: 0.78em;
		font-weight: 500;
		color: var(--text-muted);
	}
	.next-link {
		display: flex;
		align-items: baseline;
		gap: 10px;
		color: var(--text);
	}
	.next-link:hover .next-title {
		color: var(--accent);
	}
	.next-title {
		margin: 0;
		font-family: var(--font-display);
		font-size: 1.35rem;
		font-weight: 600;
		letter-spacing: -0.01em;
		line-height: 1.25;
		transition: color 0.18s var(--ease);
	}
	.meta {
		display: flex;
		align-items: center;
		gap: 10px;
		margin: 0;
		font-size: 0.86rem;
		color: var(--text-muted);
		white-space: nowrap;
	}
	.pill {
		text-transform: capitalize;
	}
	.go-btn {
		align-self: flex-start;
		margin-top: auto;
	}

	/* Your progress */
	.overall {
		display: flex;
		align-items: center;
		gap: 18px;
	}
	.ring-pct {
		font-size: 1.25rem;
		font-weight: 600;
		color: var(--text);
	}
	.solved {
		display: grid;
		gap: 4px;
		color: var(--text-muted);
	}
	.count {
		white-space: nowrap;
	}
	.big {
		font-family: var(--font-display);
		font-size: 2.1rem;
		font-weight: 600;
		line-height: 1;
		color: var(--text);
	}
	.att {
		font-size: 0.84rem;
	}
	.att.first {
		line-height: 1.35;
		text-wrap: balance;
	}
	.levels-bars {
		display: grid;
		gap: 7px;
		margin-top: auto;
	}
	.lv-row {
		display: grid;
		grid-template-columns: 58px minmax(0, 1fr) 44px;
		align-items: center;
		gap: 10px;
		font-size: 0.8rem;
	}
	.lv--easy {
		color: var(--easy);
	}
	.lv--medium {
		color: var(--medium);
	}
	.lv--hard {
		color: var(--hard);
	}
	.track,
	.cat-track {
		display: block;
		height: 6px;
		border-radius: 999px;
		background: var(--bg-alt);
		overflow: hidden;
	}
	.fill,
	.cat-track span {
		display: block;
		height: 100%;
		border-radius: inherit;
		transition: width 0.6s var(--ease);
	}
	.fill--easy {
		background: var(--easy);
	}
	.fill--medium {
		background: var(--medium);
	}
	.fill--hard {
		background: var(--hard);
	}
	.n,
	.cat-n {
		font-family: var(--font-mono);
		font-size: 0.74rem;
		font-variant-numeric: tabular-nums;
		color: var(--text-muted);
		text-align: right;
	}

	/* Study plans: the title in the same face and size as the Continue tile's problem title, then
	   each plan's name with solved / total, laid out like the progress tile's level rows. */
	.plans-title {
		font-family: var(--font-display);
		font-size: 1.35rem;
		font-weight: 600;
		line-height: 1.25;
		color: var(--text);
	}
	.plans .tile-top {
		align-items: baseline;
	}
	.plan-count {
		margin-top: 2px;
	}
	.plan-rows {
		display: grid;
		gap: 7px;
		margin-top: auto;
	}
	.plan-row {
		display: flex;
		align-items: center;
		gap: 10px;
		font-size: 0.86rem;
		color: var(--text);
	}
	.plan-name {
		flex: 1;
		min-width: 0;
		overflow: hidden;
		white-space: nowrap;
		text-overflow: ellipsis;
	}
	/* Mini rings: one accent stroke on a --border track, drawn in one after another; a finished
	   plan pops a filled ✓ disc. */
	.mini {
		flex: none;
		width: 16px;
		height: 16px;
		overflow: visible;
	}
	.mini circle {
		fill: none;
		stroke-width: 2.5;
	}
	.mini-track {
		stroke: var(--border);
	}
	.mini-arc {
		stroke: var(--accent);
		stroke-linecap: round;
		transform: rotate(-90deg);
		transform-origin: 8px 8px;
		transition: stroke-dashoffset 0.6s var(--ease);
		transition-delay: calc(var(--i) * 60ms);
	}
	.mini-done {
		transform-origin: 8px 8px;
		animation: mini-pop 320ms var(--ease-spring) backwards;
		animation-delay: calc(var(--i) * 60ms + 450ms);
	}
	.mini .mini-done circle {
		fill: var(--accent);
		stroke: none;
	}
	.mini-done path {
		fill: none;
		stroke: var(--on-accent);
		stroke-width: 1.8;
		stroke-linecap: round;
		stroke-linejoin: round;
	}
	@keyframes mini-pop {
		from {
			opacity: 0;
			transform: scale(0.4);
		}
	}

	/* ---- Practise by topic: compact chips ---- */
	.block {
		margin: 48px auto 96px;
	}
	.block h2 {
		margin-bottom: 14px;
		font-size: 1.2rem;
	}
	.cats {
		display: grid;
		grid-template-columns: repeat(auto-fill, minmax(190px, 1fr));
		gap: 10px;
		list-style: none;
		padding: 0;
		margin: 0;
	}
	.cat {
		display: grid;
		grid-template-columns: minmax(0, 1fr) auto;
		align-items: baseline;
		row-gap: 8px;
		column-gap: 10px;
		height: 100%;
		padding: 11px 14px;
	}
	.cat-label {
		overflow: hidden;
		font-size: 0.9rem;
		font-weight: 500;
		text-overflow: ellipsis;
		white-space: nowrap;
	}
	.cat-track {
		grid-column: 1 / -1;
		height: 3px;
	}
	.cat-track span {
		background: var(--accent);
	}
</style>
