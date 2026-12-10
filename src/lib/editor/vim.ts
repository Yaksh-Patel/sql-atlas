// Vim key bindings (chunk 12f), through @replit/codemirror-vim. The package is fetched the first
// time someone switches Vim on, so the workspace doesn't load it for everyone else.
import type { Extension } from '@codemirror/state';
import type { EditorView } from '@codemirror/view';

type VimModule = typeof import('@replit/codemirror-vim');

let loading: Promise<VimModule> | undefined;
let loaded: VimModule | undefined;

function load(): Promise<VimModule> {
	loading ??= import('@replit/codemirror-vim').then((m) => (loaded = m));
	return loading;
}

/** The Vim extension, with the mode line (-- INSERT --, pending keys, `:` and `/` prompts). */
export async function loadVim(): Promise<Extension> {
	const m = await load();
	return m.vim({ status: true });
}

/**
 * Whether Vim is in insert mode in this editor: `true` or `false` while Vim is on, `null` when
 * it is off (or its code hasn't loaded yet).
 */
export function vimInsertMode(view: EditorView): boolean | null {
	const state = loaded?.getCM(view)?.state.vim as { insertMode?: boolean } | undefined;
	return state ? state.insertMode === true : null;
}
