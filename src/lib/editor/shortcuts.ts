/**
 * The editor's keyboard shortcuts, for the shortcuts sheet. Keys use CodeMirror's notation
 * (`Mod` = ⌘ on macOS, Ctrl elsewhere); `keyLabel` turns them into what to press.
 * Keep in step with the keymaps in SqlEditor.svelte.
 */

export interface Shortcut {
	/** One or more alternative key combos, or a mouse gesture written in words. */
	keys: string[];
	does: string;
}

export const SHORTCUTS: { group: string; items: Shortcut[] }[] = [
	{
		group: 'Run and submit',
		items: [
			{ keys: ['Mod-Enter'], does: 'Run on the example (only the selection, when there is one)' },
			{ keys: ['Mod-Shift-Enter'], does: 'Submit: check the whole query against every test' }
		]
	},
	{
		group: 'Find',
		items: [
			{ keys: ['Mod-f'], does: 'Find' },
			{ keys: ['Mod-Alt-f'], does: 'Find and replace' },
			{ keys: ['Enter', 'Shift-Enter'], does: 'Next / previous match (in the find box)' },
			{ keys: ['Mod-Alt-g'], does: 'Go to line' }
		]
	},
	{
		group: 'Multiple cursors',
		items: [
			{ keys: ['Mod-d'], does: 'Add the next occurrence of the selection' },
			{ keys: ['Mod-Shift-l'], does: 'Select every occurrence' },
			{ keys: ['Alt-click'], does: 'Add a cursor' },
			{ keys: ['Mod-Alt-ArrowUp', 'Mod-Alt-ArrowDown'], does: 'Add a cursor above / below' },
			{ keys: ['Shift-Alt-drag'], does: 'Box (column) selection' },
			{ keys: ['Escape'], does: 'Back to one cursor' }
		]
	},
	{
		group: 'Editing',
		items: [
			{ keys: ['Ctrl-Space'], does: 'Suggest tables, columns, keywords and functions' },
			{ keys: ['Tab'], does: 'Next argument in a function suggestion; else indent' },
			{ keys: ['Mod-/'], does: 'Comment or uncomment lines' },
			{ keys: ['Alt-ArrowUp', 'Alt-ArrowDown'], does: 'Move line up / down' },
			{ keys: ['Shift-Alt-ArrowUp', 'Shift-Alt-ArrowDown'], does: 'Copy line up / down' },
			{ keys: ['Mod-Shift-k'], does: 'Delete line' },
			{ keys: ['Mod-[', 'Mod-]'], does: 'Outdent / indent' },
			{ keys: ['Mod-z', 'Mod-Shift-z'], does: 'Undo / redo' }
		]
	},
	{
		group: 'Format and view',
		items: [
			{ keys: ['Shift-Alt-f'], does: 'Format SQL (one undo puts it back)' },
			{ keys: ['Alt-z'], does: 'Wrap long lines on or off' }
		]
	},
	{
		group: 'Problem',
		items: [{ keys: ['Shift-Alt-s'], does: 'Bookmark this problem, or remove the bookmark' }]
	},
	{
		// Not editor keys, but the workspace's keyboard paths (chunk 11).
		group: 'Keyboard only',
		items: [
			{ keys: ['Escape Tab', 'Escape Shift-Tab'], does: 'Leave the editor (Tab alone indents; in Vim too)' },
			{ keys: ['ArrowLeft', 'ArrowRight'], does: 'Previous / next tab, on a tab' },
			{ keys: ['ArrowLeft', 'ArrowRight', 'ArrowUp', 'ArrowDown'], does: 'Move a focused pane divider (Shift: bigger steps)' },
			{ keys: ['Home', 'End'], does: 'First / last tab, or a divider to its limit' },
			{ keys: ['Enter'], does: 'Reset a focused divider' }
		]
	}
];

const MAC: Record<string, string> = { Mod: '⌘', Alt: '⌥', Shift: '⇧', Ctrl: '⌃' };
const OTHER: Record<string, string> = { Mod: 'Ctrl', Alt: 'Alt', Shift: 'Shift', Ctrl: 'Ctrl' };
const KEYS: Record<string, string> = {
	Enter: '↵',
	ArrowUp: '↑',
	ArrowDown: '↓',
	ArrowLeft: '←',
	ArrowRight: '→',
	Escape: 'Esc',
	Space: 'Space',
	Tab: 'Tab',
	click: 'click',
	drag: 'drag'
};

/** `Mod-Shift-Enter` → `⌘⇧↵` on macOS, `Ctrl+Shift+↵` elsewhere. `Escape Tab` → `Esc Tab`. */
export function keyLabel(combo: string, mac: boolean): string {
	return combo
		.split(' ')
		.map((step) => {
			const parts = step.split('-');
			const key = parts.pop()!;
			const name = KEYS[key] ?? (key.length === 1 ? key.toUpperCase() : key);
			const mods = parts.map((m) => (mac ? MAC : OTHER)[m] ?? m);
			if (key === 'click' || key === 'drag') return `${mods.join(mac ? '' : '+')} ${name}`;
			return mac ? [...mods, name].join('') : [...mods, name].join('+');
		})
		.join(' ');
}
