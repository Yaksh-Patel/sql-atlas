<script lang="ts">
	import { resolve } from '$app/paths';
	import type { PageProps } from './$types';

	// Placeholder until chunk 5 builds the workspace.
	let { data }: PageProps = $props();
	const m = $derived(data.meta);
</script>

<svelte:head>
	<title>{m.title} · SQL Atlas</title>
</svelte:head>

<section class="wrap wrap--read soon">
	<span class="kicker">Problem {String(m.id).padStart(4, '0')}</span>
	<h1>{m.title}</h1>
	<p>
		<span class="pill pill--{m.difficulty}">{m.difficulty}</span>
	</p>
	<p class="note">The editor for this problem is being built.</p>
	<a class="btn" href={`${resolve('/problems')}/`}>Back to problems</a>
</section>

<style>
	.soon {
		padding-top: 96px;
		padding-bottom: 96px;
	}
	h1 {
		margin: 12px 0 14px;
		font-size: 2.2rem;
	}
	.pill {
		text-transform: capitalize;
	}
	.note {
		margin: 18px 0 28px;
		color: var(--text-muted);
	}
</style>
