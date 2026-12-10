<script lang="ts">
	import { onMount } from 'svelte';
	import { fade } from 'svelte/transition';
	import { resolve } from '$app/paths';
	import { ms } from '#lib/motion.js';
	import { progress, type ProblemProgress } from '#lib/progress/index.js';
	import { byCategory, byDifficulty, featured, nextUp, overall, timeAgo } from '#lib/stats.js';
	import PageMeta from '#lib/components/PageMeta.svelte';
	import PlanCard from '#lib/components/PlanCard.svelte';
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
	const levels = $derived(byDifficulty(problems, index.difficulties, prog));
	const cats = $derived(byCategory(problems, index.categories, prog));
	const next = $derived(nextUp(problems, prog));
	const picks = $derived(featured(problems, index.difficulties));
	const plans = $derived(index.plans.map((plan) => ({ plan, tally: planTally(planSteps(plan, problems), prog) })));
	const started = $derived(mounted && total.solved + total.attempted > 0);

	const num = (id: number) => String(id).padStart(4, '0');
	const problemHref = (slug: string) => `${resolve('/problems/[slug]', { slug })}/`;
	const listHref = (query = '') => `${resolve('/problems')}/${query ? `?${query}` : ''}`;
	const catLabel = $derived(new Map(index.categories.map((c) => [c.slug, c.label])));
	const pct = (a: number, b: number) => (b ? Math.round((a / b) * 100) : 0);
</script>

<PageMeta
	title="SQL Atlas · Practise SQL in your browser"
	description="Free PostgreSQL practice problems, graded in your browser against strict hidden tests. No sign-up."
/>

<section class="hero">
	<div class="wrap inner">
		<div class="copy">
			<span class="kicker rise" style="--i: 0">PostgreSQL practice</span>
			<h1 class="rise" style="--i: 1">Write SQL. Find out if it's <em>actually</em> right.</h1>
			<p class="lede rise" style="--i: 2">
				Interview-style problems on realistic data, graded against hidden test datasets full of
				NULLs, ties and edge cases. It all runs in your browser. No sign-up.
			</p>
			<div class="actions rise" style="--i: 3">
				<a class="btn btn--primary" href={`${resolve('/problems')}/`}>Browse problems</a>
				<a class="btn" href={`${resolve('/about')}/#grading`}>How grading works</a>
			</div>
		</div>

		<figure class="demo rise" style="--i: 2" aria-label="Example: a query and its verdict">
			<pre class="sql"><code
					><span class="k">SELECT</span> category,
       <span class="f">count</span><span class="p">(*)</span> <span class="k">AS</span> orders
