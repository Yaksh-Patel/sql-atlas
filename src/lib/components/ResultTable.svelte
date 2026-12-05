<script lang="ts">
	// A query result or a table's rows: mono, sticky header, numbers right-aligned, NULL as a
	// faint chip, horizontal scroll with fades at whichever edge has more (DESIGN.md → Layout).
	import type { ResultSet } from '#lib/engine/session.js';
	import { isNumericType, typeName } from '#lib/pgtypes.js';

	let {
		data,
		maxRows = 200,
		maxHeight,
		types,
		label
	}: {
		data: ResultSet;
		/** Rows rendered; the footer says when there are more. */
		maxRows?: number;
		/** CSS length; the table scrolls vertically past it. */
		maxHeight?: string;
		/** Column type names to show on hover (from the schema); defaults to the OID's name. */
		types?: string[];
		/** Accessible name for the table. */
		label: string;
	} = $props();

	const shown = $derived(data.rows.length > maxRows ? data.rows.slice(0, maxRows) : data.rows);
	const numeric = $derived(data.columns.map((c) => isNumericType(c.type)));

	let scroller: HTMLDivElement | undefined = $state();
	let fadeL = $state(false);
	let fadeR = $state(false);

	function edges() {
		if (!scroller) return;
		const { scrollLeft, scrollWidth, clientWidth } = scroller;
		fadeL = scrollLeft > 1;
		fadeR = scrollLeft + clientWidth < scrollWidth - 1;
	}

	$effect(() => {
		if (!scroller) return;
		edges();
		const ro = new ResizeObserver(edges);
		ro.observe(scroller);
		if (scroller.firstElementChild) ro.observe(scroller.firstElementChild);
		return () => ro.disconnect();
	});
</script>

<div class="rt" class:fade-l={fadeL} class:fade-r={fadeR}>
	<!-- Focusable so keyboard users can scroll a wide or long result. -->
	<!-- svelte-ignore a11y_no_noninteractive_tabindex -->
	<div
		class="scroll"
		bind:this={scroller}
		onscroll={edges}
		style:max-height={maxHeight}
		tabindex="0"
		role="region"
		aria-label={label}
	>
		<table>
			<thead>
				<tr>
					{#each data.columns as c, i (i)}
						<th class:num={numeric[i]} title={types?.[i] ?? typeName(c.type)}>{c.name}</th>
					{/each}
				</tr>
			</thead>
			<tbody>
				{#each shown as row, r (r)}
					<tr>
						{#each row as cell, i (i)}
							<td class:num={numeric[i]}>
								{#if cell === null}<span class="null">NULL</span>{:else}<span
										class="v"
										title={cell.length > 40 ? cell : undefined}>{cell}</span
									>{/if}
							</td>
						{/each}
					</tr>
				{:else}
					<tr><td class="none" colspan={Math.max(1, data.columns.length)}>No rows</td></tr>
				{/each}
			</tbody>
		</table>
	</div>
	<div class="foot">
		{data.rows.length}
		{data.rows.length === 1 ? 'row' : 'rows'}{#if data.rows.length > shown.length}
			· showing the first {shown.length}{/if}
	</div>
</div>

<style>
	.rt {
		position: relative;
		border: 1px solid var(--border);
		border-radius: var(--radius-sm);
		background: var(--surface);
		overflow: hidden;
	}
	/* Edge fades sit over the scroller and fade in when there is more to that side. */
	.rt::before,
	.rt::after {
		content: '';
		position: absolute;
		top: 0;
		bottom: 26px;
		width: 28px;
		z-index: 2;
		pointer-events: none;
		opacity: 0;
		transition: opacity 0.18s var(--ease);
	}
	.rt::before {
		left: 0;
		background: linear-gradient(to right, var(--surface), transparent);
	}
	.rt::after {
		right: 0;
		background: linear-gradient(to left, var(--surface), transparent);
	}
	.rt.fade-l::before,
	.rt.fade-r::after {
		opacity: 1;
	}
	.scroll {
		overflow: auto;
	}
	.scroll:focus-visible {
		outline-offset: -2px;
	}
	table {
		min-width: 100%;
		border-collapse: separate;
		border-spacing: 0;
		font-family: var(--font-mono);
		font-size: 0.8rem;
		line-height: 1.45;
	}
	th,
	td {
		padding: 6px 14px;
		text-align: left;
		white-space: pre;
		border-bottom: 1px solid var(--border-soft);
	}
	th {
		position: sticky;
		top: 0;
		z-index: 1;
		background: var(--bg-alt);
		color: var(--text-muted);
		font-weight: 500;
	}
	tbody tr:last-child td {
		border-bottom: 0;
	}
	tbody tr:hover td {
		background: var(--bg-alt);
	}
	.num {
		text-align: right;
	}
	.v {
		display: inline-block;
		max-width: 360px;
		overflow: hidden;
		text-overflow: ellipsis;
		vertical-align: bottom;
	}
	.null {
		display: inline-block;
		padding: 0 5px;
		border: 1px dashed var(--border);
		border-radius: 4px;
		color: var(--text-faint);
		font-size: 0.68rem;
		letter-spacing: 0.04em;
		line-height: 1.5;
	}
	.none {
		color: var(--text-faint);
		font-style: italic;
		font-family: var(--font-body);
	}
	.foot {
		height: 26px;
		padding: 0 12px;
		border-top: 1px solid var(--border-soft);
		background: var(--bg-alt);
		font-family: var(--font-mono);
		font-size: 0.7rem;
		line-height: 25px;
		color: var(--text-muted);
	}
</style>
