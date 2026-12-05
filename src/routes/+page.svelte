<script lang="ts">
	import { resolve } from '$app/paths';
	// Placeholder home for the shell. The real home (progress summary, categories, featured
	// problems) is chunk 9.
</script>

<svelte:head>
	<title>SQL Atlas · Practise SQL in your browser</title>
	<meta
		name="description"
		content="Free PostgreSQL practice problems, graded in your browser against strict hidden tests. No sign-up."
	/>
</svelte:head>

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

<style>
	.hero {
		position: relative;
		padding: 96px 0 88px;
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
</style>
