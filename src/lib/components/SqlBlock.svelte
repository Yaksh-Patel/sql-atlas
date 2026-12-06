<script lang="ts">
	// Read-only SQL with the editor's colours (solutions, alternatives, past submissions).
	import { highlightSql } from '#lib/sql-highlight.js';

	let { code, label }: { code: string; label?: string } = $props();
	const segs = $derived(highlightSql(code.replace(/\n+$/, '')));
</script>

<!-- One line on purpose: whitespace between the tags would show inside <pre>. Focusable so a
     keyboard user can scroll a long line sideways (WCAG 2.1.1; axe scrollable-region-focusable). -->
<!-- svelte-ignore a11y_no_noninteractive_tabindex -->
<pre class="sqlblock" tabindex="0" role="region" aria-label={label ?? 'SQL'}><code>{#each segs as s, i (i)}{#if s.cls}<span class={s.cls}>{s.text}</span>{:else}{s.text}{/if}{/each}</code></pre>

<style>
	.sqlblock {
		margin: 0;
		padding: 12px 14px;
		border: 1px solid var(--border-soft);
		border-radius: var(--radius-sm);
		background: var(--code-bg);
		font-size: 0.8rem;
		line-height: 1.65;
		color: var(--text);
		overflow-x: auto;
		tab-size: 4;
	}
	.sqlblock:focus-visible {
		outline-offset: -2px;
	}
</style>
