<script lang="ts">
	// The site's empty-state voice (chunk 21b), first used by the 404: the query that found
	// nothing, then "(0 rows)" a beat later, as a result would arrive. Decorative: the heading
	// and text beside it carry the meaning, so the whole thing is aria-hidden.
	import { highlightSql } from '#lib/sql-highlight.js';

	let { sql }: { sql: string } = $props();
	const segs = $derived(highlightSql(sql));
</script>

<div class="zero-rows" data-zero-rows aria-hidden="true">
	<pre class="query">{#each segs as s, i (i)}{#if s.cls}<span class={s.cls}>{s.text}</span
			>{:else}{s.text}{/if}{/each}</pre>
	<p class="rows">(0 rows)</p>
</div>

<style>
	.query {
		margin: 0;
		padding: 14px 18px;
		border-radius: var(--radius);
		background: var(--code-bg);
		border: 1px solid var(--border-soft);
		font-size: 0.84rem;
		line-height: 1.6;
		text-align: left;
		white-space: pre-wrap;
		word-break: break-word;
		animation: rise var(--dur-entry) var(--ease) backwards;
	}
	.rows {
		margin: 8px 0 0 4px;
		font-family: var(--font-mono);
		font-size: 0.78rem;
		text-align: left;
		color: var(--text-muted);
		/* The result arrives just after the query. */
		animation: rise var(--dur-entry) var(--ease) 220ms backwards;
	}
	@keyframes rise {
		from {
			opacity: 0;
			transform: translateY(4px);
		}
	}
</style>
