<script lang="ts">
	// The /progress activity calendar (chunk 12j): 53 Monday-first weeks shaded by submissions,
	// with the current and longest streak. To screen readers the grid is one labelled block with a
	// summary; keyboard users focus it and move day by day with the arrows (announced politely).
	// Clicking a day (or Enter / Space on it) picks it; the page lists that day's submissions.
	import type { DayActivity } from '#lib/progress/types.js';
	import { activitySummary, calendar, dayTip, streaks, type CalendarDay } from '#lib/stats.js';

	let {
		log,
		today,
		selected = null,
		onpick
	}: {
		log: Record<string, DayActivity>;
		today: string;
		/** The picked day's key, ringed in the grid. */
		selected?: string | null;
		onpick: (day: string) => void;
	} = $props();

	const cal = $derived(calendar(log, today));
	const s = $derived(streaks(log, today));
	const summary = $derived(activitySummary(cal, s));
	/** Column-major, as drawn: index = week × 7 + weekday. Null after today. */
	const cells = $derived(cal.weeks.flatMap((w) => w.days));
	const todayIndex = $derived(cells.findIndex((c) => c?.day === today));
	const WEEKDAY_LABELS = ['Mon', '', 'Wed', '', 'Fri', '', ''];

	let grid: HTMLElement | undefined = $state();
	let wrap: HTMLElement | undefined = $state();
	/** The hovered cell, else the keyboard cursor while the grid has focus. */
	let hover = $state(-1);
	let cursor = $state(-1);
	let focused = $state(false);
	const shown = $derived(hover >= 0 ? hover : focused ? cursor : -1);
	const shownCell = $derived<CalendarDay | null>(shown >= 0 ? (cells[shown] ?? null) : null);

	let tip: { left: number; top: number; edge: 'mid' | 'start' | 'end' } | null = $state(null);
	$effect(() => {
		if (!shownCell || !grid || !wrap) {
			tip = null;
			return;
		}
		const el = grid.children[shown] as HTMLElement | undefined;
		if (!el) return;
		const box = wrap.getBoundingClientRect();
		const r = el.getBoundingClientRect();
		const x = r.left + r.width / 2 - box.left;
		const edge = x < box.width * 0.18 ? 'start' : x > box.width * 0.82 ? 'end' : 'mid';
		tip = { left: x, top: r.top - box.top, edge };
	});

	function onPointer(e: PointerEvent) {
		const i = (e.target as HTMLElement).dataset?.i;
		hover = i === undefined ? -1 : Number(i);
	}

	function onClick(e: MouseEvent) {
		const i = Number((e.target as HTMLElement).dataset?.i ?? -1);
		const c = cells[i];
		if (!c) return;
		cursor = i;
		onpick(c.day);
	}

	function onKey(e: KeyboardEvent) {
		if (e.key === 'Enter' || e.key === ' ') {
			e.preventDefault();
			const c = cells[cursor];
			if (c && !e.repeat) onpick(c.day);
			return;
		}
		const step: Record<string, number> = { ArrowLeft: -7, ArrowRight: 7, ArrowUp: -1, ArrowDown: 1 };
		let next = cursor;
		if (e.key in step) next = cursor + step[e.key];
		else if (e.key === 'Home') next = 0;
		else if (e.key === 'End') next = todayIndex;
		else return;
		e.preventDefault();
		hover = -1;
		if (next >= 0 && next < cells.length && cells[next]) cursor = next;
	}
</script>

