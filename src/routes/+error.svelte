<script lang="ts">
	import { resolve } from '$app/paths';
	import PageMeta from '#lib/components/PageMeta.svelte';
	import ZeroRows from '#lib/components/ZeroRows.svelte';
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
	<div class="zero">
		<ZeroRows sql={`SELECT * FROM pages WHERE path = '${page.url.pathname.replace(/'/g, "''")}';`} />
	</div>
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
	.zero {
		margin-bottom: 36px;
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
