<script lang="ts">
	import { resolve } from '$app/paths';
	import AtlasSeries from './AtlasSeries.svelte';

	const repo = 'https://github.com/Yaksh-Patel/sql-atlas';
</script>

<footer class="site-footer">
	<AtlasSeries />
	<div class="inner">
		<span>SQL Atlas · code MIT · problems CC BY 4.0</span>
		<span>
			<a href={`${resolve('/about')}/`}>About</a> ·
			<a href="{repo}/issues" target="_blank" rel="noopener">Feedback</a> ·
			<a href={repo} target="_blank" rel="noopener">GitHub</a> ·
			<a href="https://yaksh-patel.github.io/" target="_blank" rel="noopener">Yaksh Patel</a>
		</span>
	</div>
</footer>

<style>
	.site-footer {
		border-top: 1px solid var(--border-soft);
		padding: 30px 0;
	}
	.inner {
		max-width: var(--wide);
		margin: 0 auto;
		padding: 0 28px;
		display: flex;
		flex-wrap: wrap;
		justify-content: space-between;
		gap: 12px;
		font-family: var(--font-mono);
		font-size: 0.72rem;
		letter-spacing: 0.04em;
		color: var(--text-muted);
	}
	a {
		color: var(--text-muted);
	}
	a:hover {
		color: var(--accent);
	}
</style>
