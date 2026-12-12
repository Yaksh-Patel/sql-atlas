import { reducedMotion } from './motion.js';

/** The value shown at progress `p` (0…1) of a count up to `to`: eased out, so it slows at the end. */
export const countAt = (to: number, p: number) => to * (1 - (1 - Math.min(1, Math.max(0, p))) ** 3);

/**
 * A Svelte action that counts a number up from 0 (chunk 21c: Accepted's "7 / 7 tests" and
 * "19 ms"). It writes the node's text each frame; put the final value in the markup too, so the
 * page reads right before and without it, and keep the node `aria-hidden` with the real text
 * beside it for screen readers. Under reduced motion it leaves the text alone.
 */
export function countUp(
	node: HTMLElement,
	{ to, format = (v: number) => String(Math.round(v)), duration = 400, delay = 0 }: {
		to: number;
		/** How to write the value; `done` is true for the last frame (the exact value). */
		format?: (v: number, done: boolean) => string;
		duration?: number;
		delay?: number;
	}
) {
	if (reducedMotion() || to <= 0) return {};
	let frame = 0;
	const start = performance.now() + delay;
	node.textContent = format(0, false);
	const step = (now: number) => {
		const p = (now - start) / duration;
		node.textContent = p >= 1 ? format(to, true) : format(countAt(to, p), false);
		if (p < 1) frame = requestAnimationFrame(step);
	};
	frame = requestAnimationFrame(step);
	return {
		destroy() {
			cancelAnimationFrame(frame);
		}
	};
}
