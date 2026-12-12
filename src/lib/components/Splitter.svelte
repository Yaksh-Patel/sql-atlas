<script lang="ts">
	// A pane divider: drag with the pointer, or focus it and use the arrow keys (Shift for bigger
	// steps, Home/End for the limits). Double-click or Enter resets. The parent owns the size and
	// clamps it; this only reports where the divider should go, in px from the container's start.

	let {
		axis,
		value,
		min,
		max,
		onresize,
		onreset,
		label,
		controls
	}: {
		/** 'x': a vertical bar moved left/right. 'y': a horizontal bar moved up/down. */
		axis: 'x' | 'y';
		/** Current size of the pane before the divider, px. */
		value: number;
		min: number;
		max: number;
		onresize: (px: number) => void;
		onreset: () => void;
		label: string;
		/** id of the pane this divider sizes. */
		controls: string;
	} = $props();

	let dragging = $state(false);
	let start = 0;
	let startValue = 0;

	const pos = (e: PointerEvent) => (axis === 'x' ? e.clientX : e.clientY);

	function down(e: PointerEvent) {
		if (e.button !== 0) return;
		e.preventDefault();
		(e.currentTarget as HTMLElement).setPointerCapture(e.pointerId);
		dragging = true;
		start = pos(e);
		startValue = value;
	}
	function move(e: PointerEvent) {
		if (dragging) onresize(startValue + pos(e) - start);
	}
	function up() {
		dragging = false;
	}

	function key(e: KeyboardEvent) {
		const step = e.shiftKey ? 64 : 16;
		const back = axis === 'x' ? 'ArrowLeft' : 'ArrowUp';
		const fwd = axis === 'x' ? 'ArrowRight' : 'ArrowDown';
		let next: number | null = null;
		if (e.key === back) next = value - step;
		else if (e.key === fwd) next = value + step;
		else if (e.key === 'Home') next = min;
		else if (e.key === 'End') next = max;
		else if (e.key === 'Enter') {
			e.preventDefault();
			onreset();
			return;
		}
		if (next === null) return;
		e.preventDefault();
		onresize(Math.max(min, Math.min(max, next)));
	}

	// While dragging, the whole page keeps the resize cursor and nothing gets text-selected.
	$effect(() => {
		if (!dragging) return;
		const cls = `resizing-${axis}`;
		document.body.classList.add(cls);
		return () => document.body.classList.remove(cls);
	});

	const pct = (v: number) => (max > min ? Math.round(((v - min) / (max - min)) * 100) : 0);
</script>

<!-- A focusable separator is an interactive widget (WAI-ARIA window splitter pattern). -->
<!-- svelte-ignore a11y_no_noninteractive_tabindex, a11y_no_noninteractive_element_interactions -->
<div
	class="split split--{axis}"
	class:dragging
	role="separator"
	tabindex="0"
	aria-label={label}
	aria-controls={controls}
	aria-orientation={axis === 'x' ? 'vertical' : 'horizontal'}
	aria-valuemin={0}
	aria-valuemax={100}
	aria-valuenow={pct(value)}
	onpointerdown={down}
	onpointermove={move}
	onpointerup={up}
	onpointercancel={up}
	onkeydown={key}
	ondblclick={onreset}
>
	<span class="grip" aria-hidden="true"></span>
</div>


<style>
	/* The workspace's panes are cards (chunk 21c) and a splitter is the gutter between two of
	   them: nothing shows at rest but the gap, a grip fades in on hover, and dragging or keyboard
	   focus draws an accent line down the gutter with an accent grip. */
	.split {
		position: relative;
		display: grid;
		place-items: center;
		background: transparent;
		touch-action: none;
		z-index: 5;
	}
	/* The hit area: the 8 px gutter plus 3 px over each card's edge. */
	.split::after {
		content: '';
		position: absolute;
		inset: 0;
	}
	.split--x::after {
		left: -3px;
		right: -3px;
	}
	.split--y::after {
		top: -3px;
		bottom: -3px;
	}
	.split--x {
		cursor: col-resize;
	}
	.split--y {
		cursor: row-resize;
	}
	/* The line down the middle of the gutter: transparent at rest, accent when in use. */
	.split::before {
		content: '';
		position: absolute;
		border-radius: 2px;
		background: transparent;
		transition: background-color var(--dur-feedback) var(--ease);
	}
	.split--x::before {
		top: 10px;
		bottom: 10px;
		left: calc(50% - 1px);
		width: 2px;
	}
	.split--y::before {
		left: 10px;
		right: 10px;
		top: calc(50% - 1px);
		height: 2px;
	}
	.grip {
		position: relative;
		z-index: 1;
		border-radius: 999px;
		background: var(--text-faint);
		opacity: 0;
		transition:
			opacity var(--dur-feedback) var(--ease),
			background-color var(--dur-feedback) var(--ease),
			transform var(--dur-feedback) var(--ease);
	}
	.split--x .grip {
		width: 4px;
		height: 36px;
	}
	.split--y .grip {
		width: 36px;
		height: 4px;
	}
	.split:hover .grip {
		opacity: 0.7;
	}
	.split.dragging::before,
	.split:focus-visible::before {
		background: var(--accent);
	}
	.split.dragging .grip,
	.split:focus-visible .grip {
		opacity: 1;
		background: var(--accent);
	}
	.split--x.dragging .grip {
		transform: scaleY(1.4);
	}
	.split--y.dragging .grip {
		transform: scaleX(1.4);
	}
	/* The focus ring is the accent line and grip above (a box outline round the gutter read as a
	   stray rectangle). */
	.split:focus-visible {
		outline: none;
	}
	/* While dragging, keep the resize cursor and stop text selection everywhere. */
	:global(body.resizing-x),
	:global(body.resizing-x *) {
		cursor: col-resize !important;
		user-select: none !important;
	}
	:global(body.resizing-y),
	:global(body.resizing-y *) {
		cursor: row-resize !important;
		user-select: none !important;
	}
</style>
