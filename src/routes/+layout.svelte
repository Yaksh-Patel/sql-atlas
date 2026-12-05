<script lang="ts">
	import '@fontsource-variable/space-grotesk';
	import '@fontsource-variable/ibm-plex-sans';
	import '@fontsource-variable/ibm-plex-sans/wght-italic.css';
	import '@fontsource-variable/jetbrains-mono';
	import '#lib/styles/tokens.css';
	import '#lib/styles/base.css';

	import { onMount } from 'svelte';
	import favicon from '#lib/assets/favicon.svg';
	import SiteFooter from '#lib/components/SiteFooter.svelte';
	import SiteHeader from '#lib/components/SiteHeader.svelte';
	import { theme } from '#lib/theme.svelte.js';
	import type { LayoutProps } from './$types';

	let { children }: LayoutProps = $props();

	onMount(() => theme.init());
</script>

<svelte:head>
	<link rel="icon" type="image/svg+xml" href={favicon} />
</svelte:head>

<a class="skip" href="#main">Skip to content</a>
<div class="shell">
	<SiteHeader />
	<main id="main">
		{@render children()}
	</main>
	<SiteFooter />
</div>

<style>
	/* Footer sits at the bottom on short pages. The workspace (chunk 5) will opt out of the
	   footer and take the full height below the header. */
	.shell {
		min-height: 100vh;
		display: grid;
		grid-template-rows: auto 1fr auto;
	}
	.skip {
		position: absolute;
		left: 12px;
		top: -48px;
		z-index: 100;
		padding: 8px 14px;
		border-radius: var(--radius-sm);
		background: var(--accent);
		color: var(--on-accent);
		font-weight: 500;
		transition: top 0.18s var(--ease);
	}
	.skip:focus {
		top: 12px;
		color: var(--on-accent);
	}
</style>
