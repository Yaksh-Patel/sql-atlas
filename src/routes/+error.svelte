<script lang="ts">
	import { resolve } from '$app/paths';
	import PageMeta from '#lib/components/PageMeta.svelte';
	import { page } from '$app/state';

	const notFound = $derived(page.status === 404);
</script>

<PageMeta
	title="{notFound ? 'Not found' : 'Error'} · SQL Atlas"
	description="This page isn't part of SQL Atlas, a free PostgreSQL practice site."
	noindex
	canonical={false}
/>

<section class="wrap wrap--read err">
	<pre class="query" aria-hidden="true"><span class="k">SELECT</span> * <span class="k"
			>FROM</span
		> pages <span class="k">WHERE</span> path = <span class="s">'{page.url.pathname}'</span>;</pre>
	<p class="rows" aria-hidden="true">(0 rows)</p>
	<span class="kicker">{page.status}</span>
	<h1>{notFound ? 'No such page' : 'Something went wrong'}</h1>
	<p class="lede">
		{notFound
			? "That link doesn't match any page here. It may have moved, or the address has a typo."
			: (page.error?.message ?? 'An unexpected error happened.')}
	</p>
	<div class="actions">
		<a class="btn btn--primary" href={`${resolve('/problems')}/`}>Browse problems</a>
		<a class="btn" href={resolve('/')}>Home</a>
	</div>
</section>

<style>
	.err {
		padding-top: 88px;
		padding-bottom: 96px;
	}
	.query {
		padding: 14px 18px;
		border-radius: var(--radius);
		background: var(--code-bg);
		border: 1px solid var(--border-soft);
		font-size: 0.84rem;
		white-space: pre-wrap;
		word-break: break-all;
	}
	.k {
		color: var(--syn-keyword);
		font-weight: 500;
	}
	.s {
		color: var(--syn-string);
	}
	.rows {
		margin: 8px 0 36px 4px;
		font-family: var(--font-mono);
		font-size: 0.78rem;
		color: var(--text-muted);
	}
	h1 {
		margin: 10px 0 14px;
		font-size: 2.4rem;
	}
	.lede {
		color: var(--text-muted);
		max-width: var(--measure);
	}
	.actions {
		display: flex;
		gap: 12px;
		margin-top: 28px;
	}
</style>
