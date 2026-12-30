<script lang="ts">
	// Totals by difficulty and category, recent submissions, back-up / move tools and reset.
	import { onMount, tick } from 'svelte';
	import { fade } from 'svelte/transition';
	import { resolve } from '$app/paths';
	import { replaceState } from '$app/navigation';
	import { ms } from '#lib/motion.js';
	import { progress, type MergeReport } from '#lib/progress/index.js';
	import { readProgressFile } from '#lib/progress/merge.js';
	import { decodeTransfer, encodeTransfer, transferPayload } from '#lib/progress/transfer.js';
	import { localDay } from '#lib/progress/activity.js';
	import ActivityCalendar from '#lib/components/ActivityCalendar.svelte';
	import MarkIcon from '#lib/components/MarkIcon.svelte';
	import Ring from '#lib/components/Ring.svelte';
	import { activityOn, byCategory, byDifficulty, dayLabel, overall, recentActivity, timeAgo } from '#lib/stats.js';
	import PageMeta from '#lib/components/PageMeta.svelte';
	import type { PageProps } from './$types';

	let { data }: PageProps = $props();
	const index = $derived(data.index);

	const MAX_FILE = 5 * 1024 * 1024;

	let mounted = $state(false);
	let prog = $state.raw<ReturnType<typeof progress.all>>({});
	/** Bookmarked problems that are on the site (chunk 12i). */
	let bookmarked = $state(0);
	/** The per-day log and the local date it's drawn against (chunk 12j). */
	let log = $state.raw<ReturnType<typeof progress.activity>>({});
	let today = $state('');
	function readProgress() {
		prog = progress.all();
		log = progress.activity();
		today = localDay(new Date());
		const on = progress.bookmarks();
		bookmarked = index.problems.filter((p) => p.slug in on).length;
	}
	// Counts cover problems on the site now (a file may carry problems this build doesn't have).
	const total = $derived(overall(index.problems, prog));
	const solved = $derived(total.solved);
	const attempted = $derived(total.attempted);
	const levels = $derived(byDifficulty(index.problems, index.difficulties, prog));
	const cats = $derived(byCategory(index.problems, index.categories, prog));
	const allSubs = $derived.by(() => {
		void prog; // re-read when progress changes
		return mounted ? recentActivity(index.problems, (slug) => progress.submissions(slug), Infinity) : [];
	});

	// ---- Recent submissions: 10 rows, Show more adds 20, and a calendar day narrows the list ----
	const FIRST_ROWS = 10;
	const MORE_ROWS = 20;
	let limit = $state(FIRST_ROWS);
	/** The picked calendar day, or null for every day. */
	let day = $state<string | null>(null);
	/** Set by Show more to the height the list had, so it scrolls and the card doesn't grow. */
	let listHeight = $state<number | null>(null);
	let list: HTMLOListElement | undefined = $state();
	let recentHead: HTMLHeadingElement | undefined = $state();
	const picked = $derived(day ? activityOn(allSubs, day) : allSubs);
	const activity = $derived(picked.slice(0, limit));
	const dayCounts = $derived(day ? log[day] : undefined);
	/** Counted that day but not kept: past the last 20 of a problem, or moved by transfer link. */
	const missing = $derived(Math.max(0, (dayCounts?.submits ?? 0) - picked.length));
	function showDay(next: string | null) {
		day = next;
		limit = FIRST_ROWS;
		listHeight = null;
		if (list) list.scrollTop = 0;
	}
	/** A second click on the picked day goes back to all of them. */
	async function pickDay(key: string) {
		showDay(key === day ? null : key);
		await tick();
		recentHead?.scrollIntoView({ block: 'nearest' });
	}
	async function showAll() {
		showDay(null);
		await tick();
		recentHead?.focus(); // the button that was pressed is gone
	}
	async function showMore() {
		const from = activity.length;
		listHeight ??= list?.offsetHeight ?? null;
		limit += MORE_ROWS;
		await tick();
		const row = list?.children[from] as HTMLElement | undefined;
		if (!list || !row) return;
		// The first new row lands two thirds down, near the button: in view even when the top of the
		// list isn't, with the last rows already seen above it.
		const box = list.getBoundingClientRect();
		list.scrollTop += row.getBoundingClientRect().top - box.top - (box.height * 2) / 3;
		// The button goes with the last rows; keep the keyboard in the list.
		if (activity.length === picked.length) row.querySelector('a')?.focus({ preventScroll: true });
	}
	const clock = (iso: string) =>
		new Date(iso).toLocaleTimeString('en-GB', { hour: '2-digit', minute: '2-digit' });
	const pct = (a: number, b: number) => (b ? Math.round((a / b) * 100) : 0);
	const num = (id: number) => String(id).padStart(4, '0');
	const problemHref = (slug: string) => `${resolve('/problems/[slug]', { slug })}/`;
	const VERDICT: Record<string, { text: string; cls: string }> = {
		accepted: { text: 'Accepted', cls: 'pass' },
		wrong: { text: 'Wrong answer', cls: 'fail' },
		error: { text: 'Error', cls: 'fail' },
		timeout: { text: 'Timeout', cls: 'warn' },
		slow: { text: 'Too slow', cls: 'warn' }
	};

	// ---- Reset (typed confirm) ----
	const RESET_WORD = 'reset';
	let resetText = $state('');
	const resetReady = $derived(resetText.trim().toLowerCase() === RESET_WORD);
	function resetAll(e: SubmitEvent) {
		e.preventDefault();
		if (!resetReady) return;
		progress.reset();
		showDay(null);
		resetText = '';
		link = '';
		note = {
			kind: 'ok',
			text: 'Progress reset. This browser now has no solved problems, drafts, submissions, custom tests, bookmarks, notes or activity.'
		};
	}

	/** The last action's outcome, shown under the buttons. */
	let note: { kind: 'ok' | 'error'; text: string } | null = $state(null);
	let link = $state('');
	let fileInput: HTMLInputElement | undefined = $state();

	/** A transfer link opened on this page, waiting for the visitor to confirm. */
	let incoming: { file: unknown; problems: number; solved: number; drafts: number; bookmarks: number } | null =
		$state(null);

	const plural = (n: number, one: string, many = `${one}s`) => `${n} ${n === 1 ? one : many}`;

	function describe(r: MergeReport): string {
		const parts = [
			r.added && `${plural(r.added, 'new problem')}`,
			r.updated && `${plural(r.updated, 'problem')} updated`,
			r.drafts && `${plural(r.drafts, 'draft')}`,
			r.submissions && `${plural(r.submissions, 'past submission')}`,
			r.customTests && `${plural(r.customTests, 'custom test')}`,
			r.bookmarks && `${plural(r.bookmarks, 'bookmark')} added or removed`,
			r.notes && `${plural(r.notes, 'note')}`,
			r.activityDays && `${plural(r.activityDays, 'day')} of activity`
		].filter(Boolean);
		if (!parts.length) return 'Nothing new: this browser already had everything in it.';
		const same = r.unchanged ? ` (${plural(r.unchanged, 'problem')} already up to date)` : '';
		return `Imported ${parts.join(', ')}${same}.`;
	}

	function importFile(raw: unknown) {
		try {
			note = { kind: 'ok', text: describe(progress.import(raw)) };
		} catch (e) {
			note = { kind: 'error', text: (e as Error).message };
		}
	}

	function exportFile() {
		const file = progress.export();
		const blob = new Blob([JSON.stringify(file, null, 1)], { type: 'application/json' });
		const a = document.createElement('a');
		const d = new Date();
		const day = `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}-${String(d.getDate()).padStart(2, '0')}`;
		a.href = URL.createObjectURL(blob);
		a.download = `sql-atlas-progress-${day}.json`;
		a.click();
		setTimeout(() => URL.revokeObjectURL(a.href), 1000);
		const n = Object.keys(file.progress).length;
		note = { kind: 'ok', text: `Downloaded ${a.download} (${plural(n, 'problem')}).` };
	}

	async function onFile(e: Event) {
		const input = e.currentTarget as HTMLInputElement;
		const f = input.files?.[0];
		input.value = ''; // so choosing the same file again still fires
		if (!f) return;
		if (f.size > MAX_FILE) {
			note = { kind: 'error', text: "That file is too large to be a SQL Atlas progress file." };
			return;
		}
		let raw: unknown;
		try {
			raw = JSON.parse(await f.text());
		} catch {
			note = { kind: 'error', text: `${f.name} isn't a SQL Atlas progress file (it isn't JSON).` };
			return;
		}
		importFile(raw);
	}

	async function copyLink() {
		link = `${location.origin}${resolve('/progress')}/#import=${await encodeTransfer(progress.export())}`;
		try {
			await navigator.clipboard.writeText(link);
			note = { kind: 'ok', text: 'Transfer link copied. Open it in the other browser to import.' };
		} catch {
			note = { kind: 'ok', text: 'Copy the transfer link below and open it in the other browser.' };
		}
	}

	function confirmIncoming() {
		if (!incoming) return;
		importFile(incoming.file);
		incoming = null;
	}

	onMount(() => {
		readProgress();
		mounted = true;
		const off = progress.subscribe(readProgress);

		const payload = transferPayload(location.hash);
		if (payload !== null) {
			// The hash has done its job; don't import it again on reload or keep it in history.
			replaceState(`${location.pathname}${location.search}`, {});
			decodeTransfer(payload)
				.then((file) => {
					const s = readProgressFile(file);
					const list = Object.values(s.progress);
					incoming = {
						file,
						problems: list.length,
						solved: list.filter((p) => p.status === 'solved').length,
						drafts: Object.keys(s.drafts).length,
						bookmarks: Object.values(s.bookmarks).filter((b) => b.on).length
					};
				})
				.catch((e: Error) => (note = { kind: 'error', text: e.message }));
		}
		return off;
	});
