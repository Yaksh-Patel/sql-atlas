<script lang="ts">
	// The engine's state in the editor toolbar: download progress, starting, ready, restarting.
	import type { EngineStatus } from '#lib/engine/client.svelte.js';

	let {
		status,
		version,
		source = ''
	}: { status: EngineStatus; version: string; source?: string } = $props();

	const pct = $derived(
		status.state === 'downloading' && status.total > 0
			? Math.floor((status.loaded / status.total) * 100)
			: null
	);
	const major = $derived(version.match(/^\d+/)?.[0] ?? '');
	const text = $derived.by(() => {
		switch (status.state) {
			case 'idle':
			case 'downloading':
				return `Loading PostgreSQL${pct === null ? '…' : ` ${pct}%`}`;
			case 'starting':
				return 'Starting PostgreSQL…';
			case 'restarting':
				return 'Restarting PostgreSQL…';
			case 'ready':
				return major ? `PostgreSQL ${major}` : 'PostgreSQL';
			case 'failed':
				return 'PostgreSQL failed to load';
		}
	});
	/** What screen readers hear: the state only, so download percentages don't chatter. */
	const said = $derived(
		status.state === 'idle' || status.state === 'downloading' ? 'Loading PostgreSQL…' : text
	);
	const tone = $derived(
		status.state === 'ready' ? 'ok' : status.state === 'failed' ? 'bad' : 'busy'
	);
</script>

<span
	class="chip chip--{tone}"
	role="status"
	data-engine={status.state}
	data-boot={source || undefined}
	title={status.state === 'failed' ? `${status.message} Run a query to try again.` : undefined}
>
	<span class="dot" aria-hidden="true"></span>
	<span aria-hidden="true">{text}</span><span class="visually-hidden">{said}</span>
	{#if pct !== null}
		<span class="bar" aria-hidden="true"><span style:width="{pct}%"></span></span>
	{/if}
</span>

<style>
	.chip {
		position: relative;
		display: inline-flex;
		align-items: center;
		gap: 7px;
		height: 24px;
		padding: 0 10px 0 8px;
		border: 1px solid var(--border);
		border-radius: 999px;
		font-family: var(--font-mono);
		font-size: 0.72rem;
		font-weight: 500;
		color: var(--text-muted);
		white-space: nowrap;
		overflow: hidden;
	}
	.dot {
		width: 7px;
		height: 7px;
		border-radius: 50%;
		background: currentColor;
		flex: none;
	}
	.chip--ok .dot {
		background: var(--pass);
	}
	.chip--bad {
		border-color: var(--fail);
		color: var(--fail);
	}
	.chip--busy .dot {
		background: var(--warn);
		animation: pulse 1.1s var(--ease) infinite alternate;
	}
	@keyframes pulse {
		to {
			opacity: 0.25;
		}
	}
	@media (prefers-reduced-motion: reduce) {
		.chip--busy .dot {
			animation: none;
		}
	}
	.bar {
		position: absolute;
		left: 0;
		right: 0;
		bottom: 0;
		height: 2px;
		background: var(--border-soft);
	}
	.bar span {
		display: block;
		height: 100%;
		background: var(--accent);
		transition: width 0.2s linear;
	}
</style>
