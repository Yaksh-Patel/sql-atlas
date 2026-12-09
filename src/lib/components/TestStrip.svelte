<script lang="ts">
	// One pill per test, ticking in as a submission runs. Hidden tests stay nameless until one
	// fails (the verdict names it).
	import type { TestState } from '#lib/verdict.js';

	let { states }: { states: TestState[] } = $props();

	const ICON: Record<TestState, string> = {
		pending: '',
		running: '',
		checking: '',
		passed: '✓',
		slow: '✓',
		failed: '✗',
		skipped: '–'
	};
	const SAY: Record<TestState, string> = {
		pending: 'not run',
		running: 'running',
		checking: 'past the time limit, running again with more time',
		passed: 'passed',
		slow: 'right output, but past the time limit',
		failed: 'failed',
		skipped: 'not run (an earlier test failed)'
	};
	const passed = $derived(states.filter((s) => s === 'passed').length);
	const slow = $derived(states.filter((s) => s === 'slow').length);
</script>

<div class="strip" role="list" aria-label="Tests: {passed} of {states.length} passed{slow ? `, ${slow} right but too slow` : ''}">
	{#each states as s, i (i)}
		<span
			class="t t--{s}"
			role="listitem"
			data-state={s}
			title="Test {i + 1}{i === 0 ? ' (example)' : ''}: {SAY[s]}"
		>
			<span class="visually-hidden">Test {i + 1}{i === 0 ? ', the example' : ''}: {SAY[s]}</span>
			<span aria-hidden="true">{i + 1}</span>
			{#if ICON[s]}<span class="i" aria-hidden="true">{ICON[s]}</span>{/if}
			{#if s === 'running' || s === 'checking'}<span class="spin" aria-hidden="true"></span>{/if}
		</span>
	{/each}
	<span class="count" aria-hidden="true">{passed}/{states.length}</span>
</div>

<style>
	.strip {
		display: flex;
		flex-wrap: wrap;
		align-items: center;
		gap: 6px;
	}
	.t {
		display: inline-flex;
		align-items: center;
		gap: 5px;
		height: 26px;
		padding: 0 9px;
		border: 1px solid var(--border);
		border-radius: 999px;
		font-family: var(--font-mono);
		font-size: 0.74rem;
		color: var(--text-faint);
		transition:
			background-color 0.18s var(--ease),
			border-color 0.18s var(--ease),
			color 0.18s var(--ease),
			transform 0.18s var(--ease);
	}
	.t--running {
		border-color: var(--accent);
		color: var(--accent);
	}
	.t--passed {
		border-color: transparent;
		background: var(--pass-soft);
		color: var(--pass);
		animation: pop 0.22s var(--ease);
	}
	.t--failed {
		border-color: transparent;
		background: var(--fail-soft);
		color: var(--fail);
		animation: pop 0.22s var(--ease);
	}
	.t--checking {
		border-color: var(--warn);
		color: var(--warn);
	}
	.t--slow {
		border-color: transparent;
		background: var(--warn-soft);
		color: var(--warn);
		animation: pop 0.22s var(--ease);
	}
	.t--skipped {
		border-style: dashed;
	}
	.i {
		font-weight: 700;
	}
	@keyframes pop {
		from {
			transform: scale(0.85);
		}
	}
	.spin {
		width: 9px;
		height: 9px;
		border: 1.5px solid currentColor;
		border-right-color: transparent;
		border-radius: 50%;
		animation: spin 0.7s linear infinite;
	}
	@keyframes spin {
		to {
			transform: rotate(360deg);
		}
	}
	@media (prefers-reduced-motion: reduce) {
		.t {
			animation: none !important;
		}
		.spin {
			animation-duration: 2s;
		}
	}
	.count {
		margin-left: 4px;
		font-family: var(--font-mono);
		font-size: 0.74rem;
		color: var(--text-muted);
	}
</style>
