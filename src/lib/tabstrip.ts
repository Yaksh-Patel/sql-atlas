/**
 * A tab strip's sliding underline and edge fades (chunk 21b), as a Svelte action on the
 * `role="tablist"` element: `use:tabstrip={selectedId}`.
 *
 * It writes the selected tab's offset and width to `--ink-x` / `--ink-w` and sets
 * `data-ink` ("on" once placed, "slide" a frame later so the first placement doesn't animate);
 * the strip's CSS draws one underline from those and hides the per-tab underline it shows
 * before hydration. `data-fade-l` / `data-fade-r` say there is more of the strip to that side
 * (the strip scrolls sideways when the pane is narrow). The motion itself is CSS, so the
 * reduced-motion block in base.css turns it off.
 */
export function tabstrip(node: HTMLElement, _selected: unknown) {
	let frame = 0;

	function place() {
		const on = node.querySelector<HTMLElement>('[role="tab"][aria-selected="true"]');
		if (on) {
			node.style.setProperty('--ink-x', `${on.offsetLeft}px`);
			node.style.setProperty('--ink-w', `${on.offsetWidth}px`);
			if (!node.dataset.ink) {
				node.dataset.ink = 'on';
				frame = requestAnimationFrame(() => (node.dataset.ink = 'slide'));
			}
		}
		edges();
	}

	function edges() {
		const { scrollLeft, scrollWidth, clientWidth } = node;
		toggle('fadeL', scrollLeft > 1);
		toggle('fadeR', scrollLeft + clientWidth < scrollWidth - 1);
	}

	function toggle(key: 'fadeL' | 'fadeR', on: boolean) {
		if (on) node.dataset[key] = '';
		else delete node.dataset[key];
	}

	// The strip and every tab: a pane resize, a label swap (short labels in a narrow pane), a
	// count badge or the web font arriving all move the underline.
	const ro = new ResizeObserver(place);
	ro.observe(node);
	for (const tab of node.querySelectorAll('[role="tab"]')) ro.observe(tab);
	node.addEventListener('scroll', edges, { passive: true });
	place();

	return {
		update() {
			// After this update's attributes land (aria-selected moves in the same flush).
			queueMicrotask(place);
		},
		destroy() {
			cancelAnimationFrame(frame);
			ro.disconnect();
			node.removeEventListener('scroll', edges);
		}
	};
}
