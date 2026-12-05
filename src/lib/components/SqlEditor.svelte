<script lang="ts">
	// The SQL editor: CodeMirror 6 with the PostgreSQL dialect, autocomplete for this problem's
	// tables and columns, and colours from the theme tokens (CSS variables, so a theme switch
	// needs no reconfiguration). Mod-Enter runs; Mod-Shift-Enter submits.
	import { onMount } from 'svelte';
	import {
		autocompletion,
		closeBrackets,
		closeBracketsKeymap,
		completionKeymap,
		insertBracket,
		type Completion,
		type CompletionContext
	} from '@codemirror/autocomplete';
	import { defaultKeymap, history, historyKeymap, indentWithTab } from '@codemirror/commands';
	import { PostgreSQL, keywordCompletionSource, schemaCompletionSource } from '@codemirror/lang-sql';
	import {
		HighlightStyle,
		LanguageSupport,
		bracketMatching,
		indentOnInput,
		syntaxHighlighting
	} from '@codemirror/language';
	import { EditorState, Prec, StateEffect, StateField } from '@codemirror/state';
	import {
		Decoration,
		EditorView,
		drawSelection,
		highlightActiveLine,
		highlightActiveLineGutter,
		highlightSpecialChars,
		keymap,
		lineNumbers,
		placeholder
	} from '@codemirror/view';
	import { tags as t } from '@lezer/highlight';
	import type { TableInfo } from '#lib/problems/types.js';

	let {
		doc,
		tables,
		fontSize = 14,
		onchange,
		onrun,
		onsubmit
	}: {
		/** Initial text. Recreate the component (or call `setDoc`) to replace it. */
		doc: string;
		tables: TableInfo[];
		fontSize?: number;
		onchange?: (text: string) => void;
		onrun?: () => void;
		onsubmit?: () => void;
	} = $props();

	let host: HTMLDivElement;
	let view: EditorView | undefined;

	export function getDoc(): string {
		return view?.state.doc.toString() ?? doc;
	}
	export function setDoc(text: string): void {
		if (!view) return;
		view.dispatch({ changes: { from: 0, to: view.state.doc.length, insert: text } });
		view.focus();
	}
	export function focus(): void {
		view?.focus();
	}
	/** Marks the line Postgres pointed at, until the text changes. `null` clears it. */
	export function markError(line: number | null): void {
		view?.dispatch({ effects: setErrorLine.of(line) });
	}

	// ---- Error line ----
	const setErrorLine = StateEffect.define<number | null>();
	const errorLineDeco = Decoration.line({ class: 'cm-errorLine' });
	const errorLine = StateField.define({
		create: () => Decoration.none,
		update(deco, tr) {
			if (tr.docChanged) deco = Decoration.none;
			for (const e of tr.effects) {
				if (!e.is(setErrorLine)) continue;
				const n = e.value;
				deco =
					n === null || n < 1 || n > tr.state.doc.lines
						? Decoration.none
						: Decoration.set([errorLineDeco.range(tr.state.doc.line(n).from)]);
			}
			return deco;
		},
		provide: (f) => EditorView.decorations.from(f)
	});

	// ---- Highlighting from the syntax tokens (DESIGN.md) ----
	const highlight = HighlightStyle.define([
		{ tag: [t.keyword, t.operatorKeyword, t.modifier], color: 'var(--syn-keyword)' },
		{ tag: [t.typeName, t.standard(t.name)], color: 'var(--syn-keyword)' },
		{ tag: [t.string, t.special(t.string)], color: 'var(--syn-string)' },
		{ tag: [t.number, t.bool, t.null], color: 'var(--syn-number)' },
		{ tag: [t.function(t.variableName), t.special(t.name)], color: 'var(--syn-function)' },
		{ tag: t.operator, color: 'var(--syn-operator)' },
		{ tag: [t.punctuation, t.bracket, t.separator], color: 'var(--syn-punct)' },
		{ tag: [t.lineComment, t.blockComment], color: 'var(--syn-comment)', fontStyle: 'italic' },
		{ tag: [t.name, t.variableName, t.propertyName], color: 'var(--text)' }
	]);

	const theme = EditorView.theme({
		'&': {
			height: '100%',
			backgroundColor: 'var(--code-bg)',
			color: 'var(--text)',
			fontSize: 'var(--editor-font-size, 14px)'
		},
		'&.cm-focused': { outline: 'none' },
		'.cm-scroller': { fontFamily: 'var(--font-mono)', lineHeight: '1.6', overflow: 'auto' },
		'.cm-content': { padding: '12px 0', caretColor: 'var(--accent)' },
		'.cm-line': { padding: '0 16px 0 6px' },
		'.cm-cursor, .cm-dropCursor': { borderLeftColor: 'var(--accent)', borderLeftWidth: '2px' },
		'&.cm-focused > .cm-scroller > .cm-selectionLayer .cm-selectionBackground, .cm-selectionBackground':
			{ backgroundColor: 'var(--selection)' },
		'.cm-content ::selection': { backgroundColor: 'var(--selection)' },
		'.cm-gutters': {
			backgroundColor: 'var(--code-bg)',
			color: 'var(--text-faint)',
			border: 'none',
			paddingLeft: '8px'
		},
		'.cm-lineNumbers .cm-gutterElement': { minWidth: '28px', padding: '0 6px 0 0' },
		'.cm-activeLine': { backgroundColor: 'var(--mesh)' },
		'.cm-activeLineGutter': { backgroundColor: 'transparent', color: 'var(--text-muted)' },
		'.cm-errorLine': {
			backgroundColor: 'var(--fail-soft)',
			boxShadow: 'inset 2px 0 0 var(--fail)'
		},
		'&.cm-focused .cm-matchingBracket': {
			backgroundColor: 'var(--accent-soft)',
			outline: '1px solid var(--accent-line)'
		},
		'.cm-nonmatchingBracket': { color: 'var(--fail)' },
		'.cm-placeholder': { color: 'var(--text-faint)', fontStyle: 'italic' },
		'.cm-tooltip': {
			border: '1px solid var(--border)',
			borderRadius: 'var(--radius-sm)',
			backgroundColor: 'var(--surface)',
			color: 'var(--text)',
			boxShadow: '0 8px 24px var(--shadow)',
			overflow: 'hidden'
		},
		'.cm-tooltip.cm-tooltip-autocomplete > ul': {
			fontFamily: 'var(--font-mono)',
			fontSize: '0.8rem',
			maxHeight: '15em'
		},
		'.cm-tooltip.cm-tooltip-autocomplete > ul > li': { padding: '3px 10px 3px 6px' },
		'.cm-tooltip-autocomplete ul li[aria-selected]': {
			backgroundColor: 'var(--accent-soft)',
			color: 'var(--text)'
		},
		'.cm-completionDetail': { color: 'var(--text-faint)', fontStyle: 'normal', marginLeft: '10px' },
		'.cm-completionMatchedText': { textDecoration: 'none', color: 'var(--accent)', fontWeight: '600' },
		'.cm-completionIcon': { opacity: '0.7' }
	});

	/**
	 * Every column of every table, unqualified, so `SELECT amo…` completes without typing the
	 * table first. lang-sql's own source handles `orders.…` and table names.
	 */
	function columnSource(tables: TableInfo[]) {
		const owners = new Map<string, string[]>();
		for (const tbl of tables) {
			for (const c of tbl.columns) owners.set(c.name, [...(owners.get(c.name) ?? []), tbl.name]);
		}
		const options: Completion[] = [...owners].map(([name, tbls]) => ({
			label: name,
			type: 'property',
			detail: tbls.join(', '),
			boost: -1
		}));
		return (ctx: CompletionContext) => {
			const word = ctx.matchBefore(/[\w$]+/);
			if (!word || (word.from === word.to && !ctx.explicit)) return null;
			// After a dot, lang-sql's schema source knows which table or alias is meant.
			if (afterDot(ctx)) return null;
			return { from: word.from, options, validFor: /^[\w$]*$/ };
		};
	}

	const afterDot = (ctx: CompletionContext) => {
		const word = ctx.matchBefore(/[\w$]*/);
		return ctx.state.sliceDoc((word?.from ?? ctx.pos) - 1, word?.from ?? ctx.pos) === '.';
	};

	onMount(() => {
		const schema = Object.fromEntries(tables.map((tbl) => [tbl.name, tbl.columns.map((c) => c.name)]));
		// What lang-sql's sql() builds, except that keywords are never offered after a dot
		// (`o.amo` with no FROM yet would otherwise list FRAME_ROW and friends).
		const keywords = keywordCompletionSource(PostgreSQL, true);
		const data = PostgreSQL.language.data;
		const lang = new LanguageSupport(PostgreSQL.language, [
			data.of({
				autocomplete: schemaCompletionSource({
					dialect: PostgreSQL,
					schema,
					...(tables.length === 1 ? { defaultTable: tables[0].name } : {})
				})
			}),
			data.of({ autocomplete: (ctx: CompletionContext) => (afterDot(ctx) ? null : keywords(ctx)) }),
			data.of({ autocomplete: columnSource(tables) })
		]);
		const run = () => (onrun?.(), true);
		const submit = () => (onsubmit?.(), true);
		// Wrap a selection in brackets or quotes from the key press itself. closeBrackets does
		// it from the input event, but after Select All the browser replaces every line at once
		// and the change no longer reads as one typed "(", so the text was lost (seen in Chrome
		// and Edge, 2026-12-05). Empty selections still go through closeBrackets.
		const wrapWith = (ch: string) => (v: EditorView) => {
			if (v.composing || v.state.selection.ranges.every((r) => r.empty)) return false;
			const tr = insertBracket(v.state, ch);
			if (!tr) return false;
			v.dispatch(tr);
			return true;
		};

		view = new EditorView({
			parent: host,
			state: EditorState.create({
				doc,
				extensions: [
					lineNumbers(),
					highlightActiveLineGutter(),
					highlightSpecialChars(),
					history(),
					drawSelection(),
					indentOnInput(),
					bracketMatching(),
					closeBrackets(),
					autocompletion({ icons: false }),
					highlightActiveLine(),
					placeholder('Write a SELECT query…'),
					lang,
					syntaxHighlighting(highlight),
					theme,
					errorLine,
					EditorState.tabSize.of(4),
					// Typing over a selection that spans lines: the browser's own replacement left
					// a stray empty line behind (Chrome and Edge, e.g. after Select All). Replace
					// the selection in the editor instead.
					EditorView.domEventHandlers({
						beforeinput(e, v) {
							if (e.inputType !== 'insertText' || typeof e.data !== 'string' || v.composing) return false;
							const { doc } = v.state;
							const spansLines = v.state.selection.ranges.some(
								(r) => doc.lineAt(r.from).number !== doc.lineAt(r.to).number
							);
							if (!spansLines) return false;
							e.preventDefault();
							v.dispatch({
								...v.state.replaceSelection(e.data),
								userEvent: 'input.type',
								scrollIntoView: true
							});
							return true;
						}
					}),
					EditorView.contentAttributes.of({
						'aria-label': 'SQL editor',
						// Grammarly and similar extensions rewrite text in editable areas; keep out.
						'data-gramm': 'false',
						'data-gramm_editor': 'false',
						'data-enable-grammarly': 'false'
					}),
					// Run and Submit win over the default Mod-Enter (insert blank line).
					Prec.highest(
						keymap.of([
							{ key: 'Mod-Enter', run, preventDefault: true },
							{ key: 'Mod-Shift-Enter', run: submit, preventDefault: true },
							...['(', '[', '{', "'", '"'].map((key) => ({ key, run: wrapWith(key) }))
						])
					),
					keymap.of([
						...closeBracketsKeymap,
						...defaultKeymap,
						...historyKeymap,
						...completionKeymap,
						// Tab indents; Escape then Tab leaves the editor (CodeMirror's focus escape).
						indentWithTab
					]),
					EditorView.updateListener.of((u) => {
						if (u.docChanged) onchange?.(u.state.doc.toString());
					})
				]
			})
		});
		return () => view?.destroy();
	});
</script>

<div class="sql-editor" bind:this={host} style:--editor-font-size="{fontSize}px"></div>

<style>
	.sql-editor {
		flex: 1;
		min-height: 0;
		background: var(--code-bg);
	}
	.sql-editor :global(.cm-editor) {
		height: 100%;
	}
</style>
