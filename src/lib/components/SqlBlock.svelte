<script lang="ts">
	// Read-only SQL with the editor's colours (solutions, alternatives, past submissions).
	import { highlightSql } from '#lib/sql-highlight.js';

	let { code, label }: { code: string; label?: string } = $props();
	const segs = $derived(highlightSql(code.replace(/\n+$/, '')));
</script>

<!-- One line on purpose: whitespace between the tags would show inside <pre>. -->
<pre class="sqlblock" aria-label={label}><code>{#each segs as s, i (i)}{#if s.cls}<span class={s.cls}>{s.text}</span>{:else}{s.text}{/if}{/each}</code></pre>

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
</style>
