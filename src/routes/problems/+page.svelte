<script lang="ts">
	import { onMount, tick } from 'svelte';
	import { flip } from 'svelte/animate';
	import { fade, fly, slide } from 'svelte/transition';
	import { goto } from '$app/navigation';
	import { resolve } from '$app/paths';
	import { page } from '$app/state';
	import DifficultyBar from '#lib/components/DifficultyBar.svelte';
	import MarkIcon from '#lib/components/MarkIcon.svelte';
	import MultiSelect from '#lib/components/MultiSelect.svelte';
	import {
		BOOKMARKED,
		BOOKMARKED_LABEL,
		EMPTY_FILTERS,
		NOTED,
		NOTED_LABEL,
		SORTS,
		STATUSES,
		applyFilters,
		bookmarkedCount,
		emptyQuery,
		facetCounts,
		isFiltered,
		labelMap,
		notedCount,
		parseQuery,
		pickRandom,
		solvedSummary,
		statusOf,
		toQuery,
		toggle,
		type Facet,
		type FilterState,
		type SortKey,
		type Status
	} from '#lib/filters.js';
	import { ms } from '#lib/motion.js';
	import type { Difficulty } from '#lib/problems/types.js';
	import { progress } from '#lib/progress/index.js';
	import { readPrefs, writePrefs } from '#lib/prefs.js';
	import PageMeta from '#lib/components/PageMeta.svelte';
	import ZeroRows from '#lib/components/ZeroRows.svelte';
	import type { PageProps } from './$types';

	let { data }: PageProps = $props();
	const index = $derived(data.index);
	const labels = $derived(labelMap(index));

	// The prerendered HTML shows the unfiltered list; the query is read once hydrated.
	let ready = $state(false);
	// Rows stagger in on first paint only; after the first filter change they flip instead.
	let changed = $state(false);
	// This browser's progress, read once hydrated (the prerendered HTML has none).
	let prog = $state.raw<ReturnType<typeof progress.all>>({});
	// Bookmarked problems and problems with a note (chunk 12i), read with the progress.
	let marks = $state.raw<ReadonlySet<string>>(new Set());
	let noted = $state.raw<ReadonlySet<string>>(new Set());
	function readProgress() {
		prog = progress.all();
		marks = new Set(Object.keys(progress.bookmarks()));
		noted = new Set(progress.notedSlugs());
	}

	const filters: FilterState = $derived(
		ready ? parseQuery(page.url.searchParams, index) : EMPTY_FILTERS
	);
	const visible = $derived(applyFilters(index.problems, filters, prog, labels, marks, noted));
	const summary = $derived(solvedSummary(index.problems, prog));
	const solvedBy = $derived({
		easy: summary.byDifficulty.easy.solved,
		medium: summary.byDifficulty.medium.solved,
		hard: summary.byDifficulty.hard.solved
	});
	const filtered = $derived(isFiltered(filters));
	const noun = $derived(visible.length === 1 ? 'problem' : 'problems');

	// Taxonomy order for each facet: lists stay in this order in the URL and the pills.
	const order = $derived({
		difficulty: index.difficulties.map((d) => d.slug as Difficulty),
		cats: index.categories.map((c) => c.slug),
		domains: index.domains.map((d) => d.slug),
		status: STATUSES.map((s) => s.slug)
	});
	const counts = (facet: Facet) =>
		facetCounts(facet, order[facet], index.problems, filters, prog, labels, marks, noted);
	const diffCounts = $derived(counts('difficulty'));
	const catCounts = $derived(counts('cats'));
	const domainCounts = $derived(counts('domains'));
	const statusCounts = $derived(counts('status'));
	const markedCount = $derived(bookmarkedCount(index.problems, filters, prog, labels, marks, noted));
	const withNoteCount = $derived(notedCount(index.problems, filters, prog, labels, marks, noted));
	/** The Status filter's options: the three statuses, then Bookmarked and Has a note (which narrow them). */
	const statusOptions = $derived([
		...STATUSES.map((s) => ({ ...s, count: statusCounts[s.slug] })),
		{ slug: BOOKMARKED, label: BOOKMARKED_LABEL, count: markedCount, divider: true },
		{ slug: NOTED, label: NOTED_LABEL, count: withNoteCount }
	]);
	const statusSelected = $derived([
		...filters.status,
		...(filters.bookmarked ? [BOOKMARKED] : []),
		...(filters.noted ? [NOTED] : [])
	]);
	function toggleStatus(slug: string) {
		if (slug === BOOKMARKED) update({ bookmarked: !filters.bookmarked });
		else if (slug === NOTED) update({ noted: !filters.noted });
		else update({ status: toggle(filters.status, slug as Status, order.status) });
	}

	const domainLabel = $derived(new Map(index.domains.map((d) => [d.slug, d.label])));
	const diffLabel = $derived(new Map(index.difficulties.map((d) => [d.slug, d.label])));
	const statusLabel = new Map(STATUSES.map((s) => [s.slug, s.label]));

	// ---- State changes go through the URL ----

	async function apply(next: FilterState) {
		changed = true;
		const query = toQuery(next);
		writePrefs({ lastFilters: query });
		await goto(`${page.url.pathname}${query ? `?${query}` : ''}`, { replace: true, reset: false });
	}
	const update = (patch: Partial<FilterState>) => apply({ ...filters, ...patch });

	function clearAll() {
		searchText = '';
		apply({ ...EMPTY_FILTERS, sort: filters.sort });
		// The button that was pressed disappears; keep the keyboard on the page.
		searchBox?.focus();
	}
	let activeRow: HTMLElement | undefined = $state();
	/** Removes one filter chip and moves focus to its neighbour (or search), not to <body>. A chip
	 * on its way out is inert while it fades, and so is the whole row when the last one goes. */
	async function removeChip(remove: () => unknown, i: number) {
		await remove();
		await tick();
		const tags = [...(activeRow?.querySelectorAll<HTMLElement>('.tag') ?? [])].filter(
			(t) => !t.closest('[inert]')
		);
		(tags[Math.min(i, tags.length - 1)] ?? searchBox)?.focus();
	}

	// Search: typed text updates the URL after a short pause.
	let searchText = $state('');
	let searchBox: HTMLInputElement | undefined = $state();
	let searchTimer: ReturnType<typeof setTimeout> | undefined;
	function onSearchInput() {
		clearTimeout(searchTimer);
		searchTimer = setTimeout(() => update({ q: searchText }), 160);
	}

	function random() {
		const pick = pickRandom(visible, prog);
		if (pick) goto(`${resolve('/problems/[slug]', { slug: pick.slug })}/`);
	}

	onMount(() => {
		readProgress();
		const off = progress.subscribe(readProgress);
		(async () => {
			// A bare /problems reopens the last filtered view.
			const last = readPrefs().lastFilters;
			if (!page.url.search && last) {
				await goto(`${page.url.pathname}?${last}`, { replace: true, reset: false });
			}
			ready = true;
			await tick();
			searchText = filters.q;
		})();
		return () => {
			off();
			clearTimeout(searchTimer);
		};
	});

	function onKey(e: KeyboardEvent) {
		const t = e.target as HTMLElement | null;
		const typing = t && (t.isContentEditable || /^(INPUT|TEXTAREA|SELECT)$/.test(t.tagName));
		if (e.key === '/' && !typing && !e.metaKey && !e.ctrlKey) {
			e.preventDefault();
			searchBox?.focus();
		}
	}

	// Active filter pills, in the order the controls appear.
	const active = $derived([
		...filters.difficulty.map((v) => ({
			key: `d:${v}`,
			text: diffLabel.get(v) ?? v,
			remove: () => update({ difficulty: filters.difficulty.filter((x) => x !== v) })
		})),
		...filters.cats.map((v) => ({
			key: `c:${v}`,
			text: labels.get(v) ?? v,
			remove: () => update({ cats: filters.cats.filter((x) => x !== v) })
		})),
		...filters.domains.map((v) => ({
			key: `o:${v}`,
			text: domainLabel.get(v) ?? v,
			remove: () => update({ domains: filters.domains.filter((x) => x !== v) })
		})),
		...filters.status.map((v) => ({
			key: `s:${v}`,
			text: statusLabel.get(v) ?? v,
			remove: () => update({ status: filters.status.filter((x) => x !== v) })
		})),
		...(filters.bookmarked
			? [{ key: 'b', text: BOOKMARKED_LABEL, remove: () => update({ bookmarked: false }) }]
			: []),
		...(filters.noted
			? [{ key: 'n', text: NOTED_LABEL, remove: () => update({ noted: false }) }]
			: []),
		...(filters.q.trim()
			? [
					{
						key: 'q',
						text: `“${filters.q.trim()}”`,
						remove: () => {
							searchText = '';
							update({ q: '' });
						}
					}
				]
			: [])
	]);

	const num = (id: number) => String(id).padStart(4, '0');
	function modeKey(e: KeyboardEvent) {
		if (!['ArrowLeft', 'ArrowRight', 'ArrowUp', 'ArrowDown'].includes(e.key)) return;
		e.preventDefault();
		const next: FilterState['catMode'] = filters.catMode === 'any' ? 'all' : 'any';
		update({ catMode: next });
		(e.currentTarget as HTMLElement).querySelector<HTMLElement>(`[data-mode="${next}"]`)?.focus();
	}
	const statusIcon: Record<Status, string> = { solved: '✓', attempted: '◐', todo: '' };
	/** A problem's categories with the filtered ones first, so the two shown include them. */
	const catsFirst = (cats: readonly string[], hits: readonly string[]) => [
		...cats.filter((c) => hits.includes(c)),
		...cats.filter((c) => !hits.includes(c))
	];
