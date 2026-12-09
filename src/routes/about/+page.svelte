<script lang="ts">
	import PageMeta from '#lib/components/PageMeta.svelte';

	const repo = 'https://github.com/Yaksh-Patel/sql-atlas';
</script>

<PageMeta
	title="About · SQL Atlas"
	description="What SQL Atlas is, how answers are graded, where your progress is kept, and credits."
/>

<article class="wrap wrap--read about">
	<span class="kicker">About</span>
	<h1>A free place to practise SQL</h1>
	<p class="lede">
		SQL Atlas is a set of interview-style SQL problems you solve in your browser. Every problem is
		open, with hints and a written solution, and there is nothing to sign up for.
	</p>

	<h2 id="grading">How grading works</h2>
	<ul>
		<li>
			Your query runs on a real PostgreSQL engine (<a
				href="https://github.com/electric-sql/pglite"
				target="_blank"
				rel="noopener">PGlite</a
			>, Postgres compiled to WebAssembly) inside your browser. Nothing is sent to a server.
		</li>
		<li>
			<strong>Run</strong> checks your query on the sample data shown with the problem.
			<strong>Submit</strong> checks it on several hidden datasets built to catch common mistakes:
			NULLs, ties, duplicates, empty groups and date boundaries.
		</li>
		<li>
			Your output must match the expected rows and values. Row order matters only when the
			question asks for one. Numbers compare by value (<code>2</code> equals <code>2.0</code>),
			with a small tolerance for floating-point results.
		</li>
		<li>
			Each test has a 3-second limit. On Submit, a query that runs longer is run once more with
			up to 20 seconds: if its output is then right, the verdict is <em>Correct, but too slow</em>
			(not solved, but you know the logic is right); otherwise it is a timeout.
		</li>
	</ul>

	<h2>Your progress</h2>
	<p>
		Progress is saved in this browser only. Clearing site data, using a private window, or (on
		Safari) not visiting for a week can erase it. Export a copy from the Progress page to keep it
		safe. Signing in to carry progress between devices may come later; it will stay optional.
	</p>

	<h2>Desktop browsers</h2>
	<p>
		The editor sits beside the question and the engine needs a fair amount of memory, so SQL
		Atlas is built for desktop Chrome, Edge, Firefox and Safari, in a window at least 1024 pixels
		wide.
	</p>

	<h2>Credits</h2>
	<p>
		Problems and datasets are original. Built with
		<a href="https://svelte.dev/" target="_blank" rel="noopener">SvelteKit</a>,
		<a href="https://github.com/electric-sql/pglite" target="_blank" rel="noopener">PGlite</a>
		and <a href="https://codemirror.net/" target="_blank" rel="noopener">CodeMirror</a>. Code is
		MIT licensed; problems are <a
			href="https://creativecommons.org/licenses/by/4.0/"
			target="_blank"
			rel="noopener">CC BY 4.0</a
		>. Made by <a href="https://yaksh-patel.github.io/" target="_blank" rel="noopener"
			>Yaksh Patel</a
		>.
	</p>

	<h2>Feedback</h2>
	<p>
		Found a wrong answer, a confusing question or a bug, or have an idea for a problem? <a
			href="{repo}/issues/new/choose"
			target="_blank"
			rel="noopener">Open an issue on GitHub</a
		>. Problems are plain Markdown and SQL files, and new ones are welcome as pull requests.
	</p>
</article>

<style>
	.about {
		padding-top: 72px;
		padding-bottom: 88px;
	}
	h1 {
		margin: 12px 0 16px;
		font-size: 2.5rem;
	}
	.lede {
		font-size: 1.1rem;
		color: var(--text-muted);
	}
	h2 {
		margin: 44px 0 12px;
		font-size: 1.35rem;
		scroll-margin-top: calc(var(--header-h) + 16px);
	}
	p,
	li {
		max-width: var(--measure);
	}
	ul {
		display: grid;
		gap: 10px;
		padding-left: 1.2em;
	}
	li::marker {
		color: var(--accent);
	}
</style>
