<script lang="ts">
	// Shown instead of the workspace below 1024 px or on touch-only devices (PRODUCT.md →
	// Supported devices). The parent decides visibility with CSS, so there's no flash.
	import { resolve } from '$app/paths';

	let copied = $state(false);
	async function copy() {
		try {
			await navigator.clipboard.writeText(location.href);
			copied = true;
			setTimeout(() => (copied = false), 2000);
		} catch {
			// Clipboard blocked: the address bar still has the link.
		}
	}
</script>

<section class="notice" aria-labelledby="desktop-only">
	<svg viewBox="0 0 48 48" aria-hidden="true"
		><rect x="6" y="9" width="36" height="24" rx="3" /><path d="M18 39h12M24 33v6" /></svg
	>
	<h1 id="desktop-only">SQL Atlas is built for desktop browsers</h1>
	<p>
		The editor sits beside the question and needs a window at least 1024 pixels wide. Open this link
		on a computer.
	</p>
	<div class="actions">
		<button type="button" class="btn btn--primary" onclick={copy}>
			{copied ? 'Link copied' : 'Copy link'}
		</button>
		<a class="btn" href={`${resolve('/problems')}/`}>All problems</a>
	</div>
</section>

<style>
	.notice {
		max-width: 460px;
		margin: 0 auto;
		padding: 72px 28px;
		text-align: center;
	}
	svg {
		width: 56px;
		height: 56px;
		margin: 0 auto 20px;
		fill: none;
		stroke: var(--accent);
		stroke-width: 2;
		stroke-linecap: round;
	}
	h1 {
		font-size: 1.5rem;
		margin-bottom: 12px;
	}
	p {
		color: var(--text-muted);
	}
	.actions {
		display: flex;
		justify-content: center;
		gap: 10px;
		margin-top: 26px;
	}
</style>
