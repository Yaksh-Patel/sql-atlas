// Check as you type (chunk 12f): a short pause after typing, the engine parses and analyses the
// query without running it (engine/session.ts `checkInSchema`), and the first problem Postgres
// reports is underlined where it points. The engine skips the check whenever it is busy, so it
// never holds up Run; a skipped check keeps whatever was underlined before.
import { forEachDiagnostic, forceLinting, linter, type Diagnostic } from '@codemirror/lint';
import { StateEffect, type EditorState, type Extension, type Text } from '@codemirror/state';
import type { EditorView } from '@codemirror/view';
import { codeParts, plainHelp, type ErrorHelp } from '../errors/explain';

/** Wait this long after the last keystroke before checking. */
export const CHECK_DELAY_MS = 750;

/**
 * What the page's check returns: Postgres's first complaint (with what it means and what to try,
 * when the catalogue knows it: chunk 12h), `null` for none, `undefined` if skipped.
 */
export type CheckFn = (
	sql: string
) => Promise<{ message: string; position: number | null; help?: ErrorHelp | null } | null | undefined>;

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
			const help = out.help ?? null;
			return [
				{
					...at,
					severity: 'error',
					source: 'PostgreSQL',
					// The plain text is what screen readers and the lint panel get; the tooltip shows the
					// help with its code spans.
					message: help ? `${out.message}\n${plainHelp(help)}` : out.message,
					...(help ? { renderMessage: () => renderHelp(out.message, help) } : {})
				}
			];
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

/** The tooltip body: Postgres's message, then what it means and what to try (as in the Run box). */
export function renderHelp(message: string, help: ErrorHelp): HTMLElement {
	const box = document.createElement('div');
	box.className = 'cm-errorHelp';
	box.dataset.errorHelp = help.id;
	const msg = document.createElement('div');
	msg.className = 'cm-errorHelp-msg';
	msg.textContent = message;
	box.append(msg);
	for (const [label, text] of [
		['What it means', help.meaning],
		['Try', help.fix]
	]) {
		const p = document.createElement('p');
		const b = document.createElement('span');
		b.className = 'cm-errorHelp-label';
		b.textContent = `${label}: `;
		p.append(b);
		for (const part of codeParts(text)) {
			if (part.code) {
				const code = document.createElement('code');
				code.textContent = part.text;
				p.append(code);
			} else p.append(part.text);
		}
		box.append(p);
	}
	return box;
}