</script>

<PageMeta
	title="Problems · SQL Atlas"
	description="PostgreSQL practice problems by difficulty, concept and domain. Graded in your browser."
/>

<svelte:window onkeydown={onKey} />

<section class="wrap list" data-ready={ready || undefined}>
	<!-- One line (critique #8): the heading at the left, the solved summary as a slim strip at the right. -->
	<header class="top">
		<h1>Problems</h1>

		<div class="summary" aria-label="Your progress">
			<div class="solved">
				<span class="big">{summary.solved}</span>
				<span class="of">/ {summary.total} solved</span>
			</div>
			<div class="bar">
				<DifficultyBar solved={solvedBy} total={summary.total} />
			</div>
			<ul class="by">
				{#each index.difficulties as d (d.slug)}
					{@const s = summary.byDifficulty[d.slug as Difficulty]}
					<li class="d--{d.slug}">{d.label} <b>{s.solved}/{s.total}</b></li>
				{/each}
			</ul>
		</div>
	</header>

	<div class="toolbar" role="search">
		<label class="searchbox">
			<svg viewBox="0 0 16 16" aria-hidden="true"
				><circle cx="7" cy="7" r="4.5" /><path d="m10.5 10.5 3 3" /></svg
			>
			<span class="visually-hidden">Search problems</span>
			<input
				bind:this={searchBox}
				bind:value={searchText}
				oninput={onSearchInput}
				onkeydown={(e) => {
					if (e.key === 'Escape' && searchText) {
						searchText = '';
						update({ q: '' });
					}
				}}
				type="search"
				placeholder="Title, number or concept"
				autocomplete="off"
				spellcheck="false"
			/>
			<kbd aria-hidden="true">/</kbd>
		</label>

		<div class="chips" role="group" aria-label="Difficulty">
			{#each index.difficulties as d (d.slug)}
				{@const on = filters.difficulty.includes(d.slug as Difficulty)}
				<button
					type="button"
					class="chip chip--{d.slug}"
					class:on
					aria-pressed={on}
					onclick={() =>
						update({
							difficulty: toggle(filters.difficulty, d.slug as Difficulty, order.difficulty)
						})}
				>
					{d.label}<span class="n">{diffCounts[d.slug]}</span>
				</button>
			{/each}
		</div>

		<div class="selects">
			<MultiSelect
				label="Category"
				searchable
				options={index.categories.map((c) => ({ ...c, count: catCounts[c.slug] }))}
				selected={filters.cats}
				ontoggle={(slug) => update({ cats: toggle(filters.cats, slug, order.cats) })}
				onclear={() => update({ cats: [] })}
			>
				{#snippet header()}
					<!-- ARIA radio group: one tab stop, arrow keys move the choice. -->
					<div class="mode" role="radiogroup" aria-label="Match categories" tabindex="-1" onkeydown={modeKey}>
						{#each [['any', 'Match any'], ['all', 'Match all']] as [value, text] (value)}
							<button
								type="button"
								role="radio"
								data-mode={value}
								aria-checked={filters.catMode === value}
								tabindex={filters.catMode === value ? 0 : -1}
								class:on={filters.catMode === value}
								onclick={() => update({ catMode: value as FilterState['catMode'] })}
								>{text}</button
							>
						{/each}
					</div>
				{/snippet}
			</MultiSelect>
			<MultiSelect
				label="Domain"
				options={index.domains.map((d) => ({ ...d, count: domainCounts[d.slug] }))}
				selected={filters.domains}
				ontoggle={(slug) => update({ domains: toggle(filters.domains, slug, order.domains) })}
				onclear={() => update({ domains: [] })}
			/>
			<MultiSelect
				label="Status"
				options={statusOptions}
				selected={statusSelected}
				ontoggle={toggleStatus}
				onclear={() => update({ status: [], bookmarked: false, noted: false })}
			/>

			<label class="sort">
				<span>Sort</span>
				<select
					value={filters.sort}
					onchange={(e) => update({ sort: e.currentTarget.value as SortKey })}
				>
					{#each SORTS as s (s.slug)}
						<option value={s.slug}>{s.label}</option>
					{/each}
				</select>
				<svg class="chev" viewBox="0 0 12 12" aria-hidden="true"><path d="M3 4.5 6 7.5 9 4.5" /></svg>
			</label>

			<button
				type="button"
				class="btn random"
				onclick={random}
				disabled={visible.length === 0}
				title="Open a random problem from this list, unsolved first"
			>
				<svg viewBox="0 0 16 16" aria-hidden="true"
					><path d="M2 4h2.5c1.5 0 2.4.7 3.2 2l1.6 3c.7 1.3 1.6 2 3.2 2H14M12 9l2 2-2 2M2 11h2.5c.8 0 1.4-.2 1.9-.6M9.6 4.6c.5-.4 1.1-.6 1.9-.6H14M12 2l2 2-2 2" /></svg
				>
				Random
			</button>
		</div>
	</div>

	<!-- Only while something is filtered: an unfiltered list starts right under the toolbar. -->
	{#if filtered}
		<div class="active" bind:this={activeRow} transition:slide={{ duration: ms(changed ? 160 : 0) }}>
			{#each active as a, i (a.key)}
				<button
					type="button"
					class="tag"
					onclick={() => removeChip(a.remove, i)}
					aria-label="Remove filter {a.text}"
					transition:fly={{ y: 4, duration: ms(140) }}
				>
					{a.text}<span aria-hidden="true">×</span>
				</button>
			{/each}
			{#if filters.catMode === 'all' && filters.cats.length > 1}
				<span class="hint">all categories</span>
			{/if}
			<button type="button" class="clear" onclick={clearAll}>Clear all</button>
		</div>
	{/if}

	<div class="table">
		<!-- The count sits in the header's left cell (over the status and # columns), but outside
		     role=table, which may only hold rows. Only the count is live: the filter chips would be
		     read out on every change. Shown "9 of 107", read "9 problems of 107". -->
		<span class="shown" aria-live="polite" data-shown
			>{#if filtered}<b>{visible.length}</b><span class="visually-hidden">{` ${noun}`}</span
				>{` of ${index.problems.length}`}{:else}{`${visible.length} ${noun}`}{/if}</span
		>
		<div role="table" aria-label="Problems" aria-rowcount={visible.length + 1}>
			<div class="row head" role="row">
				<span role="columnheader" class="c-st"><span class="visually-hidden">Status</span></span>
				<span role="columnheader" class="c-id"><span class="visually-hidden">Number</span></span>
				<span role="columnheader">Title</span>
				<span role="columnheader">Difficulty</span>
				<span role="columnheader">Categories</span>
				<span role="columnheader">Domain</span>
			</div>

			<div class="body" role="rowgroup">
				{#each visible as p, i (p.slug)}
					{@const st = statusOf(p.slug, prog)}
					{@const cs = catsFirst(p.categories, filters.cats)}
					<div
						class="row"
						class:is-solved={st === 'solved'}
						class:stagger={!changed}
						style="--i: {Math.min(i, 24)}"
						role="row"
						animate:flip={{ duration: ms(260) }}
						in:fade={{ duration: ms(180), delay: ms(80) }}
						out:fade={{ duration: ms(120) }}
					>
						<span role="cell" class="c-st st--{st}" title={statusLabel.get(st)}>
							<span aria-hidden="true">{statusIcon[st]}</span><span class="visually-hidden">{statusLabel.get(st)}</span>
						</span>
						<span role="cell" class="c-id">{num(p.id)}</span>
						<span role="cell" class="c-title">
							<a href={`${resolve('/problems/[slug]', { slug: p.slug })}/`}>{p.title}</a>
							{#if marks.has(p.slug)}<span class="m m--star" data-bookmarked title="Bookmarked"
									><MarkIcon kind="star" filled /><span class="visually-hidden">Bookmarked</span></span
								>{/if}
							{#if noted.has(p.slug)}<span class="m m--note" data-noted title="Has a note"
									><MarkIcon kind="note" /><span class="visually-hidden">Has a note</span></span
								>{/if}
						</span>
						<span role="cell"><span class="pill pill--{p.difficulty}">{diffLabel.get(p.difficulty)}</span></span>
						<span role="cell" class="c-cats">
							{#each cs.slice(0, 2) as c, j (c)}
								<span class="cat" class:hit={filters.cats.includes(c)}>{labels.get(c) ?? c}</span
								>{#if j < Math.min(cs.length, 2) - 1}<span class="sep" aria-hidden="true">·</span>{/if}
							{/each}
							{#if cs.length > 2}
								<!-- The rest: read out as text, shown as a tooltip on hover and when the row has focus. -->
								<span class="more"
									><span aria-hidden="true">+{cs.length - 2}</span><span class="visually-hidden"
										>, {cs.slice(2).map((c) => labels.get(c) ?? c).join(', ')}</span
									><span class="tip" aria-hidden="true"
										>{cs.map((c) => labels.get(c) ?? c).join(' · ')}</span
									></span
								>
							{/if}
						</span>
						<span role="cell" class="c-dom">{domainLabel.get(p.domain) ?? p.domain}</span>
					</div>
				{/each}
			</div>
		</div>
		<!-- Outside role=table: a table may only hold rows. -->
		{#if visible.length === 0}
			<div class="empty" in:fade={{ duration: ms(200), delay: ms(120) }}>
				<div class="zero"><ZeroRows sql={emptyQuery(filters)} /></div>
				<p class="t">No problems match.</p>
				<p>Try fewer filters, or switch categories to <em>Match any</em>.</p>
				<button type="button" class="btn btn--primary" onclick={clearAll}>Clear filters</button>
			</div>
		{/if}
	</div>

	<p class="legend" aria-hidden="true">
		<span class="st--solved">✓</span> solved <span class="st--attempted">◐</span> attempted
		<span class="blank"></span> not started
		<span class="m--star"><MarkIcon kind="star" filled /></span> bookmarked
		<span class="m--note"><MarkIcon kind="note" /></span> note
	</p>
</section>

<style>
	.list {
		padding-top: 30px;
		padding-bottom: 80px;
	}

	/* ---- Heading and summary: one line ---- */
	.top {
		display: flex;
		align-items: center;
		justify-content: space-between;
		gap: 32px;
		margin-bottom: 18px;
	}
	h1 {
		font-size: 2rem;
	}
	/* A slim strip: solved count, the bar, then the three difficulties, all on one line. */
	.summary {
		display: flex;
		align-items: center;
		gap: 16px;
		height: 40px;
		padding: 0 16px;
		border: 1px solid var(--border);
		border-radius: var(--radius);
		background: var(--surface);
		box-shadow: var(--card-depth);
	}
	.solved {
		display: flex;
		align-items: baseline;
		gap: 5px;
		white-space: nowrap;
	}
	.big {
		font-family: var(--font-display);
		font-size: 1.2rem;
		font-weight: 600;
		line-height: 1;
		font-variant-numeric: tabular-nums;
	}
	.of {
		color: var(--text-muted);
		font-size: 0.84rem;
	}
	.bar {
		width: 120px;
	}
	.by {
		display: flex;
		gap: 14px;
		white-space: nowrap;
		list-style: none;
		font-size: 0.8rem;
		color: var(--text-muted);
	}
	.by b {
		font-family: var(--font-mono);
		font-weight: 500;
	}
	.d--easy b {
		color: var(--easy);
	}
	.d--medium b {
		color: var(--medium);
	}
	.d--hard b {
		color: var(--hard);
	}

	/* ---- Toolbar ---- */
	.toolbar {
		display: flex;
		flex-wrap: wrap;
		align-items: center;
		gap: 8px 12px;
	}
	/* One line from ~1200 px: search takes what the filters leave, down to 220 px; below that the
	   filter group wraps to a second line (1024 px). */
	.searchbox {
		position: relative;
		flex: 1 1 220px;
		min-width: 220px;
		display: flex;
		align-items: center;
	}
	.searchbox svg {
		position: absolute;
		left: 12px;
		width: 16px;
		height: 16px;
		fill: none;
		stroke: var(--text-muted);
		stroke-width: 1.6;
		stroke-linecap: round;
		pointer-events: none;
	}
	.searchbox input {
		width: 100%;
		height: 36px;
		padding: 0 36px 0 36px;
		border: 1px solid var(--border);
		border-radius: var(--radius-sm);
		background: var(--surface);
		color: var(--text);
		font: inherit;
		font-size: 0.9rem;
		transition: border-color 0.18s var(--ease);
	}
	.searchbox input:hover,
	.searchbox input:focus {
		border-color: var(--accent);
	}
	.searchbox input:focus-visible {
		outline-offset: 0;
	}
	/* The query pill and Escape clear the search; the native × doesn't match the theme. */
	.searchbox input::-webkit-search-cancel-button {
		appearance: none;
	}
	.searchbox kbd {
		position: absolute;
		right: 10px;
		padding: 0 6px;
		border: 1px solid var(--border);
		border-radius: 4px;
		color: var(--text-faint);
		font-size: 0.72rem;
		line-height: 18px;
		pointer-events: none;
	}
	.searchbox input:focus ~ kbd {
		opacity: 0;
	}

	.chips {
		display: flex;
		gap: 4px;
	}
	.chip {
		display: inline-flex;
		align-items: center;
		gap: 6px;
		height: 36px;
		padding: 0 11px;
		border: 1px solid var(--border);
		border-radius: 999px;
		background: var(--surface);
		font-size: 0.86rem;
		font-weight: 500;
		cursor: pointer;
		transition:
			background 0.18s var(--ease),
			border-color 0.18s var(--ease),
			color 0.18s var(--ease),
			transform 0.18s var(--ease);
	}
	.chip:active {
		transform: scale(0.96);
	}
	.chip .n {
		font-family: var(--font-mono);
		font-size: 0.72rem;
		color: var(--text-muted);
	}
	.chip--easy:hover,
	.chip--easy.on {
		border-color: var(--easy);
		color: var(--easy);
	}
	.chip--medium:hover,
	.chip--medium.on {
		border-color: var(--medium);
		color: var(--medium);
	}
	.chip--hard:hover,
	.chip--hard.on {
		border-color: var(--hard);
		color: var(--hard);
	}
	.chip--easy.on {
		background: var(--easy-soft);
	}
	.chip--medium.on {
		background: var(--medium-soft);
	}
	.chip--hard.on {
		background: var(--hard-soft);
	}
	.chip.on .n {
		color: inherit;
	}

	.selects {
		display: flex;
		align-items: center;
		gap: 8px;
	}
	.mode {
		display: flex;
		gap: 2px;
		margin-bottom: 6px;
		padding: 3px;
		border-radius: var(--radius-sm);
		background: var(--bg-alt);
	}
	.mode button {
		flex: 1;
		height: 28px;
		border: 0;
		border-radius: 5px;
		background: none;
		color: var(--text-muted);
		font-size: 0.8rem;
		font-weight: 500;
		cursor: pointer;
	}
	.mode button.on {
		background: var(--surface);
		color: var(--text);
		box-shadow: 0 1px 3px var(--shadow);
	}

	.sort {
		position: relative;
		display: inline-flex;
		align-items: center;
		gap: 8px;
		height: 36px;
		padding: 0 0 0 12px;
		border: 1px solid var(--border);
		border-radius: var(--radius-sm);
		background: var(--surface);
		font-size: 0.86rem;
		transition: border-color var(--dur-feedback) var(--ease);
	}
	.sort span {
		color: var(--text-muted);
	}
	.sort select {
		/* As wide as the chosen option, not the longest one (where supported). */
		field-sizing: content;
		height: 100%;
		/* The filters' own chevron instead of the native arrow, which sits flush against the text. */
		appearance: none;
		padding: 0 31px 0 0;
		border: 0;
		border-radius: var(--radius-sm);
		background: none;
		color: var(--text);
		font: inherit;
		font-weight: 500;
		cursor: pointer;
	}
	.sort .chev {
		position: absolute;
		right: 12px;
		width: 12px;
		height: 12px;
		fill: none;
		stroke: currentColor;
		stroke-width: 1.6;
		stroke-linecap: round;
		stroke-linejoin: round;
		pointer-events: none;
	}
	.sort:hover {
		border-color: var(--accent);
	}
	.sort select option {
		background: var(--surface);
		color: var(--text);
	}
	.random {
		height: 36px;
		padding: 0 13px;
	}
	.random svg {
		width: 15px;
		height: 15px;
		fill: none;
		stroke: currentColor;
		stroke-width: 1.5;
		stroke-linecap: round;
		stroke-linejoin: round;
	}
	.random:disabled {
		opacity: 0.5;
		cursor: not-allowed;
	}

	/* ---- Active filters ---- */
	.active {
		display: flex;
		flex-wrap: wrap;
		align-items: center;
		gap: 8px;
		padding-top: 10px;
	}
	.tag {
		display: inline-flex;
		align-items: center;
		gap: 7px;
		height: 26px;
		padding: 0 6px 0 11px;
		border: 1px solid var(--accent-line);
		border-radius: 999px;
		background: var(--accent-soft);
		color: var(--accent);
		font-size: 0.8rem;
		cursor: pointer;
	}
	.tag span {
		display: grid;
		place-items: center;
		width: 16px;
		height: 16px;
		border-radius: 50%;
		font-size: 0.9rem;
		line-height: 1;
	}
	.tag:hover span {
		background: var(--accent);
		color: var(--on-accent);
	}
	.hint {
		font-size: 0.78rem;
		color: var(--text-muted);
		font-style: italic;
	}
	.clear {
		margin-left: auto;
		border: 0;
		background: none;
		color: var(--accent);
		font-size: 0.84rem;
		font-weight: 500;
		cursor: pointer;
	}
	.clear:hover {
		color: var(--accent-hover);
	}

	/* ---- Table ---- */
	.table {
		position: relative;
		margin-top: 12px;
		border: 1px solid var(--border);
		border-radius: var(--radius);
		background: var(--surface);
		overflow: hidden;
		box-shadow: var(--card-depth);
	}
	.row {
		display: grid;
		grid-template-columns: 44px 64px minmax(0, 2.4fr) 104px minmax(0, 2fr) 150px;
		align-items: center;
		min-height: 44px;
		padding: 0 14px 0 6px;
		background: var(--surface);
		border-top: 1px solid var(--border-soft);
	}
	.row.head {
		min-height: 36px;
		border-top: 0;
		background: var(--bg-alt);
		font-family: var(--font-mono);
		font-size: 0.7rem;
		font-weight: 500;
		letter-spacing: 0.06em;
		text-transform: uppercase;
		color: var(--text-muted);
	}
	/* The count, in the header's left cell (status and # columns: 108 px). */
	.shown {
		position: absolute;
		top: 0;
		left: 14px;
		z-index: 1;
		line-height: 36px;
		font-family: var(--font-mono);
		font-size: 0.7rem;
		font-weight: 500;
		letter-spacing: 0.06em;
		text-transform: uppercase;
		white-space: nowrap;
		color: var(--text-muted);
	}
	.shown b {
		font-weight: 600;
		color: var(--accent);
	}
	.body .row:first-child {
		border-top: 0;
	}
	.body .row {
		transition: background-color var(--dur-feedback) var(--ease);
	}
	.body .row:hover {
		background: var(--bg-alt);
	}
	/* Hover (or keyboard focus): a 2 px accent bar grows at the left and the title turns accent. */
	.body .row::before {
		content: '';
		position: absolute;
		left: 0;
		top: 8px;
		bottom: 8px;
		width: 2px;
		border-radius: 0 2px 2px 0;
		background: var(--accent);
		transform: scaleY(0);
		transition: transform var(--dur-feedback) var(--ease);
	}
	.body .row:hover::before,
	.body .row:focus-within::before {
		transform: scaleY(1);
	}
	.row > span {
		min-width: 0;
		padding: 0 8px;
	}
	.c-st {
		text-align: center;
		font-size: 0.95rem;
	}
	.st--solved {
		color: var(--pass);
	}
	.st--attempted {
		color: var(--warn);
	}
	.c-id {
		font-family: var(--font-mono);
		font-size: 0.8rem;
		color: var(--text-muted);
	}
	.c-title a {
		color: var(--text);
		font-weight: 500;
		transition: color var(--dur-feedback) var(--ease);
	}
	/* Solved titles step back, so the eye lands on what is left to do. */
	.row.is-solved .c-title a {
		color: var(--text-muted);
	}
	.body .row:hover .c-title a,
	.c-title a:focus-visible {
		color: var(--accent);
	}
	/* Bookmark and note marks after the title (chunk 12i). */
	.m {
		display: inline-flex;
		margin-left: 7px;
		vertical-align: -1px;
		font-size: 0.82rem;
	}
	.m + .m {
		margin-left: 5px;
	}
	.m--star {
		color: var(--star);
	}
	.m--note {
		color: var(--text-muted);
	}
	/* The whole row is the link's hit area. */
	.c-title a::after {
		content: '';
		position: absolute;
		inset: 0;
	}
	.body .row {
		position: relative;
	}
	.c-cats,
	.c-dom {
		font-size: 0.82rem;
		color: var(--text-muted);
	}
	.c-dom {
		overflow: hidden;
		white-space: nowrap;
		text-overflow: ellipsis;
	}
	/* At most two categories, then "+n"; each name truncates on its own. */
	.c-cats {
		display: flex;
		align-items: center;
		white-space: nowrap;
	}
	.c-cats .cat {
		flex: 0 1 auto;
		min-width: 0;
		overflow: hidden;
		text-overflow: ellipsis;
	}
	.c-cats .hit {
		color: var(--accent);
	}
	.sep {
		flex: none;
		margin: 0 6px;
		color: var(--text-faint);
	}
	.more {
		position: relative;
		flex: none;
		margin-left: 8px;
		padding: 0 6px;
		border: 1px solid var(--border);
		border-radius: 999px;
		font-family: var(--font-mono);
		font-size: 0.7rem;
		line-height: 18px;
		color: var(--text-muted);
	}
	/* Every category, above the "+n", while the row is hovered or has focus. */
	.tip {
		position: absolute;
		right: -6px;
		bottom: calc(100% + 8px);
		z-index: 3;
		padding: 5px 10px;
		border: 1px solid var(--border);
		border-radius: var(--radius-sm);
		background: var(--surface);
		box-shadow: 0 10px 24px -12px var(--shadow);
		font-family: var(--font-body);
		font-size: 0.78rem;
		line-height: 1.5;
		color: var(--text);
		opacity: 0;
		transform: translateY(4px);
		transition:
			opacity var(--dur-feedback) var(--ease),
			transform var(--dur-feedback) var(--ease);
		pointer-events: none;
	}
	.body .row:hover .tip,
	.body .row:focus-within .tip {
		opacity: 1;
		transform: none;
	}
	.stagger {
		animation: rise 0.45s var(--ease) both;
		animation-delay: calc(var(--i) * 28ms);
	}
	@keyframes rise {
		from {
			opacity: 0;
			transform: translateY(10px);
		}
	}

	.empty {
		padding: 56px 24px 60px;
		text-align: center;
		color: var(--text-muted);
	}
	.empty .zero {
		max-width: 520px;
		margin: 0 auto 26px;
	}
	.empty .t {
		margin-bottom: 4px;
		font-family: var(--font-display);
		font-size: 1.2rem;
		font-weight: 600;
		color: var(--text);
	}
	.empty .btn {
		margin-top: 22px;
	}

	.legend {
		display: flex;
		align-items: center;
		gap: 6px;
		margin-top: 12px;
		font-size: 0.78rem;
		color: var(--text-faint);
	}
	.legend span {
		display: inline-flex;
		margin-left: 10px;
	}
	.legend span:first-child {
		margin-left: 0;
	}
	.blank {
		display: inline-block;
		width: 10px;
		height: 10px;
		border: 1px solid var(--border);
		border-radius: 2px;
	}
</style>
