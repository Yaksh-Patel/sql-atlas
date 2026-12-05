<script lang="ts">
	import { resolve } from '$app/paths';
	// Stand-in for pages that later chunks build, so the nav works and the prerender crawl passes.
	let { title, kicker, text }: { title: string; kicker: string; text: string } = $props();
</script>

<svelte:head>
	<title>{title} · SQL Atlas</title>
</svelte:head>

<section class="wrap wrap--read soon">
	<span class="kicker">{kicker}</span>
	<h1>{title}</h1>
	<p>{text}</p>
	<a class="btn" href={resolve('/')}>Back home</a>
</section>

<style>
	.soon {
		padding-top: 96px;
		padding-bottom: 96px;
	}
	h1 {
		margin: 12px 0 14px;
		font-size: 2.4rem;
	}
	p {
		color: var(--text-muted);
		margin-bottom: 28px;
		max-width: var(--measure);
	}
</style>
