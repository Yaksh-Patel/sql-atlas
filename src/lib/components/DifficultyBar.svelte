<script lang="ts">
	// One progress bar in three colours (chunk 12g): each segment is a difficulty's solved count
	// over the whole total, laid left to right Easy → Medium → Hard, so the coloured length is the
	// progress and the colours say where it came from. Shared by the problems page, the plan tiles,
	// a plan's own page and the home page's Study plans tile, so they never drift apart.
	type Level = 'easy' | 'medium' | 'hard';

	let {
		solved,
		total,
		size = 'md'
	}: {
		/** Solved count per difficulty. Read progress after mount and pass zeros before it. */
		solved: Record<Level, number>;
		total: number;
		/** `sm` 4 px (stacked bars), `md` 6 px (default). */
		size?: 'sm' | 'md';
	} = $props();

	const levels: Level[] = ['easy', 'medium', 'hard'];
	const pct = (n: number) => (total ? (n / total) * 100 : 0);
</script>

<span class="bar bar--{size}" aria-hidden="true">
	{#each levels as d (d)}
		<span class="seg seg--{d}" style:width="{pct(solved[d])}%"></span>
	{/each}
</span>

<style>
	.bar {
		display: flex;
		width: 100%;
		border-radius: 999px;
		background: var(--bg-alt);
		overflow: hidden;
	}
	.bar--md {
		height: 6px;
	}
	.bar--sm {
		height: 4px;
	}
	.seg {
		height: 100%;
		transition: width 0.6s var(--ease);
	}
	.seg--easy {
		background: var(--easy);
	}
	.seg--medium {
		background: var(--medium);
	}
	.seg--hard {
		background: var(--hard);
	}
</style>