</script>

<!-- Browser-local data: nothing here for search engines. -->
<PageMeta
	title="Your progress · SQL Atlas"
	description="Your SQL Atlas progress, saved in this browser. Export it, import it, or move it to another browser."
	noindex
/>

<article class="wrap prog" data-ready={mounted || undefined}>
	<h1>Your progress</h1>
	<p class="lede">
		Progress is saved in this browser only. Clearing site data, private windows, or (on Safari) not
		visiting for 7 days can erase it. Export to keep a copy.
	</p>

	{#if incoming}
		<section class="incoming" aria-labelledby="incoming-h" transition:fade={{ duration: ms(160) }}>
			<h2 id="incoming-h">Import from a transfer link?</h2>
			<p>
				This link carries {plural(incoming.problems, 'problem')} ({incoming.solved} solved){[
					incoming.drafts && plural(incoming.drafts, 'draft'),
					incoming.bookmarks && plural(incoming.bookmarks, 'bookmark')
				]
					.filter(Boolean)
					.map((t) => ` and ${t}`)
					.join('')}. Importing merges it into this browser: nothing here is lost, and solved problems
				stay solved.
			</p>
			<div class="actions">
				<button type="button" class="btn btn--primary" onclick={confirmIncoming}>Import</button>
				<button type="button" class="btn" onclick={() => (incoming = null)}>Not now</button>
			</div>
		</section>
	{/if}

	<!-- Two columns at every desktop width (chunk 21d): rings | activity, then recent | topics.
	     DOM order is reading order (left to right, then down), so Tab follows what the eye does. -->
	<div class="dash">
		<section class="card overview" aria-label="Solved by difficulty">
			<div class="rings">
				<Ring
					value={mounted ? solved : 0}
					total={total.total}
					label="All problems"
					size="clamp(88px, 27cqi, 116px)"
				/>
				{#each levels as d (d.slug)}
					<Ring
						value={mounted ? d.solved : 0}
						total={d.total}
						label={d.label}
						color="var(--{d.slug})"
						size="clamp(66px, 20.5cqi, 92px)"
					/>
				{/each}
			</div>
			<p class="totals" data-totals>
				{#if mounted}
					<b>{solved}</b> solved · <b>{attempted}</b> attempted · {total.total} problems on the site
					{#if bookmarked}
						· <a class="bm" href={`${resolve('/problems')}/?status=bookmarked`} data-bookmarked-count
							><MarkIcon kind="star" filled /><b>{bookmarked}</b> bookmarked</a
						>
					{/if}
					{#if solved + attempted === 0}
						· <a href={`${resolve('/problems')}/`}>pick a first problem</a>
					{/if}
				{:else}
					&nbsp;
				{/if}
			</p>
		</section>

		{#if mounted && today}
			<ActivityCalendar {log} {today} selected={day} onpick={pickDay} />
		{:else}
			<div class="card cal-slot" aria-hidden="true"></div>
		{/if}

		<section class="card recent" aria-labelledby="recent-h">
			<div class="recent-head">
				<h2 id="recent-h" tabindex="-1" bind:this={recentHead}>
					{day ? `Submissions on ${dayLabel(day, today)}` : 'Recent submissions'}
				</h2>
				{#if day}
					<button type="button" class="textbtn" onclick={showAll} data-show-all>Show all days</button>
				{/if}
			</div>
			<p class="visually-hidden" role="status" data-day-status>
				{day ? `${plural(picked.length, 'submission')} listed for ${dayLabel(day, today)}` : ''}
			</p>
			{#if activity.length}
				<ol
					class="activity"
					class:scrolls={listHeight !== null}
					style:max-height={listHeight === null ? null : `${listHeight}px`}
					bind:this={list}
					data-activity
				>
					{#each activity as a, i (`${a.problem.slug} ${a.at} ${i}`)}
						{@const v = VERDICT[a.verdict]}
						<li>
							<a href={problemHref(a.problem.slug)}
								><span class="anum">{num(a.problem.id)}</span> {a.problem.title}</a
							>
							<span class="meta"
								><span class="pill pill--{v.cls}">{v.text}</span>
								<span class="at">{a.verdict === 'slow' ? 'right, too slow' : `${a.passed}/${a.total} tests`}</span></span
							>
							<time datetime={a.at}>{day ? clock(a.at) : timeAgo(a.at)}</time>
						</li>
					{/each}
				</ol>
				{#if picked.length > activity.length}
					<button type="button" class="textbtn more" onclick={showMore} data-show-more
						>Show more <span class="older">({picked.length - activity.length} older)</span></button
					>
				{/if}
			{:else if day}
				{#if !missing}
					<p class="quiet">
						{dayCounts?.runs
							? `No submissions, only ${plural(dayCounts.runs, 'run')}. Runs are counted but not saved.`
							: 'No submissions on this day.'}
					</p>
				{/if}
			{:else}
				<p class="quiet">{mounted ? 'No submissions yet. They show up here as you solve problems.' : '\u00a0'}</p>
			{/if}
			{#if day && missing}
				<p class="quiet" data-missing>
					{missing}
					{picked.length ? 'more ' : ''}{missing === 1 ? "submission isn't" : "submissions aren't"} stored in this browser.
					Only the last 20 per problem are kept.
				</p>
			{/if}
		</section>

		<section class="card topics" aria-labelledby="topics-h">
			<div class="topic-head">
				<h2 id="topics-h">By topic</h2>
				<span class="legend" aria-hidden="true"
					><span class="key key--s"></span>solved <span class="key key--a"></span>attempted</span
				>
			</div>
			<!-- Two columns, filled top to bottom (the taxonomy's order reads down). -->
			<ul class="cats" data-cats style:--rows={Math.ceil(cats.length / 2)}>
				{#each cats as c (c.slug)}
					<li>
						<a href={`${resolve('/problems')}/?cat=${c.slug}`}>{c.label}</a>
						<span class="cn">{mounted ? c.solved : 0}/{c.total}</span>
						<span class="bar" aria-hidden="true"
							><span class="bar-s" style:width="{mounted ? pct(c.solved, c.total) : 0}%"></span><span
								class="bar-a"
								style:width="{mounted ? pct(c.attempted, c.total) : 0}%"
							></span></span
						>
					</li>
				{/each}
			</ul>
		</section>
	</div>

	<section class="data" aria-labelledby="data-h">
		<h2 id="data-h">Your data</h2>
		<div class="tools">
			<div class="tool">
				<button type="button" class="btn" onclick={exportFile}>Export progress</button>
				<p>
					Downloads a file with your solved problems, drafts, recent submissions, custom tests, bookmarks, notes
					and activity.
				</p>
			</div>
			<div class="tool">
				<button type="button" class="btn" onclick={() => fileInput?.click()}>Import a file</button>
				<input
					bind:this={fileInput}
					class="visually-hidden"
					type="file"
					accept=".json,application/json"
					aria-label="Progress file to import"
					tabindex="-1"
					onchange={onFile}
				/>
				<p>Merges an exported file into this browser. Solved problems always stay solved.</p>
			</div>
			<div class="tool">
				<button type="button" class="btn" onclick={copyLink}>Copy transfer link</button>
				<p>
					A link holding your progress, drafts, bookmarks and activity (not notes). Open it in another browser to
					import them there.
				</p>
			</div>
		</div>

		{#if note}
			<p
				class="note note--{note.kind}"
				role={note.kind === 'error' ? 'alert' : 'status'}
				data-note={note.kind}
			>
				{note.text}
			</p>
		{/if}
		{#if link}
			<label class="link">
				<span>Transfer link ({Math.ceil(link.length / 1024)} KB)</span>
				<input type="text" readonly value={link} onfocus={(e) => e.currentTarget.select()} />
			</label>
		{/if}

		<form class="danger" onsubmit={resetAll}>
			<div class="danger-text">
				<h3 id="reset-h">Start over</h3>
				<p>
					Erases every solved problem, draft, submission, custom test, bookmark, note and day of activity in this
					browser. It can't be undone from here, so <button type="button" class="linkish" onclick={exportFile}
						>export a copy</button
					> first if you might want it back.
				</p>
			</div>
			<div class="danger-go">
				<label>
					<span>Type <b>{RESET_WORD}</b> to confirm</span>
					<input type="text" bind:value={resetText} autocomplete="off" spellcheck="false" data-reset-input />
				</label>
				<button type="submit" class="btn btn--danger" disabled={!resetReady}>Reset all progress</button>
			</div>
		</form>
	</section>
</article>

<style>
	.prog {
		padding-top: 44px;
		padding-bottom: 88px;
	}
	h1 {
		margin: 0 0 10px;
		font-size: 2.5rem;
	}
	.lede {
		margin: 0;
		max-width: var(--measure);
		font-size: 1rem;
		color: var(--text-muted);
	}
	h2 {
		margin: 0;
		font-size: 1.15rem;
	}

	/* ---- The dashboard: 5 / 12 and 7 / 12 at every desktop width, 20 px gutters ---- */
	.dash {
		display: grid;
		grid-template-columns: minmax(0, 5fr) minmax(0, 7fr);
		gap: 20px;
		margin-top: 28px;
	}
	.card {
		border: 1px solid var(--border);
		border-radius: var(--radius);
		background: var(--surface);
		box-shadow: var(--card-depth);
	}
	/* Holds the calendar's place until mount (the prerendered page has no progress). */
	.cal-slot {
		min-height: 236px;
	}

	.overview {
		display: flex;
		flex-direction: column;
		justify-content: center;
		padding: 22px 22px 16px;
	}
	/* The rings size themselves to this box (cqi), so four fit in a row at 1024 px too. */
	.rings {
		container-type: inline-size;
		display: flex;
		align-items: end;
		justify-content: space-around;
		gap: 8px;
	}
	.totals {
		margin: 18px 0 0;
		padding-top: 14px;
		border-top: 1px solid var(--border-soft);
		text-align: center;
		font-size: 0.92rem;
		line-height: 1.7;
		color: var(--text-muted);
	}
	.totals b {
		color: var(--text);
		font-family: var(--font-display);
		font-size: 1.25rem;
	}
	.bm {
		display: inline-flex;
		align-items: baseline;
		gap: 5px;
	}
	.bm :global(svg) {
		align-self: center;
		color: var(--star);
	}
	.bm b {
		color: inherit;
	}

	/* ---- Recent submissions: two lines a row (title, then verdict · tests · when) ---- */
	.recent {
		padding: 18px 0 6px;
	}
	.recent-head {
		display: flex;
		align-items: baseline;
		justify-content: space-between;
		gap: 12px;
		padding: 0 20px 10px;
	}
	.recent h2:focus {
		outline: none;
	}
	.textbtn {
		padding: 0;
		border: 0;
		background: none;
		font: inherit;
		font-size: 0.85rem;
		color: var(--accent);
		white-space: nowrap;
		cursor: pointer;
	}
	.textbtn:hover {
		text-decoration: underline;
	}
	.more {
		display: block;
		width: 100%;
		padding: 10px 20px 8px;
		border-top: 1px solid var(--border-soft);
	}
	.more:focus-visible {
		outline-offset: -2px;
	}
	.older {
		color: var(--text-muted);
	}
	.scrolls {
		overflow-y: auto;
	}
	.recent .quiet {
		margin: 4px 20px 14px;
		font-size: 0.9rem;
	}
	.recent .activity + .quiet,
	.recent .more + .quiet {
		margin-top: 12px;
	}
	.activity {
		list-style: none;
		padding: 0;
		margin: 0;
	}
	.activity li {
		display: grid;
		grid-template-columns: minmax(0, 1fr) auto;
		grid-template-areas: 'title title' 'meta when';
		align-items: center;
		gap: 3px 12px;
		padding: 7px 20px 8px;
		border-top: 1px solid var(--border-soft);
		font-size: 0.9rem;
	}
	.activity a {
		grid-area: title;
		line-height: 1.4;
		color: var(--text);
		font-weight: 500;
		overflow: hidden;
		white-space: nowrap;
		text-overflow: ellipsis;
	}
	.activity a:hover {
		color: var(--accent);
	}
	.meta {
		grid-area: meta;
		display: flex;
		align-items: center;
		gap: 10px;
		min-width: 0;
	}
	.activity .pill {
		height: 19px;
		padding: 0 8px;
		font-size: 0.68rem;
	}
	.anum {
		font-family: var(--font-mono);
		font-size: 0.76rem;
		font-weight: 400;
		color: var(--text-muted);
	}
	.at,
	.activity time {
		font-size: 0.8rem;
		color: var(--text-faint);
		white-space: nowrap;
	}
	.activity time {
		grid-area: when;
		text-align: right;
	}
	.quiet {
		color: var(--text-faint);
	}

	/* ---- By topic: two columns of label · count over a bar, filled top to bottom ---- */
	/* The topic rows share out any height the row has beyond their own (the recent list beside
	   them is usually a little taller), so neither card ends in a gap. */
	.topics {
		display: flex;
		flex-direction: column;
		padding: 18px 22px 20px;
	}
	.topic-head {
		display: flex;
		align-items: baseline;
		justify-content: space-between;
		margin-bottom: 14px;
	}
	.legend {
		display: inline-flex;
		align-items: center;
		gap: 6px;
		font-size: 0.8rem;
		color: var(--text-muted);
	}
	.key {
		width: 10px;
		height: 10px;
		border-radius: 3px;
	}
	.key--s {
		background: var(--pass);
	}
	.key--a {
		margin-left: 8px;
		background: var(--warn);
		opacity: 0.55;
	}
	.cats {
		display: grid;
		grid-auto-flow: column;
		grid-template-columns: repeat(2, minmax(0, 1fr));
		grid-template-rows: repeat(var(--rows), auto);
		align-content: space-between;
		flex: 1;
		gap: 14px 28px;
		list-style: none;
		padding: 0;
		margin: 0;
	}
	.cats li {
		display: grid;
		grid-template-columns: minmax(0, 1fr) auto;
		align-content: end;
		gap: 5px 10px;
		font-size: 0.88rem;
	}
	/* Long names wrap to a second line rather than being cut. */
	.cats a {
		color: var(--text);
		line-height: 1.3;
	}
	.cats a:hover {
		color: var(--accent);
	}
	.bar {
		grid-column: 1 / -1;
		display: flex;
		height: 6px;
		border-radius: 999px;
		background: var(--bg-alt);
		overflow: hidden;
	}
	.bar span {
		height: 100%;
		transition: width 0.7s var(--ease);
	}
	.bar-s {
		background: var(--pass);
	}
	.bar-a {
		background: var(--warn);
		opacity: 0.55;
	}
	.cn {
		align-self: end;
		font-family: var(--font-mono);
		font-size: 0.76rem;
		color: var(--text-muted);
		text-align: right;
		font-variant-numeric: tabular-nums;
	}

	/* ---- Your data: the three back-up tools, then Start over ---- */
	.data {
		margin-top: 44px;
	}
	.data > h2 {
		margin-bottom: 14px;
		font-size: 1.35rem;
	}
	.tools {
		display: grid;
		grid-template-columns: repeat(3, minmax(0, 1fr));
		gap: 20px;
	}
	.tool {
		display: grid;
		align-content: start;
		gap: 10px;
		padding: 16px 18px;
		border: 1px solid var(--border);
		border-radius: var(--radius);
		background: var(--surface);
		box-shadow: var(--card-depth);
	}
	.tool .btn {
		justify-self: start;
	}
	.tool p {
		margin: 0;
		font-size: 0.9rem;
		color: var(--text-muted);
	}
	.note {
		margin: 18px 0 0;
		padding: 10px 14px;
		border-radius: var(--radius-sm);
		border-left: 3px solid;
	}
	.note--ok {
		background: var(--pass-soft);
		border-color: var(--pass);
	}
	.note--error {
		background: var(--fail-soft);
		border-color: var(--fail);
	}
	.link {
		display: grid;
		gap: 6px;
		margin-top: 14px;
		font-size: 0.85rem;
		color: var(--text-muted);
	}
	.link input {
		font: inherit;
		font-family: var(--font-mono);
		font-size: 0.8rem;
		padding: 8px 10px;
		border: 1px solid var(--border);
		border-radius: var(--radius-sm);
		background: var(--surface-2);
		color: var(--text);
	}
	.incoming {
		margin-top: 24px;
		padding: 18px 20px;
		border: 1px solid var(--accent-line);
		border-radius: var(--radius);
		background: var(--accent-soft);
	}
	.incoming h2 {
		margin: 0 0 8px;
	}
	.incoming p {
		margin: 0 0 14px;
	}
	.actions {
		display: flex;
		gap: 10px;
	}

	/* Start over: the explanation at the left, the typed confirm and the button at the right. */
	.danger {
		display: grid;
		grid-template-columns: minmax(0, 1fr) auto;
		align-items: end;
		gap: 16px 40px;
		margin-top: 20px;
		padding: 18px 20px;
		border: 1px solid var(--fail-soft);
		border-left: 3px solid var(--fail);
		border-radius: var(--radius);
		background: var(--surface);
		box-shadow: var(--card-depth);
	}
	.danger h3 {
		margin: 0 0 6px;
		font-size: 1.05rem;
	}
	.danger p {
		margin: 0;
		max-width: var(--measure);
		font-size: 0.92rem;
		color: var(--text-muted);
	}
	.danger-go {
		display: flex;
		align-items: end;
		gap: 12px;
	}
	.danger label {
		display: grid;
		gap: 6px;
		font-size: 0.86rem;
		color: var(--text-muted);
	}
	.danger b {
		font-family: var(--font-mono);
		color: var(--text);
	}
	.danger input {
		width: 14rem;
		font: inherit;
		font-family: var(--font-mono);
		padding: 8px 10px;
		border: 1px solid var(--border);
		border-radius: var(--radius-sm);
		background: var(--surface-2);
		color: var(--text);
	}
	.danger input:focus {
		border-color: var(--fail);
	}
	.danger input:focus-visible {
		outline: 2px solid var(--fail);
		outline-offset: 0;
	}
	.btn--danger {
		border-color: var(--fail);
		color: var(--fail);
	}
	.btn--danger:hover:not(:disabled) {
		background: var(--fail);
		border-color: var(--fail);
		color: var(--on-accent);
	}
	.btn--danger:disabled {
		opacity: 0.45;
		cursor: not-allowed;
	}
	.linkish {
		padding: 0;
		border: 0;
		background: none;
		color: var(--accent);
		font: inherit;
		text-decoration: underline;
		text-underline-offset: 2px;
		cursor: pointer;
	}
	@media (prefers-reduced-motion: reduce) {
		.bar span {
			transition: none;
		}
	}
</style>
