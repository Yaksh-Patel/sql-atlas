<script lang="ts">
	// The SQL editor: CodeMirror 6 with the PostgreSQL dialect, autocomplete for this problem's
	// tables, columns and built-in functions, hover help, find/replace, multiple cursors and
	// formatting, coloured from the theme tokens (CSS variables, so a theme switch needs no
	// reconfiguration). Mod-Enter runs; Mod-Shift-Enter submits. Shortcuts: editor/shortcuts.ts.
	// Settings that switch at runtime (wrap, Vim, coloured brackets, indentation guides) each
	// live in a Compartment; Vim's code loads only when it is first switched on.
	import { onMount } from 'svelte';
	import { indentationMarkers } from '@replit/codemirror-indentation-markers';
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
		indentUnit,
		indentOnInput,
		syntaxHighlighting
	} from '@codemirror/language';
	import {
		highlightSelectionMatches,
		openSearchPanel,
		search,
		searchKeymap
	} from '@codemirror/search';
	import { Compartment, EditorSelection, EditorState, Prec, StateEffect, StateField } from '@codemirror/state';
	import {
		Decoration,
		EditorView,
		drawSelection,
		dropCursor,
		highlightActiveLineGutter,
		highlightSpecialChars,
		keymap,
		lineNumbers,
		placeholder,
		rectangularSelection,
		ViewPlugin,
		type DecorationSet,
		type ViewUpdate
	} from '@codemirror/view';
	import { tags as t } from '@lezer/highlight';
	import type { TableInfo } from '#lib/problems/types.js';
	import {
		FormatError,
		afterDot,
		formatSql,
		functionSource,
		sqlHover,
		withoutFunctionKeywords
	} from '#lib/editor/sql-tools.js';
	import { colouredBrackets } from '#lib/editor/brackets.js';
	import { recheck as recheckNow, sqlCheck, type CheckFn } from '#lib/editor/check.js';
	import { loadVim, vimInsertMode } from '#lib/editor/vim.js';

	let {
		doc,
		tables,
		fontSize = 14,
		wrap = false,
		vim = false,
		brackets = true,
		guides = true,
		oncheck,
		onchange,
		onrun,
		onsubmit,
		onselection,
		onformat,
		onwraptoggle,
		label = 'SQL editor'
	}: {
		/** Initial text. Recreate the component (or call `setDoc`) to replace it. */
		doc: string;
		tables: TableInfo[];
		fontSize?: number;
		/** Wrap long lines. */
		wrap?: boolean;
		/** Vim key bindings. */
		vim?: boolean;
		/** Colour brackets by nesting depth. */
		brackets?: boolean;
		/** Indentation guides. */
		guides?: boolean;
		/** Check as you type: set to underline what Postgres would reject; unset turns it off. */
		oncheck?: CheckFn;
		onchange?: (text: string) => void;
		onrun?: () => void;
		onsubmit?: () => void;
		/** Whether any text is selected (Run then runs only the selection). */
		onselection?: (selected: boolean) => void;
		/** Shift-Alt-F pressed: the page formats (and reports errors) through `format()`. */
		onformat?: () => void;
		/** Alt-Z pressed: the page flips `wrap` and saves the preference. */
		onwraptoggle?: () => void;
		/** The editor's accessible name. */
		label?: string;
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
	/**
	 * The height the text needs with two spare lines (wrapped lines and the padding included),
	 * px: the workspace never shrinks the editor below it when it grows the results (chunk 21c).
	 */
	export function neededHeight(): number {
		return view ? view.contentHeight + 2 * view.defaultLineHeight : 0;
	}
	/**
	 * The main selection's text and the line it starts on, or null when nothing (or only
	 * whitespace) is selected.
	 */
	export function getSelection(): { text: string; line: number } | null {
		if (!view) return null;
		const r = view.state.selection.main;
		const text = view.state.sliceDoc(r.from, r.to);
		if (!text.trim()) return null;
		return { text, line: view.state.doc.lineAt(r.from).number };
	}
	/** Inserts text at the cursor (replacing any selection) and focuses the editor. */
	export function insert(text: string): void {
		if (!view) return;
		view.dispatch({ ...view.state.replaceSelection(text), userEvent: 'input', scrollIntoView: true });
		view.focus();
	}
	/** Formats the whole query as one undoable change. Resolves to an error message, or null. */
	export async function format(): Promise<string | null> {
		if (!view) return null;
		const before = view.state.doc.toString();
		if (!before.trim()) return null;
		let out: string;
		try {
			out = await formatSql(before);
		} catch (e) {
			return e instanceof FormatError ? e.message : "Couldn't format this SQL.";
		}
		// The text may have changed while the formatter loaded; never format a stale copy.
		if (!view || view.state.doc.toString() !== before) return null;
		if (out !== before) {
			const head = Math.min(view.state.selection.main.head, out.length);
			view.dispatch({
				changes: { from: 0, to: before.length, insert: out },
				selection: EditorSelection.cursor(head),
				userEvent: 'format',
				scrollIntoView: true
			});
		}
		view.focus();
		return null;
	}
	/** Opens the find panel (with the replace field focused for `replace`). */
	export function openFind(replace = false): void {
		if (!view) return;
		openSearchPanel(view);
		if (replace) focusReplace(view);
	}
	function focusReplace(v: EditorView) {
		requestAnimationFrame(() => {
			const input = v.dom.querySelector<HTMLInputElement>('.cm-search input[name=replace]');
			input?.focus();
			input?.select();
		});
	}

	const wrapping = new Compartment();
	$effect(() => {
		const on = wrap;
		view?.dispatch({ effects: wrapping.reconfigure(on ? EditorView.lineWrapping : []) });
	});

	const bracketColours = new Compartment();
	$effect(() => {
		const on = brackets;
		view?.dispatch({ effects: bracketColours.reconfigure(on ? colouredBrackets : []) });
	});

	// Guides drawn at the text's left edge (the line has 6px of padding; the package assumes 2px).
	// Colours are tokens, so both of the package's light/dark slots take the same variable.
	const guideExtension = indentationMarkers({
		highlightActiveBlock: true,
		hideFirstIndent: false,
		markerType: 'fullScope',
		thickness: 1,
		colors: {
			light: 'var(--indent-guide)',
			dark: 'var(--indent-guide)',
			activeLight: 'var(--indent-guide-active)',
			activeDark: 'var(--indent-guide-active)'
		}
	});
	const indentGuides = new Compartment();
	$effect(() => {
		const on = guides;
		view?.dispatch({ effects: indentGuides.reconfigure(on ? guideExtension : []) });
	});

	// Check as you type: the linter is present only while `oncheck` is set.
	const checking = new Compartment();
	const checkExtension = sqlCheck(() => oncheck);
	$effect(() => {
		const on = !!oncheck;
		view?.dispatch({ effects: checking.reconfigure(on ? checkExtension : []) });
	});

	// Vim: placed first in the extensions (so its keys win over the default keymaps; Run, Submit
	// and the other Prec.highest keys still win over Vim). Its code is fetched on first use.
	const vimMode = new Compartment();
	let vimLoaded = $state(false);
	$effect(() => {
		const on = vim;
		if (!view) return;
		if (!on) {
			view.dispatch({ effects: vimMode.reconfigure([]) });
			vimLoaded = false;
			return;
		}
		let stale = false;
		loadVim().then((ext) => {
			if (stale || !view) return;
			view.dispatch({ effects: vimMode.reconfigure(ext) });
			vimLoaded = true;
		});
		return () => {
			stale = true;
		};
	});
	/** Checks the query now (check as you type), e.g. once the engine is ready. */
	export function recheck(): void {
		if (view && oncheck) recheckNow(view);
	}
	/** Marks the line Postgres pointed at, until the text changes. `null` clears it. */
	export function markError(line: number | null): void {
		view?.dispatch({ effects: setErrorLine.of(line) });
	}

	// ---- Error line ----
	const setErrorLine = StateEffect.define<number | null>();
	// The current-line tint sits on the text layer, above drawSelection's layer, so on the line
	// being selected it washed the selection out (a word or a one-line selection looked barely
	// selected). Like VS Code, tint only lines holding a bare cursor, never a selection.
	const activeLineDeco = Decoration.line({ class: 'cm-activeLine' });
	const cursorLine = ViewPlugin.fromClass(
		class {
			decorations: DecorationSet;
			constructor(view: EditorView) {
				this.decorations = this.build(view);
			}
			update(u: ViewUpdate) {
				if (u.docChanged || u.selectionSet || u.viewportChanged) this.decorations = this.build(u.view);
			}
			build(view: EditorView): DecorationSet {
				const { ranges } = view.state.selection;
				const selected = new Set(
					ranges.filter((r) => !r.empty).flatMap((r) => {
						const doc = view.state.doc;
						const out: number[] = [];
						for (let n = doc.lineAt(r.from).number; n <= doc.lineAt(r.to).number; n++) out.push(doc.line(n).from);
						return out;
					})
				);
				const starts = new Set<number>();
				for (const r of ranges) {
					if (!r.empty) continue;
					const from = view.state.doc.lineAt(r.head).from;
					if (!selected.has(from)) starts.add(from);
				}
				return Decoration.set([...starts].sort((a, b) => a - b).map((f) => activeLineDeco.range(f)));
			}
		},
		{ decorations: (v) => v.decorations }
	);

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
		// The browser's ring on the contenteditable is replaced by a 1px accent frame drawn over
		// the gutter and text (outlines paint above children), shown whenever the editor has focus.
		'&.cm-focused': { outline: '1px solid var(--accent)', outlineOffset: '-1px' },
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
		'.cm-activeLine': { backgroundColor: 'var(--active-line)' },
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
		// Coloured brackets by depth (editor/brackets.ts). The highlighter's punctuation span can
		// sit inside the mark, so colour it too. A non-matching bracket stays red.
		'.cm-bracket-1, .cm-bracket-1 *': { color: 'var(--syn-bracket-1)' },
		'.cm-bracket-2, .cm-bracket-2 *': { color: 'var(--syn-bracket-2)' },
		'.cm-bracket-3, .cm-bracket-3 *': { color: 'var(--syn-bracket-3)' },
		'.cm-indent-markers::before': { left: '6px' },
		// ---- Check as you type: a wavy underline in the theme's fail colour, message on hover ----
		'.cm-lintRange-error': {
			backgroundImage: 'none',
			textDecoration: 'underline wavy var(--fail)',
			textDecorationSkipInk: 'none',
			textUnderlineOffset: '3px'
		},
		'.cm-tooltip-lint': { padding: '0' },
		'.cm-diagnostic': {
			padding: '6px 10px 6px 9px',
			marginLeft: '0',
			fontSize: '0.8rem',
			lineHeight: '1.5',
			color: 'var(--text)'
		},
		'.cm-diagnostic-error': { borderLeft: '3px solid var(--fail)' },
		'.cm-diagnosticSource': { color: 'var(--text-muted)', opacity: '1', fontSize: '0.74rem' },
		// Explain this error (chunk 12h): Postgres's message, then what it means and what to try.
		'.cm-errorHelp': { display: 'grid', gap: '3px', maxWidth: '34em' },
		'.cm-errorHelp-msg': { fontFamily: 'var(--font-mono)', fontSize: '0.76rem', marginBottom: '2px' },
		'.cm-errorHelp p': { margin: '0' },
		'.cm-errorHelp-label': { fontWeight: '600' },
		'.cm-errorHelp code': {
			fontFamily: 'var(--font-mono)',
			fontSize: '0.9em',
			padding: '0.05em 0.3em',
			borderRadius: '4px',
			background: 'var(--code-bg)',
			border: '1px solid var(--border-soft)'
		},
		// ---- Vim: block cursor and the mode line ----
		'.cm-fat-cursor': {
			background: 'var(--accent) !important',
			color: 'var(--on-accent) !important',
			outline: 'none !important'
		},
		'&:not(.cm-focused) .cm-fat-cursor': {
			background: 'none !important',
			outline: '1px solid var(--accent) !important',
			color: 'transparent !important'
		},
		'.cm-panels-bottom': { borderTop: '1px solid var(--border)' },
		'.cm-vim-panel': {
			minHeight: '24px',
			padding: '3px 12px',
			fontFamily: 'var(--font-mono)',
			fontSize: '0.74rem',
			color: 'var(--text-muted)'
		},
		'.cm-vim-panel input': {
			border: 'none',
			outline: 'none',
			backgroundColor: 'transparent',
			color: 'var(--text)',
			fontFamily: 'var(--font-mono)',
			fontSize: '0.74rem'
		},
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
		'.cm-completionIcon': { opacity: '0.7' },
		'.cm-completionInfo': {
			maxWidth: '22em',
			padding: '6px 10px',
			fontSize: '0.8rem',
			lineHeight: '1.5',
			color: 'var(--text-muted)'
		},
		'.cm-snippetField': { backgroundColor: 'var(--accent-soft)', borderRadius: '2px' },
		'.cm-snippetFieldPosition': { borderLeft: '2px solid var(--accent)' },
		// ---- Find / replace panel ----
		'.cm-panels': { backgroundColor: 'var(--surface)', color: 'var(--text)' },
		'.cm-panels.cm-panels-top': { borderBottom: '1px solid var(--border)' },
		'.cm-panel.cm-search': {
			display: 'flex',
			flexWrap: 'wrap',
			alignItems: 'center',
			gap: '6px 8px',
			padding: '8px 36px 8px 12px',
			fontFamily: 'var(--font-body)',
			fontSize: '0.8rem'
		},
		'.cm-panel.cm-search br': { flexBasis: '100%', height: '0', margin: '0', content: '""' },
		'.cm-textfield': {
			height: '28px',
			minWidth: '12em',
			margin: '0',
			padding: '0 8px',
			border: '1px solid var(--border)',
			borderRadius: 'var(--radius-sm)',
			backgroundColor: 'var(--surface-2)',
			color: 'var(--text)',
			fontFamily: 'var(--font-mono)',
			fontSize: '0.8rem'
		},
		'.cm-textfield:focus': { borderColor: 'var(--accent)' },
		'.cm-textfield:focus-visible': { outline: '2px solid var(--accent)', outlineOffset: '0' },
		'.cm-button': {
			height: '28px',
			margin: '0',
			padding: '0 10px',
			border: '1px solid var(--border)',
			borderRadius: 'var(--radius-sm)',
			backgroundImage: 'none',
			backgroundColor: 'var(--surface)',
			color: 'var(--text)',
			fontFamily: 'var(--font-body)',
			fontSize: '0.78rem',
			cursor: 'pointer'
		},
		'.cm-button:hover': { borderColor: 'var(--accent)', color: 'var(--accent)' },
		'.cm-button:active': { backgroundImage: 'none' },
		'.cm-panel.cm-search label': {
			display: 'inline-flex',
			alignItems: 'center',
			gap: '4px',
			margin: '0',
			color: 'var(--text-muted)',
			fontSize: '0.78rem'
		},
		'.cm-panel.cm-search input[type=checkbox]': { accentColor: 'var(--accent)', margin: '0' },
		'.cm-panel.cm-search [name=close]': {
			position: 'absolute',
			top: '8px',
			right: '10px',
			width: '22px',
			height: '22px',
			padding: '0',
			border: 'none',
			borderRadius: 'var(--radius-sm)',
			backgroundColor: 'transparent',
			color: 'var(--text-muted)',
			fontSize: '1rem',
			cursor: 'pointer'
		},
		'.cm-panel.cm-search [name=close]:hover': { backgroundColor: 'var(--bg-alt)', color: 'var(--text)' },
		'.cm-panel.cm-gotoLine': { padding: '8px 12px', fontSize: '0.8rem' },
		'.cm-panel.cm-gotoLine label': { color: 'var(--text-muted)' },
		'.cm-searchMatch': {
			backgroundColor: 'var(--diff-changed-bg)',
			outline: '1px solid var(--warn-soft)'
		},
		'.cm-searchMatch.cm-searchMatch-selected': {
			backgroundColor: 'var(--accent-soft)',
			outline: '1px solid var(--accent)'
		},
		'.cm-selectionMatch': { backgroundColor: 'var(--accent-soft)' },
		'&.cm-focused .cm-selectionMatch-main': { backgroundColor: 'transparent' },
		// ---- Hover help ----
		'.cm-tooltip-hover': { maxWidth: '30em' },
		'.cm-sqlHover': { padding: '7px 11px', fontSize: '0.8rem', lineHeight: '1.5' },
		'.cm-sqlHover-title': {
			fontFamily: 'var(--font-mono)',
			fontWeight: '600',
			color: 'var(--syn-function)'
		},
		'.cm-sqlHover--table .cm-sqlHover-title, .cm-sqlHover--column .cm-sqlHover-title': {
			color: 'var(--text)'
		},
		'.cm-sqlHover-body': { marginTop: '2px', color: 'var(--text-muted)', whiteSpace: 'pre-wrap' },
		'.cm-sqlHover--column .cm-sqlHover-body': { fontFamily: 'var(--font-mono)', fontSize: '0.76rem' }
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
			data.of({ autocomplete: withoutFunctionKeywords(keywords) }),
			data.of({ autocomplete: columnSource(tables) }),
			data.of({ autocomplete: functionSource })
		]);
		const isMac = /Mac|iPhone|iPad/.test(navigator.platform || navigator.userAgent);
		let lastSelected = false;
		const run = () => (onrun?.(), true);
		const submit = () => (onsubmit?.(), true);
		// Wrap a selection in brackets or quotes from the key press itself. closeBrackets does
		// it from the input event, but after Select All the browser replaces every line at once
		// and the change no longer reads as one typed "(", so the text was lost (seen in Chrome
		// and Edge, 2026-12-05). Empty selections still go through closeBrackets.
		const wrapWith = (ch: string) => (v: EditorView) => {
			if (v.composing || v.state.selection.ranges.every((r) => r.empty)) return false;
			// In Vim's normal and visual modes these keys are motions and registers, not text.
			if (vimInsertMode(v) === false) return false;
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
					vimMode.of([]),
					lineNumbers(),
					highlightActiveLineGutter(),
					highlightSpecialChars(),
					history(),
					drawSelection(),
					dropCursor(),
					EditorState.allowMultipleSelections.of(true),
					// VS Code: Alt+click adds a cursor (⌘/Ctrl+click too, CodeMirror's own habit);
					// Shift+Alt+drag selects a box.
					EditorView.clickAddsSelectionRange.of((e) => e.altKey || (isMac ? e.metaKey : e.ctrlKey)),
					rectangularSelection({ eventFilter: (e) => e.altKey && e.shiftKey }),
					highlightSelectionMatches({ minSelectionLength: 2, wholeWords: true }),
					search({ top: true }),
					// Sentence case for the find panel's labels (CodeMirror's are lower case).
					EditorState.phrases.of({
						Find: 'Find',
						Replace: 'Replace',
						next: 'Next',
						previous: 'Previous',
						all: 'All',
						'match case': 'Match case',
						regexp: 'Regex',
						'by word': 'Whole word',
						replace: 'Replace',
						'replace all': 'Replace all',
						close: 'Close',
						'Go to line': 'Go to line',
						go: 'Go'
					}),
					sqlHover(tables),
					wrapping.of(wrap ? EditorView.lineWrapping : []),
					bracketColours.of(brackets ? colouredBrackets : []),
					indentGuides.of(guides ? guideExtension : []),
					checking.of(oncheck ? checkExtension : []),
					indentOnInput(),
					bracketMatching(),
					closeBrackets(),
					autocompletion({ icons: false }),
					cursorLine,
					placeholder('Write a SELECT query…'),
					lang,
					syntaxHighlighting(highlight),
					theme,
					errorLine,
					EditorState.tabSize.of(4),
					// Four spaces, as the formatter writes (Tab, auto-indent and the guides follow it;
					// CodeMirror's default was two).
					indentUnit.of('    '),
					// Typing over a selection that spans lines: the browser's own replacement left
					// a stray empty line behind (Chrome and Edge, e.g. after Select All). Replace
					// the selection in the editor instead.
					// Escape then Tab leaves the editor (keyboard users, CodeMirror's focus escape).
					// CodeMirror arms that in its own Escape handler, which Vim's key handling can
					// pre-empt; arm it here first. Vim still sees the Escape (back to normal mode).
					Prec.highest(
						EditorView.domEventHandlers({
							keydown(e, v) {
								if (e.key === 'Escape') v.setTabFocusMode(2000);
								return false;
							}
						})
					),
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
						'aria-label': label,
						// Contenteditable is focusable anyway; saying so lets axe see that the scroller
						// around a long text has focusable content (scrollable-region-focusable).
						tabindex: '0',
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
							{ key: 'Shift-Alt-f', run: () => (onformat?.(), true), preventDefault: true },
							{ key: 'Alt-z', run: () => (onwraptoggle?.(), true), preventDefault: true },
							{
								key: 'Mod-Alt-f',
								run: (v) => (openSearchPanel(v), focusReplace(v), true),
								preventDefault: true
							},
							...['(', '[', '{', "'", '"'].map((key) => ({ key, run: wrapWith(key) }))
						])
					),
					keymap.of([
						...closeBracketsKeymap,
						...searchKeymap,
						...defaultKeymap,
						...historyKeymap,
						...completionKeymap,
						// Tab indents; Escape then Tab leaves the editor (CodeMirror's focus escape).
						indentWithTab
					]),
					EditorView.updateListener.of((u) => {
						if (u.docChanged) onchange?.(u.state.doc.toString());
						if (u.selectionSet || u.docChanged) {
							const r = u.state.selection.main;
							const selected = !r.empty && u.state.sliceDoc(r.from, r.to).trim() !== '';
							if (selected !== lastSelected) {
								lastSelected = selected;
								onselection?.(selected);
							}
						}
					})
				]
			})
		});
		return () => view?.destroy();
	});
</script>

<div
	class="sql-editor"
	bind:this={host}
	style:--editor-font-size="{fontSize}px"
	data-vim={vim && vimLoaded ? 'on' : undefined}
></div>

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