<span class="k">FROM</span> orders
<span class="k">WHERE</span> status <span class="o">=</span> <span class="s">'delivered'</span>
<span class="k">GROUP BY</span> category
<span class="k">ORDER BY</span> orders <span class="k">DESC</span><span class="p">;</span> <span
						class="c">-- ties?</span
					></code
				></pre>
			<div class="verdict">
				<span class="pill pill--pass">Accepted</span>
				<span class="tests">
					{#each [0, 1, 2, 3, 4] as i (i)}
						<span class="tick" style="--t: {i}" aria-hidden="true"></span>
					{/each}
					5 / 5 tests
				</span>
			</div>
			<div class="levels" aria-hidden="true">
				<span class="pill pill--easy">Easy</span>
				<span class="pill pill--medium">Medium</span>
				<span class="pill pill--hard">Hard</span>
			</div>
		</figure>
	</div>
</section>

<section class="wrap you" aria-labelledby="you-h">
	<h2 id="you-h" class="visually-hidden">Your progress</h2>
	<div class="next card">
		{#if next.kind === 'continue'}
			<span class="kicker">Pick up where you left off</span>
			<a class="next-link" href={problemHref(next.problem.slug)} data-next="continue">
				<span class="num">{num(next.problem.id)}</span>
				<span class="next-title">{next.problem.title}</span>
			</a>
			<p class="meta">
				<span class="pill pill--{next.problem.difficulty}">{next.problem.difficulty}</span>
				Last worked on {timeAgo(next.at)}
			</p>
			<a class="btn btn--primary go-btn" href={problemHref(next.problem.slug)}>Continue</a>
		{:else if next.kind === 'start'}
			<span class="kicker">{started ? 'Up next' : 'New here? Start with'}</span>
			<a class="next-link" href={problemHref(next.problem.slug)} data-next="start">
				<span class="num">{num(next.problem.id)}</span>
				<span class="next-title">{next.problem.title}</span>
			</a>
			<p class="meta">
				<span class="pill pill--{next.problem.difficulty}">{next.problem.difficulty}</span>
				{next.problem.testCount} tests · no sign-up, progress stays in this browser
			</p>
			<a class="btn btn--primary go-btn" href={problemHref(next.problem.slug)}>Start solving</a>
		{:else}
			<span class="kicker">All done</span>
			<p class="next-title" data-next="done">You've solved every problem. More are on the way.</p>
			<p class="meta"><a href={`${resolve('/progress')}/`}>Back up your progress</a> to keep it safe.</p>
		{/if}
	</div>

	<a class="stats card" href={`${resolve('/progress')}/`}>
		<div class="stats-top">
			<span class="kicker">Your progress</span>
			<span class="go" aria-hidden="true">→</span>
		</div>
		<p class="solved" data-home-solved>
			<span class="big">{mounted ? total.solved : 0}</span>
			<span class="of">/ {total.total} solved</span>
			{#if started && total.attempted}
				<span class="att" in:fade={{ duration: ms(160) }}>· {total.attempted} attempted</span>
			{/if}
		</p>
		<ul class="levels-bars">
			{#each levels as d (d.slug)}
				<li>
					<span class="lv lv--{d.slug}">{d.label}</span>
					<span class="track"><span class="fill fill--{d.slug}" style:width="{pct(d.solved, d.total)}%"></span></span>
					<span class="n">{d.solved}/{d.total}</span>
				</li>
			{/each}
		</ul>
	</a>
</section>

{#if plans.length}
	<section class="wrap block" aria-labelledby="plans-h">
		<div class="block-head">
			<h2 id="plans-h">Study plans</h2>
			<a href={`${resolve('/plans')}/`}>All study plans →</a>
		</div>
		<ul class="plan-band">
			{#each plans as c (c.plan.slug)}
				<li><PlanCard plan={c.plan} tally={c.tally} {mounted} compact /></li>
			{/each}
		</ul>
	</section>
{/if}

<section class="wrap block" aria-labelledby="feat-h">
	<div class="block-head">
		<h2 id="feat-h">Featured problems</h2>
		<a href={listHref()}>All {problems.length} problems →</a>
	</div>
	<ul class="feat">
		{#each picks as f (f.slug)}
			{@const st = mounted ? prog[f.slug]?.status : undefined}
			<li>
				<a class="feat-card card" href={problemHref(f.slug)}>
					<span class="feat-top">
						<span class="pill pill--{f.difficulty}">{f.difficulty}</span>
						{#if st}
							<span class="st st--{st}" in:fade={{ duration: ms(160) }}
								>{st === 'solved' ? '✓ Solved' : '◐ Attempted'}</span
							>
						{/if}
					</span>
					<span class="feat-title"><span class="num">{num(f.id)}</span> {f.title}</span>
					<span class="feat-cats">{f.categories.map((c) => catLabel.get(c) ?? c).join(' · ')}</span>
				</a>
			</li>
		{/each}
	</ul>
</section>

<section class="wrap block" aria-labelledby="cat-h">
	<div class="block-head">
		<h2 id="cat-h">Practise by topic</h2>
	</div>
	<ul class="cats">
		{#each cats as c (c.slug)}
			<li>
				<a class="cat card" href={listHref(`cat=${c.slug}`)}>
					<span class="cat-label">{c.label}</span>
					<span class="cat-n">
						{#if mounted && c.solved}
							<span class="cat-solved">{c.solved}/{c.total} solved</span>
						{:else}
							{c.total} {c.total === 1 ? 'problem' : 'problems'}
						{/if}
					</span>
					<span class="cat-track" aria-hidden="true"
						><span style:width="{mounted ? pct(c.solved, c.total) : 0}%"></span></span
					>
				</a>
			</li>
		{/each}
	</ul>
</section>

<style>
	.hero {
		position: relative;
		padding: 96px 0 72px;
		overflow: hidden;
	}
	/* Dot mesh, as on the personal site. */
	.hero::before {
		content: '';
		position: absolute;
		inset: -10% -10% 20% -10%;
		background-image: radial-gradient(var(--mesh) 1px, transparent 1px);
		background-size: 22px 22px;
		mask-image: radial-gradient(ellipse 70% 60% at 30% 25%, #000 20%, transparent 75%);
		pointer-events: none;
	}
	.inner {
		position: relative;
		display: grid;
		grid-template-columns: minmax(0, 1.15fr) minmax(0, 1fr);
		gap: 56px;
		align-items: center;
	}
	h1 {
		margin: 14px 0 18px;
		font-size: clamp(2.2rem, 4.2vw, 3.3rem);
		max-width: 15ch;
	}
	h1 em {
		font-style: normal;
		color: var(--accent);
	}
	.lede {
		max-width: 52ch;
		color: var(--text-muted);
		font-size: 1.08rem;
	}
	.actions {
		display: flex;
		gap: 12px;
		margin-top: 28px;
	}

	.demo {
		border: 1px solid var(--border);
		border-radius: var(--radius-lg);
		background: var(--surface);
		box-shadow: 0 18px 50px -24px var(--shadow);
		overflow: hidden;
	}
	.sql {
		margin: 0;
		padding: 20px 22px;
		background: var(--code-bg);
		border-bottom: 1px solid var(--border-soft);
		font-size: 0.84rem;
		line-height: 1.7;
		color: var(--text);
		overflow-x: auto;
	}
	.k {
		color: var(--syn-keyword);
		font-weight: 500;
	}
	.f {
		color: var(--syn-function);
	}
	.s {
		color: var(--syn-string);
	}
	.o {
		color: var(--syn-operator);
	}
	.p {
		color: var(--syn-punct);
	}
	.c {
		color: var(--syn-comment);
		font-style: italic;
	}
	.verdict,
	.levels {
		display: flex;
		align-items: center;
		gap: 12px;
		padding: 14px 22px;
	}
	.levels {
		gap: 8px;
		border-top: 1px solid var(--border-soft);
	}
	.tests {
		display: inline-flex;
		align-items: center;
		gap: 5px;
		font-family: var(--font-mono);
		font-size: 0.78rem;
		color: var(--text-muted);
	}
	.tick {
		width: 8px;
		height: 8px;
		border-radius: 2px;
		background: var(--pass);
		animation: tick 0.35s var(--ease) both;
		animation-delay: calc(700ms + var(--t) * 120ms);
	}
	.tests {
		margin-left: auto;
	}

	/* Staggered entrance; off under prefers-reduced-motion (base.css). */
	.rise {
		animation: rise 0.7s var(--ease) both;
		animation-delay: calc(var(--i) * 90ms);
	}
	@keyframes rise {
		from {
			opacity: 0;
			transform: translateY(14px);
		}
	}
	@keyframes tick {
		from {
			opacity: 0;
			transform: scale(0.3);
		}
	}

	/* ---- Below the hero ---- */
	.card {
		border: 1px solid var(--border);
		border-radius: var(--radius);
		background: var(--surface);
		color: var(--text);
		transition:
			border-color 0.18s var(--ease),
			transform 0.18s var(--ease),
			box-shadow 0.18s var(--ease);
	}
	a.card:hover {
		border-color: var(--accent-line);
		color: var(--text);
		transform: translateY(-2px);
		box-shadow: 0 12px 30px -20px var(--shadow);
	}
	.num {
		font-family: var(--font-mono);
		font-size: 0.78em;
		font-weight: 500;
		color: var(--text-muted);
	}
	.you {
		display: grid;
		grid-template-columns: minmax(0, 1.3fr) minmax(0, 1fr);
		gap: 18px;
		position: relative;
	}
	.next {
		display: grid;
		align-content: start;
		gap: 10px;
		padding: 22px 24px;
		border-color: var(--accent-line);
		background: linear-gradient(135deg, var(--accent-soft), var(--surface) 70%);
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
		font-size: 1.45rem;
		font-weight: 600;
		letter-spacing: -0.01em;
		transition: color 0.18s var(--ease);
	}
	.meta {
		display: flex;
		align-items: center;
		gap: 10px;
		margin: 0;
		font-size: 0.88rem;
		color: var(--text-muted);
	}
	.pill {
		text-transform: capitalize;
	}
	.go-btn {
		justify-self: start;
		margin-top: 6px;
	}
	.stats {
		display: grid;
		align-content: start;
		gap: 12px;
		padding: 20px 22px;
	}
	.stats-top {
		display: flex;
		justify-content: space-between;
	}
	.go {
		color: var(--text-faint);
		transition: transform 0.18s var(--ease);
	}
	.stats:hover .go {
		color: var(--accent);
		transform: translateX(3px);
	}
	.solved {
		display: flex;
		align-items: baseline;
		gap: 8px;
		margin: 0;
		color: var(--text-muted);
	}
	.big {
		font-family: var(--font-display);
		font-size: 2.1rem;
		font-weight: 600;
		line-height: 1;
		color: var(--text);
	}
	.att {
		font-size: 0.9rem;
	}
	.levels-bars {
		display: grid;
		gap: 7px;
		list-style: none;
		padding: 0;
		margin: 0;
	}
	.levels-bars li {
		display: grid;
		grid-template-columns: 62px minmax(0, 1fr) 44px;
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
	.n {
		font-family: var(--font-mono);
		font-size: 0.74rem;
		color: var(--text-muted);
		text-align: right;
	}
	.block {
		margin-top: 56px;
	}
	.block:last-child {
		margin-bottom: 96px;
	}
	.block-head {
		display: flex;
		align-items: baseline;
		justify-content: space-between;
		margin-bottom: 16px;
	}
	.block-head h2 {
		font-size: 1.45rem;
	}
	.block-head a {
		font-size: 0.9rem;
	}
	.plan-band {
		display: grid;
		grid-template-columns: repeat(auto-fill, minmax(200px, 1fr));
		gap: 12px;
		list-style: none;
		padding: 0;
		margin: 0;
	}
	.feat,
	.cats {
		display: grid;
		gap: 14px;
		list-style: none;
		padding: 0;
		margin: 0;
	}
	.feat {
		grid-template-columns: repeat(auto-fill, minmax(280px, 1fr));
	}
	.feat-card {
		display: grid;
		gap: 10px;
		height: 100%;
		padding: 18px 20px;
	}
	.feat-top {
		display: flex;
		align-items: center;
		justify-content: space-between;
	}
	.st {
		font-size: 0.78rem;
		font-weight: 600;
	}
	.st--solved {
		color: var(--pass);
	}
	.st--attempted {
		color: var(--warn);
	}
	.feat-title {
		font-family: var(--font-display);
		font-size: 1.08rem;
		font-weight: 600;
		letter-spacing: -0.01em;
	}
	.feat-cats {
		font-size: 0.82rem;
		color: var(--text-muted);
	}
	.cats {
		grid-template-columns: repeat(auto-fill, minmax(220px, 1fr));
		gap: 12px;
	}
	.cat {
		display: grid;
		gap: 8px;
		height: 100%;
		padding: 14px 16px;
	}
	.cat-label {
		font-weight: 500;
	}
	.cat-n {
		font-family: var(--font-mono);
		font-size: 0.74rem;
		color: var(--text-muted);
	}
	.cat-solved {
		color: var(--pass);
	}
	.cat-track {
		height: 4px;
	}
	.cat-track span {
		background: var(--accent);
	}
</style>
