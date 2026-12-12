<script lang="ts">
	// One pill per test, ticking in as a submission runs. Hidden tests stay nameless until one
	// fails (the verdict names it). On Accepted (`celebrate`, chunk 21c) the pills flip to solid
	// green one after another, 40 ms apart.
	import type { TestState } from '#lib/verdict.js';

	let { states, celebrate = false }: { states: TestState[]; celebrate?: boolean } = $props();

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

<div class="strip" class:celebrate role="list" aria-label="Tests: {passed} of {states.length} passed{slow ? `, ${slow} right but too slow` : ''}">
	{#each states as s, i (i)}
		<span
			class="t t--{s}"
			role="listitem"
			data-state={s}
			style:--i={i}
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
	/* Accepted: each pill turns edge-on, comes back solid green, 40 ms after the one before. */
	.celebrate {
		perspective: 300px;
	}
	.celebrate .t--passed {
		background: var(--pass);
		color: var(--on-pass);
		animation: flip 0.34s calc(80ms + var(--i) * 40ms) var(--ease) backwards;
	}
	@keyframes flip {
		0% {
			transform: rotateX(0);
			background: var(--pass-soft);
			color: var(--pass);
		}
		49.9% {
			background: var(--pass-soft);
			color: var(--pass);
		}
		50% {
			transform: rotateX(90deg);
			background: var(--pass);
			color: var(--on-pass);
		}
		75% {
			transform: rotateX(-14deg) scale(1.08);
		}
		100% {
			transform: none;
		}
	}
	.celebrate .count {
		color: var(--pass);
		font-weight: 600;
	}
	.count {
		margin-left: 4px;
		font-family: var(--font-mono);
		font-size: 0.74rem;
		color: var(--text-muted);
	}
</style>
