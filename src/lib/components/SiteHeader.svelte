<script lang="ts">
	import { resolve } from '$app/paths';
	import { page } from '$app/state';
	import BrandMark from './BrandMark.svelte';
	import ThemeToggle from './ThemeToggle.svelte';

	const links = [
		{ route: '/problems', href: `${resolve('/problems')}/`, label: 'Problems' },
		{ route: '/plans', href: `${resolve('/plans')}/`, label: 'Study plans' },
		{ route: '/progress', href: `${resolve('/progress')}/`, label: 'Progress' },
		{ route: '/about', href: `${resolve('/about')}/`, label: 'About' }
	];

	let stuck = $state(false);
	// Compare route ids: resolve() gives relative hrefs while prerendering.
	const isActive = (route: string) => page.route.id?.startsWith(route) ?? false;
	// The workspace is full width, so its header is too.
	const full = $derived(page.route.id === '/problems/[slug]');
</script>

<svelte:window onscroll={() => (stuck = scrollY > 4)} />

<header class="site-header" class:stuck>
	<div class="inner" class:full>
		<a href={resolve('/')} class="brand" aria-label="SQL Atlas home">
			<span class="mark"><BrandMark /></span>
			<span class="name"><span class="sql">SQL</span> Atlas</span>
		</a>

		<nav aria-label="Primary">
			<ul>
				{#each links as link (link.href)}
					{@const active = isActive(link.route)}
					<li>
						<a href={link.href} class:active aria-current={active ? 'page' : undefined}
							>{link.label}</a
						>
					</li>
				{/each}
			</ul>
		</nav>

		<div class="controls">
			<ThemeToggle />
		</div>
	</div>
</header>

<style>
	.site-header {
		position: sticky;
		top: 0;
		z-index: 60;
		background: var(--header-bg);
		backdrop-filter: saturate(150%) blur(12px);
		border-bottom: 1px solid transparent;
		transition: border-color 0.25s var(--ease);
	}
	.site-header.stuck {
		border-bottom-color: var(--border-soft);
	}

	.inner {
		max-width: var(--wide);
		height: var(--header-h);
		margin: 0 auto;
		padding: 0 28px;
		display: flex;
		align-items: center;
		gap: 28px;
	}

	.inner.full {
		max-width: none;
		padding: 0 16px 0 20px;
	}

	.brand {
		display: inline-flex;
		align-items: center;
		gap: 11px;
		color: var(--text);
	}
	.brand:hover {
		color: var(--text);
	}

	/* Tile carries the colour; the glyph inherits currentColor (as on the personal site). */
	.mark {
		width: 34px;
		height: 34px;
		display: grid;
		place-items: center;
		border-radius: var(--radius);
		background: var(--mark-bg);
		color: var(--mark-fg);
		border: 1px solid var(--mark-border);
		flex-shrink: 0;
		transition:
			background 0.22s var(--ease),
			color 0.22s var(--ease),
			border-color 0.22s var(--ease),
			transform 0.22s var(--ease);
	}
	.mark :global(svg) {
		width: 22px;
		height: 22px;
	}
	.brand:hover .mark {
		background: var(--mark-hov-bg);
		color: var(--mark-hov-fg);
		border-color: var(--mark-hov-bg);
		transform: rotate(-4deg) scale(1.04);
	}

	.name {
		font-family: var(--font-mono);
		font-weight: 500;
		font-size: 1.05rem;
		letter-spacing: -0.01em;
	}
	.sql {
		color: var(--accent);
	}

	nav {
		margin-left: auto;
	}
	ul {
		display: flex;
		gap: 4px;
		list-style: none;
	}
	nav a {
		position: relative;
		display: block;
		padding: 7px 13px;
		font-size: 0.875rem;
		font-weight: 500;
		color: var(--text-muted);
		border-radius: var(--radius-sm);
		transition:
			color 0.18s var(--ease),
			background 0.18s var(--ease);
	}
	nav a:hover {
		color: var(--text);
		background: var(--bg-alt);
	}
	nav a::after {
		content: '';
		position: absolute;
		left: 13px;
		right: 13px;
		bottom: 1px;
		height: 2px;
		border-radius: 2px;
		background: var(--accent);
		transform: scaleX(0);
		transition: transform 0.3s var(--ease);
	}
	nav a.active {
		color: var(--text);
	}
	nav a.active::after {
		transform: scaleX(1);
	}

	.controls {
		display: flex;
		align-items: center;
		gap: 8px;
	}
</style>
