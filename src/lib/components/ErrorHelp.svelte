<script lang="ts">
	// "Explain this error" (chunk 12h): what Postgres's message means and what to try, one line
	// each, under the message in the error box. Backtick spans in the text render as code.
	import { codeParts, type ErrorHelp } from '#lib/errors/explain.js';

	let { help }: { help: ErrorHelp } = $props();
</script>

{#snippet text(s: string)}{#each codeParts(s) as part, i (i)}{#if part.code}<code>{part.text}</code>{:else}{part.text}{/if}{/each}{/snippet}

<div class="help" data-error-help={help.id}>
	<p><span class="label">What it means:</span> {@render text(help.meaning)}</p>
	<p><span class="label">Try:</span> {@render text(help.fix)}</p>
</div>

<style>
	.help {
		display: grid;
		gap: 4px;
		margin-top: 4px;
		padding-top: 8px;
		border-top: 1px solid color-mix(in srgb, var(--fail) 25%, transparent);
		font-size: 0.84rem;
		line-height: 1.5;
		color: var(--text);
	}
	.label {
		font-weight: 600;
	}
	code {
		font-size: 0.86em;
	}
</style>
