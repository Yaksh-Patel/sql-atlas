<script lang="ts">
	// Chunk 8 builds the storage note and back-up/move tools; chunk 9 adds the rings, the
	// per-category bars, recent activity and reset.
	import { onMount } from 'svelte';
	import { fade } from 'svelte/transition';
	import { resolve } from '$app/paths';
	import { replaceState } from '$app/navigation';
	import { ms } from '#lib/motion.js';
	import { progress, type MergeReport } from '#lib/progress/index.js';
	import { readProgressFile } from '#lib/progress/merge.js';
	import { decodeTransfer, encodeTransfer, transferPayload } from '#lib/progress/transfer.js';

	const MAX_FILE = 5 * 1024 * 1024;

	let mounted = $state(false);
	let prog = $state.raw<ReturnType<typeof progress.all>>({});
	const solved = $derived(Object.values(prog).filter((p) => p.status === 'solved').length);
	const attempted = $derived(Object.values(prog).filter((p) => p.status === 'attempted').length);

	/** The last action's outcome, shown under the buttons. */
	let note: { kind: 'ok' | 'error'; text: string } | null = $state(null);
	let link = $state('');
	let fileInput: HTMLInputElement | undefined = $state();

	/** A transfer link opened on this page, waiting for the visitor to confirm. */
	let incoming: { file: unknown; problems: number; solved: number; drafts: number } | null =
		$state(null);

	const plural = (n: number, one: string, many = `${one}s`) => `${n} ${n === 1 ? one : many}`;

	function describe(r: MergeReport): string {
		const parts = [
			r.added && `${plural(r.added, 'new problem')}`,
			r.updated && `${plural(r.updated, 'problem')} updated`,
			r.drafts && `${plural(r.drafts, 'draft')}`,
			r.submissions && `${plural(r.submissions, 'past submission')}`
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
		prog = progress.all();
		mounted = true;
		const off = progress.subscribe(() => (prog = progress.all()));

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
						drafts: Object.keys(s.drafts).length
					};
				})
				.catch((e: Error) => (note = { kind: 'error', text: e.message }));
		}
		return off;
	});
</script>

<svelte:head>
	<title>Your progress · SQL Atlas</title>
	<meta
		name="description"
		content="Your SQL Atlas progress, saved in this browser. Export it, import it, or move it to another browser."
	/>
</svelte:head>

<article class="wrap wrap--read prog">
	<span class="kicker">Progress</span>
	<h1>Your progress</h1>
	<p class="lede">
		Progress is saved in this browser only. Clearing site data, private windows, or (on Safari) not
		visiting for 7 days can erase it. Export to keep a copy.
	</p>

	{#if incoming}
		<section class="incoming" aria-labelledby="incoming-h" transition:fade={{ duration: ms(160) }}>
			<h2 id="incoming-h">Import from a transfer link?</h2>
			<p>
				This link carries {plural(incoming.problems, 'problem')} ({incoming.solved} solved){incoming.drafts
					? ` and ${plural(incoming.drafts, 'draft')}`
					: ''}. Importing merges it into this browser: nothing here is lost, and solved problems
				stay solved.
			</p>
			<div class="actions">
				<button type="button" class="btn btn--primary" onclick={confirmIncoming}>Import</button>
				<button type="button" class="btn" onclick={() => (incoming = null)}>Not now</button>
			</div>
		</section>
	{/if}

	<p class="totals" data-totals>
		{#if mounted}
			<b>{solved}</b> solved · <b>{attempted}</b> attempted
			{#if solved + attempted === 0}
				· <a href={`${resolve('/problems')}/`}>pick a first problem</a>
			{/if}
		{:else}
			&nbsp;
		{/if}
	</p>

	<h2>Back up or move your progress</h2>
	<div class="tools">
		<div class="tool">
			<button type="button" class="btn" onclick={exportFile}>Export progress</button>
			<p>Downloads a file with your solved problems, drafts and recent submissions.</p>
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
				A link holding your progress and drafts. Open it in another browser to import them there.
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
</article>

<style>
	.prog {
		padding-top: 72px;
		padding-bottom: 88px;
	}
	h1 {
		margin: 12px 0 16px;
		font-size: 2.5rem;
	}
	.lede {
		font-size: 1.05rem;
		color: var(--text-muted);
		max-width: var(--measure);
	}
	h2 {
		margin: 40px 0 14px;
		font-size: 1.35rem;
	}
	.totals {
		margin-top: 28px;
		font-size: 1.05rem;
		color: var(--text-muted);
	}
	.totals b {
		color: var(--text);
		font-family: var(--font-display);
		font-size: 1.3rem;
	}
	.tools {
		display: grid;
		grid-template-columns: repeat(3, minmax(0, 1fr));
		gap: 16px;
	}
	.tool {
		display: grid;
		align-content: start;
		gap: 10px;
		padding: 16px;
		border: 1px solid var(--border);
		border-radius: var(--radius);
		background: var(--surface);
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
		margin-top: 18px;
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
		margin-top: 28px;
		padding: 18px 20px;
		border: 1px solid var(--accent-line);
		border-radius: var(--radius);
		background: var(--accent-soft);
	}
	.incoming h2 {
		margin: 0 0 8px;
		font-size: 1.15rem;
	}
	.incoming p {
		margin: 0 0 14px;
	}
	.actions {
		display: flex;
		gap: 10px;
	}
</style>