<section class="cal" aria-labelledby="cal-h" data-calendar>
	<div class="head">
		<h2 id="cal-h">Activity</h2>
		<dl class="streaks">
			<div data-streak="current">
				<dt>Current streak</dt>
				<dd><b>{s.current}</b> {s.current === 1 ? 'day' : 'days'}</dd>
			</div>
			<div data-streak="longest">
				<dt>Longest streak</dt>
				<dd><b>{s.longest}</b> {s.longest === 1 ? 'day' : 'days'}</dd>
			</div>
		</dl>
	</div>

	<div class="frame" bind:this={wrap}>
		<div class="months" aria-hidden="true">
			{#each cal.weeks as w, i (i)}
				<span>{w.month ?? ''}</span>
			{/each}
		</div>
		<div class="weekdays" aria-hidden="true">
			{#each WEEKDAY_LABELS as d, i (i)}<span>{d}</span>{/each}
		</div>
		<!-- One labelled block to screen readers (its cells are hidden). "application" so a screen
		     reader in browse mode hands the arrow keys to it; each day is announced politely.
		     Svelte's checker doesn't count "application" as interactive, though ARIA does. -->
		<!-- svelte-ignore a11y_no_noninteractive_tabindex, a11y_no_noninteractive_element_interactions -->
		<div
			class="grid"
			role="application"
			aria-roledescription="activity calendar"
			aria-label={summary}
			aria-describedby="cal-keys"
			tabindex="0"
			bind:this={grid}
			onpointerover={onPointer}
			onpointerleave={() => (hover = -1)}
			onfocus={() => {
				focused = true;
				if (cursor < 0) cursor = todayIndex;
			}}
			onblur={() => (focused = false)}
			onclick={onClick}
			onkeydown={onKey}
		>
			{#each cells as c, i (i)}
				{#if c}
					<span
						aria-hidden="true"
						class="cell l{c.level}"
						class:cur={focused && i === cursor && hover < 0}
						class:sel={c.day === selected}
						data-i={i}
						data-day={c.day}
						data-level={c.level}
					></span>
				{:else}
					<span class="cell none" aria-hidden="true"></span>
				{/if}
			{/each}
		</div>
		{#if tip && shownCell}
			<div
				class="tip tip--{tip.edge}"
				style:left="{tip.left}px"
				style:top="{tip.top}px"
				aria-hidden="true"
				data-tip
			>
				{dayTip(shownCell, today)}
			</div>
		{/if}
	</div>

	<div class="foot">
		<span data-active-days
			>{cal.activeDays
				? `Active on ${cal.activeDays} ${cal.activeDays === 1 ? 'day' : 'days'} in the last year`
				: 'No submissions in the last year yet'}</span
		>
		<span class="scale" aria-hidden="true"
			>Less {#each [0, 1, 2, 3, 4] as l (l)}<span class="cell l{l}"></span>{/each} More</span
		>
	</div>
	<p id="cal-keys" class="visually-hidden">Arrow keys move between days. Enter lists that day's submissions.</p>
	<p class="visually-hidden" aria-live="polite" data-cal-live>
		{focused && hover < 0 && shownCell ? dayTip(shownCell, today) : ''}
	</p>
</section>

<style>
	/* A card in the progress page's grid (chunk 21d): it fills its cell, the year sits in the middle
	   of whatever height the row has, and the cells grow with the card's width (53 columns). */
	.cal {
		display: flex;
		flex-direction: column;
		min-width: 0;
		container-type: inline-size;
		padding: 18px 20px 16px;
		border: 1px solid var(--border);
		border-radius: var(--radius);
		background: var(--surface);
		box-shadow: var(--card-depth);
	}
	.head {
		display: flex;
		align-items: center;
		justify-content: space-between;
		gap: 16px;
		margin-bottom: 14px;
	}
	h2 {
		margin: 0;
		font-size: 1.15rem;
	}
	.streaks {
		display: flex;
		gap: 28px;
		margin: 0;
	}
	.streaks div {
		display: grid;
		justify-items: end;
	}
	dt {
		font-size: 0.72rem;
		font-family: var(--font-mono);
		letter-spacing: 0.06em;
		text-transform: uppercase;
		color: var(--text-faint);
	}
	dd {
		margin: 0;
		color: var(--text-muted);
		font-size: 0.9rem;
	}
	dd b {
		color: var(--text);
		font-family: var(--font-display);
		font-size: 1.35rem;
	}

	/* Cells are what's left of the card's width over 53 weeks: 2 px gaps while the card is
	   narrower than 760 px (the 7 / 12 column at 1024–1440), so the squares keep the room. */
	.frame {
		--gap: 2px;
		position: relative;
		margin-block: auto;
		display: grid;
		grid-template-columns: 1.65rem minmax(0, 1fr);
		grid-template-rows: auto auto;
		column-gap: 5px;
		row-gap: 7px;
	}
	.months,
	.grid {
		grid-column: 2;
		display: grid;
		grid-template-columns: repeat(53, minmax(0, 1fr));
		column-gap: var(--gap);
	}
	.months span {
		font-size: 0.68rem;
		color: var(--text-faint);
		white-space: nowrap;
		overflow: visible;
		line-height: 1;
	}
	.weekdays {
		grid-column: 1;
		grid-row: 2;
		display: grid;
		grid-template-rows: repeat(7, minmax(0, 1fr));
		row-gap: var(--gap);
	}
	.weekdays span {
		display: flex;
		align-items: center;
		font-size: 0.68rem;
		color: var(--text-faint);
		line-height: 1;
	}
	.grid {
		grid-row: 2;
		grid-template-rows: repeat(7, auto);
		grid-auto-flow: column;
		row-gap: var(--gap);
		border-radius: 3px;
	}
	.grid:focus-visible {
		outline: 2px solid var(--accent);
		outline-offset: 3px;
	}
	.cell {
		display: block;
		aspect-ratio: 1;
		border-radius: 2px;
		background: var(--heat-0);
	}
	.cell.none {
		visibility: hidden;
	}
	.l1 {
		background: var(--heat-1);
	}
	.l2 {
		background: var(--heat-2);
	}
	.l3 {
		background: var(--heat-3);
	}
	.l4 {
		background: var(--heat-4);
	}
	.grid .cell[data-day] {
		cursor: pointer;
	}
	.grid .cell.sel {
		outline: 2px solid var(--accent);
		outline-offset: 1px;
	}
	.grid .cell:hover,
	.cell.cur {
		outline: 1.5px solid var(--text);
		outline-offset: 0;
	}

	.tip {
		position: absolute;
		z-index: 2;
		transform: translate(-50%, calc(-100% - 8px));
		padding: 5px 9px;
		border: 1px solid var(--border);
		border-radius: var(--radius-sm);
		background: var(--surface);
		color: var(--text);
		box-shadow: 0 8px 24px var(--shadow);
		font-size: 0.8rem;
		white-space: nowrap;
		pointer-events: none;
	}
	.tip--start {
		transform: translate(-12px, calc(-100% - 8px));
	}
	.tip--end {
		transform: translate(calc(-100% + 12px), calc(-100% - 8px));
	}

	.foot {
		display: flex;
		align-items: center;
		justify-content: space-between;
		gap: 16px;
		margin-top: 12px;
		font-size: 0.8rem;
		color: var(--text-muted);
	}
	@container (min-width: 760px) {
		.frame {
			--gap: 3px;
		}
	}
	.scale {
		display: inline-flex;
		align-items: center;
		gap: 3px;
		color: var(--text-faint);
	}
	.scale .cell {
		width: 10px;
		margin: 0 1px;
	}
</style>
