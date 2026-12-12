<script lang="ts">
	// One table's columns, types and keys. With `oninsert`, clicking the table or a column name
	// inserts it into the editor at the cursor.
	import { shortType } from '#lib/pgtypes.js';
	import type { TableInfo } from '#lib/problems/types.js';

	let {
		table,
		rows,
		oninsert
	}: { table: TableInfo; rows?: number; oninsert?: (name: string) => void } = $props();
</script>

<div class="card">
	<div class="head">
		{#if oninsert}
			<button type="button" class="name ins" title="Insert {table.name} at the cursor" onclick={() => oninsert(table.name)}
				>{table.name}</button
			>
		{:else}
			<span class="name">{table.name}</span>
		{/if}
		{#if rows !== undefined}<span class="rows">{rows} sample {rows === 1 ? 'row' : 'rows'}</span>{/if}
	</div>
	<ul>
		{#each table.columns as c (c.name)}
			<li>
				{#if oninsert}
					<button type="button" class="col ins" title="Insert {c.name} at the cursor" onclick={() => oninsert(c.name)}
						>{c.name}</button
					>
				{:else}
					<span class="col">{c.name}</span>
				{/if}
				<span class="type" title={c.type}>{shortType(c.type)}</span>
				<span class="keys">
					{#if c.pk}<abbr class="key key--pk" title="Primary key">PK</abbr>{/if}
					{#if c.ref}<span class="key key--fk" title="Foreign key to {c.ref}">→ {c.ref}</span>{/if}
				</span>
			</li>
		{/each}
	</ul>
</div>

<style>
	.card {
		border: 1px solid var(--border);
		border-radius: var(--radius-sm);
		background: var(--surface);
		box-shadow: var(--card-depth);
		overflow: hidden;
		font-family: var(--font-mono);
		font-size: 0.8rem;
	}
	.head {
		display: flex;
		align-items: baseline;
		justify-content: space-between;
		gap: 12px;
		padding: 7px 12px;
		background: var(--bg-alt);
		border-bottom: 1px solid var(--border-soft);
	}
	.name {
		font-weight: 600;
		color: var(--syn-function);
	}
	.rows {
		font-size: 0.7rem;
		color: var(--text-muted);
	}
	ul {
		list-style: none;
		padding: 4px 0;
	}
	li {
		display: grid;
		grid-template-columns: minmax(110px, auto) 1fr auto;
		gap: 14px;
		align-items: baseline;
		padding: 3px 12px;
	}
	.type {
		color: var(--syn-keyword);
	}
	.ins {
		justify-self: start;
		margin: -1px -4px;
		padding: 1px 4px;
		border: 0;
		border-radius: 4px;
		background: none;
		font: inherit;
		color: inherit;
		text-align: left;
		cursor: copy;
	}
	.name.ins {
		font-weight: 600;
		color: var(--syn-function);
	}
	.ins:hover {
		background: var(--accent-soft);
		color: var(--accent);
	}
	.keys {
		display: flex;
		gap: 6px;
		justify-self: end;
	}
	.key {
		padding: 0 6px;
		border-radius: 4px;
		font-size: 0.68rem;
		text-decoration: none;
		line-height: 1.6;
	}
	.key--pk {
		color: var(--medium);
		background: var(--medium-soft);
	}
	.key--fk {
		color: var(--accent);
		background: var(--accent-soft);
	}
</style>
