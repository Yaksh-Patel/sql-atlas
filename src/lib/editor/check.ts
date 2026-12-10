// Check as you type (chunk 12f): a short pause after typing, the engine parses and analyses the
// query without running it (engine/session.ts `checkInSchema`), and the first problem Postgres
// reports is underlined where it points. The engine skips the check whenever it is busy, so it
// never holds up Run; a skipped check keeps whatever was underlined before.
import { forEachDiagnostic, forceLinting, linter, type Diagnostic } from '@codemirror/lint';
import { StateEffect, type EditorState, type Extension, type Text } from '@codemirror/state';
import type { EditorView } from '@codemirror/view';

/** Wait this long after the last keystroke before checking. */
export const CHECK_DELAY_MS = 750;

/** What the page's check returns: Postgres's first complaint, `null` for none, `undefined` if skipped. */
export type CheckFn = (
	sql: string
) => Promise<{ message: string; position: number | null } | null | undefined>;

/**
 * The text to underline for an error at Postgres's 1-based `position`: the word (or quoted name)
 * starting there, or one character. Past the end ("syntax error at end of input") it marks the
 * last character typed. Null when there is no position or nothing to mark.
 */
export function errorRange(doc: Text, position: number | null): { from: number; to: number } | null {
	if (position === null || !Number.isInteger(position) || position < 1 || doc.length === 0) return null;
	const from = Math.min(position - 1, doc.length);
	if (from >= doc.length) {
		// End of input: back up over trailing whitespace to the last real character.
		const text = doc.toString();
		let end = text.length;
		while (end > 0 && /\s/.test(text[end - 1])) end--;
		if (end === 0) return null;
		return { from: end - 1, to: end };
	}
	const line = doc.lineAt(from);
	// A position at a line break: mark the character before it, not the break.
	if (from === line.to) return from > line.from ? { from: from - 1, to: from } : null;
	const word = doc.sliceString(from, line.to).match(/^(?:"(?:[^"]|"")*"|[\w$]+)/);
	return { from, to: from + (word ? word[0].length : 1) };
}

function current(state: EditorState): Diagnostic[] {
	const out: Diagnostic[] = [];
	forEachDiagnostic(state, (d, from, to) => out.push({ ...d, from, to }));
	return out;
}

/** The linter for `check`. Read `check` through a getter so the page can swap it freely. */
export function sqlCheck(check: () => CheckFn | undefined): Extension {
	return linter(
		async (view) => {
			const fn = check();
			if (!fn) return [];
			const state = view.state;
			const out = await fn(state.doc.toString());
			// Skipped (engine busy): keep what is shown. The linter drops the answer anyway if the
			// text changed meanwhile.
			if (out === undefined) return current(view.state);
			if (out === null) return [];
			const at = errorRange(state.doc, out.position);
			if (!at) return [];
			return [{ ...at, severity: 'error', source: 'PostgreSQL', message: out.message }];
		},
		{
			delay: CHECK_DELAY_MS,
			needsRefresh: (u) => u.transactions.some((tr) => tr.effects.some((e) => e.is(recheckEffect)))
		}
	);
}

const recheckEffect = StateEffect.define<null>();

/**
 * Checks again now, even though the text hasn't changed (the linter only reruns on edits, and
 * `forceLinting` alone only hurries a check that is already waiting).
 */
export function recheck(view: EditorView): void {
	view.dispatch({ effects: recheckEffect.of(null) });
	forceLinting(view);
}
