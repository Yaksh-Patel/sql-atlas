// Coloured nested brackets (chunk 12f): each matched pair takes one of three colours by depth,
// so the end of a nested subquery is easy to find. Brackets come from the syntax tree, so those
// inside strings and comments are never counted. Unmatched brackets keep the plain colour
// (bracketMatching marks them red when the cursor is next to one).
import { syntaxTree } from '@codemirror/language';
import type { EditorState, Extension } from '@codemirror/state';
import { Decoration, ViewPlugin, type DecorationSet, type EditorView, type ViewUpdate } from '@codemirror/view';

/** How many colours the depths cycle through (`--syn-bracket-1` to `-3`). */
export const BRACKET_COLOURS = 3;

/** Past this many characters the query isn't a practice answer; skip the colouring. */
const MAX_DOC = 50_000;

const PAIRS: Record<string, string> = { ')': '(', ']': '[', '}': '{' };

/**
 * Every matched bracket with its nesting depth (0 for the outermost pair), in document order.
 * A closer that doesn't match the innermost open bracket is skipped, and so are open brackets
 * that never close.
 */
export function bracketDepths(state: EditorState): { from: number; depth: number }[] {
	if (state.doc.length > MAX_DOC) return [];
	const stack: { ch: string; from: number }[] = [];
	const out: { from: number; depth: number }[] = [];
	syntaxTree(state).iterate({
		enter(node) {
			const name = node.name;
			if (name === '(' || name === '[' || name === '{') {
				stack.push({ ch: name, from: node.from });
			} else if (name in PAIRS) {
				const top = stack.at(-1);
				if (!top || top.ch !== PAIRS[name]) return;
				stack.pop();
				out.push({ from: top.from, depth: stack.length }, { from: node.from, depth: stack.length });
			}
		}
	});
	return out.sort((a, b) => a.from - b.from);
}

const marks = Array.from({ length: BRACKET_COLOURS }, (_, i) =>
	Decoration.mark({ class: `cm-bracket cm-bracket-${i + 1}` })
);

function build(view: EditorView): DecorationSet {
	return Decoration.set(
		bracketDepths(view.state).map((b) => marks[b.depth % BRACKET_COLOURS].range(b.from, b.from + 1))
	);
}

/** Colours brackets by depth; style `.cm-bracket-1` to `-3` in the editor theme. */
export const colouredBrackets: Extension = ViewPlugin.fromClass(
	class {
		decorations: DecorationSet;
		constructor(view: EditorView) {
			this.decorations = build(view);
		}
		update(u: ViewUpdate) {
			if (u.docChanged || syntaxTree(u.startState) !== syntaxTree(u.state)) this.decorations = build(u.view);
		}
	},
	{ decorations: (v) => v.decorations }
);
