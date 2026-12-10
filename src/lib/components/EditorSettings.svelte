<script lang="ts">
	// The editor's settings menu (chunk 12f): a gear in the editor toolbar that opens a small
	// panel of on/off switches. Open/close rules follow MultiSelect: Escape closes and returns
	// focus to the gear, as do a press outside and Tab out of the panel.
	import { fly } from 'svelte/transition';
	import { ms } from '#lib/motion.js';
	import type { EditorSettings } from '#lib/prefs.js';

	let {
		settings,
		onchange
	}: {
		settings: EditorSettings;
		onchange: (key: keyof EditorSettings, on: boolean) => void;
	} = $props();

	const ITEMS: { key: keyof EditorSettings; label: string; hint: string }[] = [
		{
			key: 'check',
			label: 'Check as you type',
			hint: 'After a pause, underlines what Postgres would reject, without running the query'
		},
		{ key: 'brackets', label: 'Coloured brackets', hint: 'Each nesting depth gets its own colour' },
		{ key: 'guides', label: 'Indentation guides', hint: 'Faint lines at each indent level' },
		{ key: 'vim', label: 'Vim key bindings', hint: 'Esc for normal mode; Esc then Tab leaves the editor' }
	];

	let open = $state(false);
	let root: HTMLElement | undefined = $state();
	let button: HTMLButtonElement | undefined = $state();
	const id = $props.id();

	function close(refocus = false) {
		if (!open) return;
		open = false;
		if (refocus) button?.focus();
	}
	function onWindowPointer(e: PointerEvent) {
		if (open && root && !root.contains(e.target as Node)) close();
	}
</script>

<svelte:window onpointerdown={onWindowPointer} />

<div
	class="es"
	bind:this={root}
	onkeydown={(e) => {
		if (e.key === 'Escape' && open) {
			e.stopPropagation();
			close(true);
		}
	}}
	onfocusout={(e) => {
		const to = e.relatedTarget as Node | null;
		if (open && root && to && !root.contains(to)) close();
	}}
	role="presentation"
>
	<button
		bind:this={button}
		type="button"
		class="icon"
		title="Editor settings"
		aria-expanded={open}
		aria-controls="{id}-panel"
		onclick={() => (open = !open)}
		data-editor-settings
	>
		<span class="visually-hidden">Editor settings</span>
		<svg viewBox="0 0 16 16" aria-hidden="true"
			><circle cx="8" cy="8" r="2.1" /><path
				d="M8 1.75v1.6M8 12.65v1.6M14.25 8h-1.6M3.35 8h-1.6M12.42 3.58l-1.13 1.13M4.71 11.29l-1.13 1.13M12.42 12.42l-1.13-1.13M4.71 4.71 3.58 3.58"
			/><circle cx="8" cy="8" r="4.6" /></svg
		>
	</button>

	{#if open}
		<div
			class="panel"
			id="{id}-panel"
			role="group"
			aria-label="Editor settings"
			transition:fly={{ y: -6, duration: ms(140) }}
			data-editor-settings-panel
		>
			<p class="head" aria-hidden="true">Editor</p>
			<ul>
				{#each ITEMS as item (item.key)}
					<li>
						<label>
							<input
								type="checkbox"
								role="switch"
								checked={settings[item.key]}
								onchange={(e) => onchange(item.key, e.currentTarget.checked)}
								aria-labelledby="{id}-{item.key}-label"
								aria-describedby="{id}-{item.key}"
								data-setting={item.key}
							/>
							<span class="text">
								<span class="label" id="{id}-{item.key}-label">{item.label}</span>
								<span class="hint" id="{id}-{item.key}">{item.hint}</span>
							</span>
						</label>
					</li>
				{/each}
			</ul>
		</div>
	{/if}
</div>

<style>
	.es {
		position: relative;
	}
	.icon {
		display: grid;
		place-items: center;
		width: 30px;
		height: 30px;
		border: 1px solid transparent;
		border-radius: var(--radius-sm);
		background: none;
		color: var(--text-muted);
		cursor: pointer;
	}
	.icon:hover,
	.icon[aria-expanded='true'] {
		border-color: var(--border);
		color: var(--accent);
	}
	svg {
		width: 16px;
		height: 16px;
		fill: none;
		stroke: currentColor;
		stroke-width: 1.4;
		stroke-linecap: round;
	}
	.panel {
		position: absolute;
		top: calc(100% + 6px);
		right: 0;
		z-index: 30;
		width: 300px;
		padding: 8px;
		border: 1px solid var(--border);
		border-radius: var(--radius);
		background: var(--surface);
		box-shadow: 0 18px 44px -18px var(--shadow);
	}
	.head {
		padding: 4px 8px 6px;
		font-size: 0.72rem;
		font-weight: 600;
		letter-spacing: 0.06em;
		text-transform: uppercase;
		color: var(--text-faint);
	}
	ul {
		list-style: none;
	}
	label {
		display: flex;
		align-items: flex-start;
		gap: 10px;
		padding: 7px 8px;
		border-radius: var(--radius-sm);
		cursor: pointer;
	}
	label:hover {
		background: var(--bg-alt);
	}
	input[type='checkbox'] {
		width: 15px;
		height: 15px;
		margin-top: 2px;
		cursor: pointer;
		accent-color: var(--accent);
		flex: none;
	}
	.text {
		display: grid;
		gap: 2px;
	}
	.label {
		font-size: 0.86rem;
		color: var(--text);
	}
	.hint {
		font-size: 0.76rem;
		color: var(--text-muted);
		line-height: 1.4;
	}
</style>
