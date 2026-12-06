<script lang="ts">
	import '@fontsource-variable/space-grotesk';
	import '@fontsource-variable/ibm-plex-sans';
	import '@fontsource-variable/ibm-plex-sans/wght-italic.css';
	import '@fontsource-variable/jetbrains-mono';
	import '#lib/styles/tokens.css';
	import '#lib/styles/base.css';
	import '#lib/styles/prose.css';
	// The Latin files every first screen uses, preloaded so text doesn't reflow when they arrive
	// (the statement's tables shifted by 0.09 CLS before). Vite gives them the same hashed URL as
	// the @font-face rules above, so nothing downloads twice.
	import displayFont from '@fontsource-variable/space-grotesk/files/space-grotesk-latin-wght-normal.woff2?url';
	import bodyFont from '@fontsource-variable/ibm-plex-sans/files/ibm-plex-sans-latin-wght-normal.woff2?url';
	import monoFont from '@fontsource-variable/jetbrains-mono/files/jetbrains-mono-latin-wght-normal.woff2?url';

	import { onMount } from 'svelte';
	import { page } from '$app/state';
	import favicon from '#lib/assets/favicon.svg';
	import SiteFooter from '#lib/components/SiteFooter.svelte';
	import SiteHeader from '#lib/components/SiteHeader.svelte';
	import { theme } from '#lib/theme.svelte.js';
	import type { LayoutProps } from './$types';

	let { children }: LayoutProps = $props();

	onMount(() => theme.init());

	// The skip link focuses <main>, so the next Tab starts inside it. main is focusable only for
	// that moment: a permanent tabindex would make every click on plain text focus main (and
	// close popovers that close when focus leaves them).
	function skipToMain(e: MouseEvent) {
		const main = document.getElementById('main');
		if (!main) return;
		e.preventDefault();
		main.tabIndex = -1;
		main.addEventListener('blur', () => main.removeAttribute('tabindex'), { once: true });
		main.focus();
	}

	// The problem workspace fills the window below the header, with no footer.
	const workspace = $derived(page.route.id === '/problems/[slug]');
</script>

<svelte:head>
	<link rel="icon" type="image/svg+xml" href={favicon} />
	{#each [bodyFont, displayFont, monoFont] as href (href)}
		<link rel="preload" as="font" type="font/woff2" crossorigin="anonymous" {href} />
	{/each}
</svelte:head>

<a class="skip" href="#main" onclick={skipToMain}>Skip to content</a>
<div class="shell" class:workspace>
	<SiteHeader />
	<main id="main">
		{@render children()}
	</main>
	{#if !workspace}<SiteFooter />{/if}
</div>

<style>
	/* Footer sits at the bottom on short pages. The workspace has no footer and sizes itself to
	   the window below the header. */
	.shell {
		min-height: 100vh;
		display: grid;
		grid-template-rows: auto 1fr auto;
	}
	.shell.workspace {
		height: 100vh;
		min-height: 560px;
		grid-template-rows: auto minmax(0, 1fr);
	}
	.shell.workspace main {
		min-height: 0;
	}
	/* Focused by the skip link only, never by Tab or a click: the page itself needs no ring. */
	main:focus {
		outline: none;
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
