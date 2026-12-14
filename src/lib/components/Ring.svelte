<script lang="ts">
	import type { Snippet } from 'svelte';

	// A progress ring: `value` of `total`, drawn in `color` (a CSS colour, e.g. var(--easy)).
	// `children` replaces the centre's "value/total" (the home page puts a percentage there);
	// `caption: false` keeps the label for screen readers only. `dashed` draws the empty track as
	// dashes (home's first visit, chunk 21b): a ring waiting to be started. `size` is pixels or any
	// CSS length (the progress page sizes its rings to their card with container units, chunk 21d).
	let {
		value,
		total,
		color = 'var(--accent)',
		size = 92,
		label,
		caption = true,
		dashed = false,
		children
	}: {
		value: number;
		total: number;
		color?: string;
		size?: number | string;
		label: string;
		caption?: boolean;
		dashed?: boolean;
		children?: Snippet;
	} = $props();

	const R = 40;
	const C = 2 * Math.PI * R;
	const frac = $derived(total ? Math.min(1, value / total) : 0);
</script>

<figure class="ring" class:dashed style:--size={typeof size === 'number' ? `${size}px` : size} style:--c={color}>
	<div class="dial">
		<svg viewBox="0 0 100 100" role="img" aria-label="{label}: {value} of {total} solved">
			<circle class="track" cx="50" cy="50" r={R} />
			<circle
				class="arc"
				cx="50"
				cy="50"
				r={R}
				stroke-dasharray={C}
				stroke-dashoffset={C * (1 - frac)}
			/>
		</svg>
		<span class="mid" aria-hidden="true"
			>{#if children}{@render children()}{:else}<b>{value}</b><span>/{total}</span>{/if}</span
		>
	</div>
	<figcaption class:visually-hidden={!caption}>{label}</figcaption>
</figure>

<style>
	.ring {
		position: relative;
		display: grid;
		justify-items: center;
		gap: 8px;
		margin: 0;
	}
	svg {
		display: block;
		width: 100%;
		height: 100%;
		transform: rotate(-90deg);
	}
	circle {
		fill: none;
		stroke-width: 8;
	}
	.track {
		stroke: var(--bg-alt);
	}
	/* Nothing solved yet: dashes march into place once, in a stronger grey than the track. */
	.dashed .track {
		stroke: color-mix(in srgb, var(--text-faint) 45%, transparent);
		stroke-width: 4;
		stroke-dasharray: 6.1 4.37;
		animation: dash-in 0.9s var(--ease) both;
	}
	@keyframes dash-in {
		from {
			opacity: 0;
			stroke-dashoffset: 31;
		}
	}
	.arc {
		stroke: var(--c);
		stroke-linecap: round;
		transition: stroke-dashoffset 0.9s var(--ease);
	}
	.dial {
		position: relative;
		width: var(--size);
		height: var(--size);
	}
	.mid {
		position: absolute;
		inset: 0;
		display: flex;
		align-items: center;
		justify-content: center;
		font-family: var(--font-display);
		font-size: 0.85rem;
		color: var(--text-muted);
	}
	.mid b {
		font-size: 1.35rem;
		font-weight: 600;
		color: var(--text);
	}
	figcaption {
		font-size: 0.84rem;
		font-weight: 500;
		color: var(--c);
	}
	@media (prefers-reduced-motion: reduce) {
		.arc {
			transition: none;
		}
		.dashed .track {
			animation: none;
		}
	}
</style>
