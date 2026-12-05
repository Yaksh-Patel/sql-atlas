<script lang="ts">
	// The editor's keyboard shortcuts in a modal dialog (Escape or a click outside closes it).
	import { SHORTCUTS, keyLabel } from '#lib/editor/shortcuts.js';

	let { mac }: { mac: boolean } = $props();
	let dialog: HTMLDialogElement | undefined = $state();

	export function open(): void {
		dialog?.showModal();
	}
	function backdrop(e: MouseEvent) {
		if (e.target === dialog) dialog?.close();
	}
</script>

<dialog bind:this={dialog} class="sheet" aria-labelledby="sheet-h" onclick={backdrop} data-shortcuts>
	<div class="inner">
		<div class="head">
			<h2 id="sheet-h">Keyboard shortcuts</h2>
			<button type="button" class="close" aria-label="Close" onclick={() => dialog?.close()}>×</button>
		</div>
		<div class="groups">
			{#each SHORTCUTS as g (g.group)}
				<section>
					<h3>{g.group}</h3>
					<dl>
						{#each g.items as it (it.does)}
							<dt>
								{#each it.keys as k, i (k)}{#if i}<span class="or">/</span>{/if}<kbd>{keyLabel(k, mac)}</kbd
									>{/each}
							</dt>
							<dd>{it.does}</dd>
						{/each}
					</dl>
				</section>
			{/each}
		</div>
		<p class="foot">Hover a table, column or function name in the editor to see what it is.</p>
	</div>
</dialog>

<style>
	.sheet {
		/* base.css zeroes margins; a modal dialog centres itself with auto margins. */
		margin: auto;
		width: min(880px, calc(100vw - 48px));
		max-height: calc(100vh - 96px);
		padding: 0;
		border: 1px solid var(--border);
		border-radius: var(--radius-lg);
		background: var(--surface);
		color: var(--text);
		box-shadow: 0 24px 60px -20px var(--shadow);
	}
	.sheet::backdrop {
		background: rgba(8, 12, 14, 0.45);
		backdrop-filter: blur(2px);
	}
	.sheet[open] {
		animation: pop 0.18s var(--ease);
	}
	@keyframes pop {
		from {
			opacity: 0;
			transform: translateY(8px) scale(0.98);
		}
	}
	@media (prefers-reduced-motion: reduce) {
		.sheet[open] {
			animation: none;
		}
	}
	.inner {
		padding: 22px 26px 18px;
	}
	.head {
		display: flex;
		align-items: center;
		justify-content: space-between;
		margin-bottom: 14px;
	}
	h2 {
		font-size: 1.2rem;
	}
	.close {
		width: 30px;
		height: 30px;
		border: 1px solid transparent;
		border-radius: var(--radius-sm);
		background: none;
		color: var(--text-muted);
		font-size: 1.3rem;
		line-height: 1;
		cursor: pointer;
	}
	.close:hover {
		border-color: var(--border);
		color: var(--text);
	}
	.groups {
		columns: 2;
		column-gap: 32px;
	}
	section {
		break-inside: avoid;
		margin-bottom: 18px;
	}
	h3 {
		margin-bottom: 8px;
		font-family: var(--font-mono);
		font-size: 0.72rem;
		font-weight: 500;
		letter-spacing: 0.08em;
		text-transform: uppercase;
		color: var(--accent);
	}
	dl {
		display: grid;
		grid-template-columns: 8.5rem minmax(0, 1fr);
		gap: 6px 14px;
		align-items: baseline;
		margin: 0;
	}
	dt {
		display: flex;
		flex-wrap: wrap;
		gap: 3px;
		align-items: baseline;
		white-space: nowrap;
	}
	dd {
		margin: 0;
		font-size: 0.84rem;
		color: var(--text-muted);
	}
	kbd {
		padding: 1px 6px;
		border: 1px solid var(--border);
		border-bottom-width: 2px;
		border-radius: 4px;
		background: var(--surface-2);
		font-family: var(--font-body);
		font-size: 0.76rem;
		letter-spacing: 0.04em;
		color: var(--text);
	}
	.or {
		color: var(--text-faint);
		font-size: 0.76rem;
	}
	.foot {
		margin-top: 4px;
		padding-top: 12px;
		border-top: 1px solid var(--border-soft);
		font-size: 0.82rem;
		color: var(--text-faint);
	}
</style>
