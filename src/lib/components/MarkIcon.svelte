<script lang="ts">
	// The bookmark star and the note mark (chunk 12i). Decorative: callers give the words.
	let { kind, filled = false }: { kind: 'star' | 'note'; filled?: boolean } = $props();
</script>

<svg class="mark mark--{kind}" class:filled viewBox="0 0 16 16" aria-hidden="true" focusable="false">
	{#if kind === 'star'}
		<path
			d="M8 1.7 9.9 5.6l4.3.6-3.1 3 .7 4.3L8 11.5l-3.8 2 .7-4.3-3.1-3 4.3-.6Z"
			stroke-linejoin="round"
		/>
	{:else}
		<path d="M3.5 1.8h6l3 3v9.4h-9Z M9.5 1.8v3h3 M5.6 8h4.8 M5.6 10.6h4.8" stroke-linejoin="round" />
	{/if}
</svg>

<style>
	.mark {
		width: 1em;
		height: 1em;
		flex: none;
		fill: none;
		stroke: currentColor;
		stroke-width: 1.4;
		stroke-linecap: round;
	}
	.mark--star.filled {
		fill: currentColor;
	}
</style>
