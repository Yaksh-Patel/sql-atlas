<script lang="ts">
	import { onMount, tick, untrack } from 'svelte';
	import { fade } from 'svelte/transition';
	import { resolve } from '$app/paths';
	import { page } from '$app/state';
	import DesktopNotice from '#lib/components/DesktopNotice.svelte';
	import EngineChip from '#lib/components/EngineChip.svelte';
	import MarkIcon from '#lib/components/MarkIcon.svelte';
	import RunOutput from '#lib/components/RunOutput.svelte';
	import SqlEditor from '#lib/components/SqlEditor.svelte';
	import Verdict from '#lib/components/Verdict.svelte';
	import Confetti from '#lib/components/Confetti.svelte';
	import { MAX_NOTE, progress } from '#lib/progress/index.js';
	import type { SampleTable } from '#lib/problems/types.js';
	import {
		announceCustom,
		announceRun,
		announceVerdict,
		formatMs,
		runStat,
		submitAll,
		type SubmitVerdict,
		type TestState
	} from '#lib/verdict.js';
	import { DEADLINE_MS, SLOW_CHECK_MS, engine, type RunOutcome } from '#lib/engine/client.svelte.js';
	import { MAX_RESULT_ROWS } from '#lib/engine/session.js';
	import type { CheckFn } from '#lib/editor/check.js';
	import { explainError, type ErrorHelp } from '#lib/errors/explain.js';
	import { CUSTOM_TEST_NAME, exampleInput, testInput } from '#lib/custom-test.js';
	import { compare, type CompareResult } from '#lib/grader/compare.js';
	import ResultTable from '#lib/components/ResultTable.svelte';
	import SchemaCard from '#lib/components/SchemaCard.svelte';
	import SqlBlock from '#lib/components/SqlBlock.svelte';
	import ZeroRows from '#lib/components/ZeroRows.svelte';
	import ShortcutsSheet from '#lib/components/ShortcutsSheet.svelte';
	import EditorSettingsMenu from '#lib/components/EditorSettings.svelte';
	import { timeAgo } from '#lib/stats.js';
	import { hintParts } from '#lib/hints.js';
	import { codeShape, ghostLines } from '#lib/ghost.js';
	import { tabstrip } from '#lib/tabstrip.js';
	import type { Verdict as VerdictKind } from '#lib/progress/index.js';
	import Splitter from '#lib/components/Splitter.svelte';
	import { ms } from '#lib/motion.js';
	import {
		EDITOR_FONT,
		editorFontSize,
		editorSettings,
		readPrefs,
		writePrefs,
		type EditorSettings
	} from '#lib/prefs.js';
	import PageMeta from '#lib/components/PageMeta.svelte';
	import type { PageProps } from './$types';

	let { data }: PageProps = $props();
	const p = $derived(data.problem);
	const m = $derived(p.meta);
	const num = (id: number) => String(id).padStart(4, '0');
	const catLabel = $derived(new Map(data.categories.map((c) => [c.slug, c.label])));
	const domainLabel = $derived(new Map(data.domains.map((d) => [d.slug, d.label])));
	const listHref = (query: string) => `${resolve('/problems')}/?${query}`;
	const problemHref = (slug: string) => `${resolve('/problems/[slug]', { slug })}/`;

	const sampleRows = $derived(new Map(p.sampleTables.map((t) => [t.name, t.data.rows.length])));
	const tableTypes = $derived(
		new Map(p.tables.map((t) => [t.name, t.columns.map((c) => c.type)]))
	);
	const sample = $derived(p.tests[0]);
	const hidden = $derived(p.tests.length - 1);

	// ---- Panes: sizes are fractions of the container, clamped to the minimum widths ----
	const MIN_LEFT = 320;
	const MIN_RIGHT = 420;
	const MIN_EDITOR = 120;
	const MIN_RESULTS = 120;
	// The panes are cards on the page background (chunk 21c), PAD from its edges, with BAR-wide
	// gutters between them that are the splitters.
	const BAR = 8; // splitter (gutter) thickness
	const PAD = 8; // the gutter round the outside
	const DEFAULT_LEFT = 0.42;
	const DEFAULT_EDITOR = 0.56;

	let leftFrac = $state(DEFAULT_LEFT);
	let editorFrac = $state(DEFAULT_EDITOR);
	let focus = $state(false);
	let panesOuter = $state(0);
	/** The panes' width inside their padding. */
	const panesW = $derived(Math.max(0, panesOuter - 2 * PAD));
	let rightH = $state(0);

	const clamp = (v: number, lo: number, hi: number) => Math.max(lo, Math.min(Math.max(lo, hi), v));
	const leftMax = $derived(panesW - MIN_RIGHT - BAR);
	const leftPx = $derived(clamp(leftFrac * panesW, MIN_LEFT, leftMax));
	const editorMax = $derived(rightH - MIN_RESULTS - BAR);
	const editorPx = $derived(clamp(editorFrac * rightH, MIN_EDITOR, editorMax));

	// ---- The results card grows when a result arrives (chunk 21c) ----
	// A verdict, a Run result that doesn't fit, or the custom test's editor: when the results card
	// is under 55% of the right column, the splitter eases to 45/55, never leaving the editor
	// less than its text plus two lines. Never after the user moved that splitter in this browser
	// session; the user's own size (prefs.panes) is untouched, so the next problem starts there.
	const PLACED_KEY = 'sql-atlas:v1:editor-placed';
	const GROW_TO = 0.55;
	/** The editor card's chrome: its toolbar and border, px. */
	const EDITOR_CHROME = 44;
	/** The user moved the editor/results splitter this session. */
	let placed = false;
	/** The editor's share of the column while the results are grown, or null. */
	let growFrac: number | null = $state(null);
	/** "Maximise results": the editor shrinks to its minimum. */
	let maxed = $state(false);
	/** True for one eased move of the splitter (drags and arrow keys never animate). */
	let easing = $state(false);
	let easeTimer: ReturnType<typeof setTimeout> | undefined;
	let resultsEl: HTMLElement | undefined = $state();
	const editorShown = $derived(
		maxed
			? MIN_EDITOR
			: growFrac !== null
				? Math.min(editorPx, clamp(growFrac * rightH, MIN_EDITOR, editorMax))
				: editorPx
	);
	function ease() {
		easing = true;
		clearTimeout(easeTimer);
		easeTimer = setTimeout(() => (easing = false), 320);
	}
	/**
	 * Grows the results card towards 55% of the column, after the DOM has updated. `always` (a
	 * failed Submit, the custom test) goes to 55%; otherwise (a Run, Accepted) it grows only when
	 * the panel overflows, and only as far as it needs (a small result fits as it is).
	 */
	async function growResults(always = false) {
		await tick();
		if (placed || maxed || !rightH || !editor) return;
		const column = rightH - BAR;
		const current = editorShown;
		if (column - current >= GROW_TO * column - 1) return;
		let target = Math.max((1 - GROW_TO) * column, editor.neededHeight() + EDITOR_CHROME, MIN_EDITOR);
		if (!always) {
			const out = resultsEl?.querySelector<HTMLElement>('.out');
			const over = out ? out.scrollHeight - out.clientHeight : 0;
			if (over < 8) return;
			target = Math.max(target, current - over - 16);
		}
		if (target >= current - 4) return;
		ease();
		growFrac = target / rightH;
	}
	function toggleMaximise() {
		ease();
		maxed = !maxed;
	}

	let saveTimer: ReturnType<typeof setTimeout> | undefined;
	function save() {
		clearTimeout(saveTimer);
		saveTimer = setTimeout(
			() => writePrefs({ panes: { left: leftFrac, editor: editorFrac, focus } }),
			150
		);
	}
	function resizeLeft(px: number) {
		if (panesW) leftFrac = clamp(px, MIN_LEFT, leftMax) / panesW;
		save();
	}
	function resizeEditor(px: number) {
		if (rightH) editorFrac = clamp(px, MIN_EDITOR, editorMax) / rightH;
		// The user placed it: from now on (this session) results never move it.
		placed = true;
		growFrac = null;
		maxed = false;
		try {
			sessionStorage.setItem(PLACED_KEY, '1');
		} catch {
			// Storage off: remembered for this page only.
		}
		save();
	}
	function toggleFocus() {
		focus = !focus;
		save();
	}

	onMount(() => {
		const saved = readPrefs().panes;
		const frac = (v: unknown, d: number) =>
			typeof v === 'number' && v > 0 && v < 1 ? v : d;
		leftFrac = frac(saved?.left, DEFAULT_LEFT);
		editorFrac = frac(saved?.editor, DEFAULT_EDITOR);
		focus = saved?.focus === true;
		try {
			placed = sessionStorage.getItem(PLACED_KEY) === '1';
		} catch {
			placed = false;
		}
		fontSize = editorFontSize(readPrefs());
		wrap = readPrefs().editorWrap === true;
		settings = editorSettings(readPrefs());
		mac = /Mac|iPhone|iPad/.test(navigator.platform || navigator.userAgent);
		// Same query as the CSS below: narrow or touch-only screens get the notice, not the
		// workspace, so they must not download and boot a ~400 MB engine.
		const narrow = matchMedia('(max-width: 1023.98px), (hover: none) and (pointer: coarse)');
		const sync = () => (desktop = !narrow.matches);
		sync();
		narrow.addEventListener('change', sync);
		mounted = true;
		const off = progress.subscribe(() => progVersion++);
		addEventListener('pagehide', flushDraft);
		addEventListener('pagehide', flushCustom);
		addEventListener('pagehide', flushNote);
		return () => {
			narrow.removeEventListener('change', sync);
			removeEventListener('pagehide', flushDraft);
			removeEventListener('pagehide', flushCustom);
			removeEventListener('pagehide', flushNote);
			off();
			flushDraft();
			flushCustom();
			flushNote();
			clearTimeout(customConfirmTimer);
			clearTimeout(saveTimer);
			clearTimeout(easeTimer);
			clearTimeout(confettiTimer);
			clearTimeout(resetTimer);
			clearTimeout(loadedTimer);
			clearTimeout(editorNoteTimer);
		};
	});

	// ---- Progress: status badge and drafts ----
	// Read only after mount: the prerendered HTML knows nothing of this browser's progress.
	let mounted = $state(false);

	// ---- Study plan (chunk 12e): opened from a plan, ?plan=<slug> ----
	// Read only after mount: the prerendered page has no query string.
	const planSlug = $derived(mounted ? page.url.searchParams.get('plan') : null);
	const inPlan = $derived(planSlug ? (data.inPlans[planSlug] ?? null) : null);
	const planHref = $derived(planSlug ? `${resolve('/plans/[slug]', { slug: planSlug })}/` : '');
	type NavLink = { href: string; title: string; label: string };
	const prevLink: NavLink | null = $derived.by(() => {
		if (inPlan)
			return inPlan.prev
				? { href: `${problemHref(inPlan.prev.slug)}?plan=${planSlug}`, title: `Step ${inPlan.step - 1} · ${inPlan.prev.title}`, label: 'Prev' }
				: null;
		return data.prev ? { href: problemHref(data.prev.slug), title: `${num(data.prev.id)} · ${data.prev.title}`, label: 'Prev' } : null;
	});
	const nextLink: NavLink | null = $derived.by(() => {
		if (inPlan)
			return inPlan.next
				? { href: `${problemHref(inPlan.next.slug)}?plan=${planSlug}`, title: `Step ${inPlan.step + 1} · ${inPlan.next.title}`, label: 'Next' }
				: { href: planHref, title: `Last step: back to ${inPlan.title}`, label: 'Plan' };
		return data.next ? { href: problemHref(data.next.slug), title: `${num(data.next.id)} · ${data.next.title}`, label: 'Next' } : null;
	});
	let progVersion = $state(0);
	/** The status chip just turned to Solved on this page: it pops (chunk 21c). */
	let statusPop = $state(false);
	/** The submission that solved the problem for the first time: confetti while set. */
	let confetti = $state(0);
	let confettiTimer: ReturnType<typeof setTimeout> | undefined;
	const status = $derived.by(() => {
		void progVersion;
		return mounted ? progress.get(m.slug)?.status : undefined;
	});

	// ---- Bookmark (chunk 12i) ----
	const bookmarked = $derived.by(() => {
		void progVersion;
		return mounted && progress.isBookmarked(m.slug);
	});
	function toggleBookmark() {
		if (!mounted) return;
		const on = !bookmarked;
		const saved = progress.setBookmark(m.slug, on);
		// The button says its state itself; this is for the keyboard shortcut, pressed elsewhere.
		announce(
			!saved
				? "Couldn't save the bookmark: this browser's storage is full."
				: on
					? 'Bookmarked'
					: 'Bookmark removed'
		);
	}
	/** Shift+Alt+S anywhere on the page, the editor included (e.code: Option changes e.key on a Mac). */
	function onWindowKey(e: KeyboardEvent) {
		if (e.code !== 'KeyS' || !e.shiftKey || !e.altKey || e.metaKey || e.ctrlKey || e.repeat) return;
		e.preventDefault();
		toggleBookmark();
	}

	// ---- Notes (chunk 12i): plain text, saved as you type ----
	const NOTE_DELAY = 400;
	/** Show the counter from here on. */
	const NOTE_COUNT_FROM = MAX_NOTE - 500;
	let noteText = $state('');
	/** '' while typing or before any edit; 'saved' after a save; 'failed' when storage refused. */
	let noteState: '' | 'saved' | 'failed' = $state('');
	let noteTimer: ReturnType<typeof setTimeout> | undefined;
	let pendingNote: { slug: string; text: string } | null = null;
	function onNoteInput() {
		pendingNote = { slug: m.slug, text: noteText };
		noteState = '';
		clearTimeout(noteTimer);
		noteTimer = setTimeout(flushNote, NOTE_DELAY);
	}
	/** Saves the pending note now (also on blur, and on leaving the problem or the page). */
	function flushNote() {
		clearTimeout(noteTimer);
		if (!pendingNote) return;
		const { slug, text } = pendingNote;
		pendingNote = null;
		const ok = progress.saveNote(slug, text);
		if (slug === m.slug) noteState = ok ? 'saved' : 'failed';
	}
	// Load the note when the page mounts and on moving to another problem (the old one's pending
	// text is saved first: it carries its own slug).
	$effect(() => {
		if (!mounted) return;
		const slug = m.slug;
		untrack(() => {
			flushNote();
			noteText = progress.note(slug);
			noteState = '';
		});
	});
	const noteCount = $derived(noteText.length.toLocaleString('en-GB'));

	/** The editor's text when the problem opens: this browser's draft, else the starter. */
	const openingDoc = $derived(progress.getDraft(m.slug) ?? p.starter);

	const DRAFT_DELAY = 400;
	let draftTimer: ReturnType<typeof setTimeout> | undefined;
	let pendingDraft: { slug: string; code: string; starter: string } | null = null;
	function onEdit(code: string) {
		pendingDraft = { slug: m.slug, code, starter: p.starter };
		clearTimeout(draftTimer);
		draftTimer = setTimeout(flushDraft, DRAFT_DELAY);
	}
	/** Saves the pending draft now (also on leaving the problem or the page). */
	function flushDraft() {
		clearTimeout(draftTimer);
		if (!pendingDraft) return;
		const { slug, code, starter } = pendingDraft;
		pendingDraft = null;
		if (code === starter) progress.clearDraft(slug);
		else progress.saveDraft(slug, code);
	}

	// ---- Left pane tabs ----
	type TabId = 'description' | 'tables' | 'hints' | 'solution' | 'submissions' | 'notes';
	const TABS: readonly { id: TabId; label: string; short?: string }[] = [
		{ id: 'description', label: 'Description' },
		{ id: 'tables', label: 'Tables' },
		{ id: 'hints', label: 'Hints' },
		{ id: 'solution', label: 'Solution' },
		// "History" in a narrow pane (a CSS container query), so all six tabs fit at 1024 px.
		{ id: 'submissions', label: 'Submissions', short: 'History' },
		{ id: 'notes', label: 'Notes' }
	];
	let tab: TabId = $state('description');
	let leftBody: HTMLElement | undefined = $state();

	function selectTab(id: TabId) {
		tab = id;
		freshHint = -1;
		freshSolution = false;
		leftBody?.scrollTo({ top: 0 });
		document.getElementById(`tab-${id}`)?.scrollIntoView({ block: 'nearest', inline: 'nearest' });
	}

	// ---- Hints, solution, submissions ----
	/** Hints revealed so far on this visit to the problem. */
	let hintsShown = $state(0);
	/** The visitor chose to see the solution before solving. */
	let peeked = $state(false);
	const solutionOpen = $derived(peeked || status === 'solved');
	/** What was just revealed, so only that un-blurs (not everything, each time its tab opens). */
	let freshHint = $state(-1);
	let freshSolution = $state(false);
	/** The Solution gate's blurred stand-in: the reference solution's shape, none of its text. */
	const solutionShape = $derived(codeShape(p.solution));
	const subs = $derived.by(() => {
		void progVersion;
		return mounted ? progress.submissions(m.slug) : [];
	});
	// The pressed button is replaced by what it reveals, so focus moves there (not to <body>),
	// and a screen reader reads it.
	async function revealHint() {
		freshHint = hintsShown;
		hintsShown++;
		await tick();
		leftBody?.querySelectorAll<HTMLElement>('[data-hint-text]')[hintsShown - 1]?.focus();
	}
	async function showSolution() {
		freshSolution = true;
		peeked = true;
		await tick();
		leftBody?.querySelector<HTMLElement>('[data-sol-head]')?.focus();
	}
	/** Feedback after loading code into the editor from a tab. */
	let loadedNote = $state('');
	let loadedTimer: ReturnType<typeof setTimeout> | undefined;

	const VERDICT_LABEL: Record<VerdictKind, { text: string; cls: string }> = {
		accepted: { text: 'Accepted', cls: 'pass' },
		wrong: { text: 'Wrong answer', cls: 'fail' },
		error: { text: 'Error', cls: 'fail' },
		timeout: { text: 'Timeout', cls: 'warn' },
		slow: { text: 'Too slow', cls: 'warn' }
	};

	/** Replaces the editor's text (one undo brings the old text back). */
	function loadCode(code: string, what: string) {
		if (!editor) return;
		if (editor.getDoc() === code) {
			loadedNote = `The editor already has ${what}.`;
		} else {
			editor.setDoc(code);
			loadedNote = `Loaded ${what} into the editor. ${mac ? '⌘Z' : 'Ctrl+Z'} brings back what you had.`;
		}
		clearTimeout(loadedTimer);
		loadedTimer = setTimeout(() => (loadedNote = ''), 6000);
	}
	const fullTime = (iso: string) =>
		new Date(iso).toLocaleString('en-GB', { dateStyle: 'medium', timeStyle: 'short' });
	function tabKey(e: KeyboardEvent) {
		const i = TABS.findIndex((t) => t.id === tab);
		const next =
			e.key === 'ArrowRight'
				? (i + 1) % TABS.length
				: e.key === 'ArrowLeft'
					? (i - 1 + TABS.length) % TABS.length
					: e.key === 'Home'
						? 0
						: e.key === 'End'
							? TABS.length - 1
							: -1;
		if (next === -1) return;
		e.preventDefault();
		selectTab(TABS[next].id);
		document.getElementById(`tab-${TABS[next].id}`)?.focus();
	}

	// Reset the tab when moving to another problem (prev/next keep this component).
	let lastSlug = '';
	$effect.pre(() => {
		if (m.slug !== lastSlug) {
			lastSlug = m.slug;
			tab = 'description';
			hintsShown = 0;
			peeked = false;
			freshHint = -1;
			freshSolution = false;
			loadedNote = '';
			leftBody?.scrollTo({ top: 0 });
		}
	});

	// ---- Editor and Run ----
	let editor: SqlEditor | undefined = $state();
	let fontSize = $state<number>(EDITOR_FONT.default);
	let mac = $state(true);
	let running = $state(false);
	let submitting = $state(false);
	const busy = $derived(running || submitting);
	let outcome: RunOutcome | null = $state(null);
	/** What an error outcome means and what to try (chunk 12h); null when the catalogue has nothing. */
	let outcomeHelp: ErrorHelp | null = $state(null);
	let match: CompareResult | null = $state(null);
	const RESULT_TABS = [
		{ id: 'output', label: 'Output' },
		{ id: 'tests', label: 'Test results' },
		{ id: 'custom', label: 'Custom test' }
	] as const;
	type ResultsTab = (typeof RESULT_TABS)[number]['id'];
	let resultsTab: ResultsTab = $state('output');
	let testStates: TestState[] = $state([]);
	/** The test being run again with the longer limit, or -1. */
	const checking = $derived(testStates.indexOf('checking'));
	let verdict: SubmitVerdict | null = $state(null);
	let verdictHelp: ErrorHelp | null = $state(null);
	let inputs: SampleTable[] | null = $state(null);
	/** Counts submissions on this page; tests use it to tell a new verdict from the last one. */
	let submissions = $state(0);
	let confirmReset = $state(false);
	/** One short line for screen readers after each Run and Submit (the panels aren't live). */
	let announcement = $state('');
	function announce(text: string) {
		// A trailing no-break space on every other message, so the same result twice is read twice.
		announcement = announcement.endsWith('\u00a0') ? text : `${text}\u00a0`;
	}
	let resetTimer: ReturnType<typeof setTimeout> | undefined;

	let desktop = $state(false);

	// Editor tools (declared before the effects below read them).
	/** Text is selected in the editor, so Run runs only that. */
	let hasSelection = $state(false);
	/** The lines the last Run executed, when it ran a selection. */
	let ranSelection: { from: number; to: number } | null = $state(null);
	/**
	 * Which data Run uses: 0 is the example; a failed Submit can point it at its test; the Custom
	 * test tab points it at the solver's own rows.
	 */
	let runOn: number | 'custom' = $state(0);
	/** The test the shown Run output came from (Run may have been pointed elsewhere since). */
	let outcomeOn: number | 'custom' = $state(0);
	/** After a Run on the custom test: the reference solution's outcome on the same rows. */
	let reference: RunOutcome | null = $state(null);
	const runWhere = (on: number | 'custom') =>
		on === 'custom' ? 'the custom test' : on ? `test ${on + 1}` : 'the example';

	// Custom test state (chunk 12b), declared before the effects below read it.
	/** This problem's custom test input, or null when there is none. */
	let customInput: string | null = $state(null);
	let customEditor: SqlEditor | undefined = $state();
	/** Postgres or the INSERT-only check refused the rows on the last Run. */
	let customError: { message: string; line: number | null; column: number | null } | null = $state(null);
	let customSaveFailed = $state(false);
	/** Which two-step button is waiting for its second click. */
	let customConfirm: 'reset' | 'delete' | null = $state(null);
	let customConfirmTimer: ReturnType<typeof setTimeout> | undefined;
	let customTimer: ReturnType<typeof setTimeout> | undefined;
	let pendingCustom: { slug: string; input: string } | null = null;
	let wrap = $state(false);
	/** Vim, coloured brackets, indentation guides (the gear menu). Defaults until mount. */
	let settings = $state<EditorSettings>(editorSettings({}));
	let formatting = $state(false);
	let editorNote = $state('');
	let editorNoteTimer: ReturnType<typeof setTimeout> | undefined;
	let sheet: ShortcutsSheet | undefined = $state();

	// Start the engine as soon as the workspace shows (the user reads the problem meanwhile),
	// and load this problem's test datasets into it, again whenever the problem changes.
	$effect(() => {
		if (!desktop) return;
		engine.start();
		engine.use({
			slug: p.meta.slug,
			schemaSql: p.schemaSql,
			tests: p.tests.map((t) => t.setupSql),
			tables: p.tables.map((t) => t.name)
		});
	});

	// A new problem starts with a clean output pane.
	let outputSlug = '';
	$effect.pre(() => {
		if (m.slug !== outputSlug) {
			outputSlug = m.slug;
			flushDraft();
			flushCustom();
			outcome = null;
			match = null;
			ranSelection = null;
			runOn = 0;
			outcomeOn = 0;
			reference = null;
			customInput = null;
			customError = null;
			customSaveFailed = false;
			customConfirm = null;
			hasSelection = false;
			editorNote = '';
			verdict = null;
			inputs = null;
			testStates = [];
			resultsTab = 'output';
			confirmReset = false;
			announcement = '';
			growFrac = null;
			maxed = false;
			statusPop = false;
			confetti = 0;
		}
	});

	// Check as you type skips while the engine starts or loads this problem; check once it can
	// (after the load job itself has finished: the check never goes ahead of queued work).
	$effect(() => {
		const ed = editor;
		if (engine.status.state !== 'ready' || engine.loadedProblem !== m.slug || !ed) return;
		void engine.whenIdle().then(() => ed.recheck());
	});

	const waiting = $derived.by(() => {
		if (!busy) return null;
		const s = engine.status;
		if (s.state === 'downloading')
			return `Waiting for PostgreSQL to load (${s.total ? Math.floor((s.loaded / s.total) * 100) : 0}%)…`;
		if (s.state === 'idle' || s.state === 'starting') return 'Waiting for PostgreSQL to start…';
		if (s.state === 'restarting') return 'Waiting for PostgreSQL to restart…';
		return null;
	});

	async function run(): Promise<void> {
		if (busy || !editor) return;
		const slug = m.slug;
		// With text selected, Run executes only the selection (as DataGrip and pgAdmin do).
		const sel = editor.getSelection();
		const sql = sel?.text ?? editor.getDoc();
		const on = runOn;
		if (on === 'custom') return runCustom(slug, sql, sel);
		running = true;
		resultsTab = 'output';
		editor.markError(null);
		try {
			let r = await engine.run(sql, on);
			if (slug !== m.slug) return; // moved to another problem meanwhile
			outcomeHelp = r.kind === 'error' ? explain(r, sql) : null;
			// Errors point at lines of what ran; map them back to the editor's lines.
			if (sel && r.kind === 'error' && r.line !== null) r = { ...r, line: r.line + sel.line - 1 };
			outcome = r;
			outcomeOn = on;
			reference = null;
			ranSelection = sel
				? { from: sel.line, to: sel.line + sel.text.replace(/\n+$/, '').split('\n').length - 1 }
				: null;
			match =
				!sel && r.kind === 'ok'
					? compare(r.result, p.tests[on].expected, {
							ordered: m.ordered,
							compareColumnNames: m.compareColumnNames,
							floatTolerance: m.floatTolerance
						})
					: null;
			if (r.kind === 'error') editor.markError(r.line);
			void growResults();
			announce(announceRun(r, match, !!sel, runWhere(on)));
			if (r.kind === 'ok' || r.kind === 'error') progress.recordRun(slug, sql);
		} finally {
			running = false;
		}
	}

	/** Run on the custom test: the user's query, then the reference solution, on the same rows. */
	async function runCustom(
		slug: string,
		sql: string,
		sel: { text: string; line: number } | null
	): Promise<void> {
		if (!editor) return;
		const input = customInput;
		if (input === null) {
			runOn = 0;
			return run();
		}
		flushCustom();
		running = true;
		resultsTab = 'output';
		editor.markError(null);
		customError = null;
		try {
			const r = await engine.runCustom(sql, input, p.solution);
			if (slug !== m.slug) return;
			if (r.kind === 'input') {
				// The rows are at fault, not the query: show it where they are edited.
				customError = { message: r.message, line: r.line, column: r.column };
				resultsTab = 'custom';
				await tick();
				customEditor?.markError(r.line);
				announce(
					`Your custom test's data has an error${r.line !== null ? ` on line ${r.line}` : ''}: ${r.message}`
				);
				return;
			}
			let u = r.user;
			outcomeHelp = u.kind === 'error' ? explain(u, sql) : null;
			if (sel && u.kind === 'error' && u.line !== null) u = { ...u, line: u.line + sel.line - 1 };
			outcome = u;
			outcomeOn = 'custom';
			reference = r.reference;
			ranSelection = sel
				? { from: sel.line, to: sel.line + sel.text.replace(/\n+$/, '').split('\n').length - 1 }
				: null;
			match =
				!sel && u.kind === 'ok' && r.reference?.kind === 'ok'
					? compare(u.result, r.reference.result, compareOpts)
					: null;
			if (u.kind === 'error') editor.markError(u.line);
			void growResults();
			announce(announceCustom(u, r.reference, match, !!sel));
			if (u.kind === 'ok' || u.kind === 'error') progress.recordRun(slug, sql);
		} finally {
			running = false;
		}
	}

	// ---- Custom test: the solver's own rows (chunk 12b) ----

	// Read after mount (prerendered HTML has no progress), and again for each problem.
	let customSlug = '';
	$effect(() => {
		if (!mounted || m.slug === customSlug) return;
		customSlug = m.slug;
		customInput = progress.customTests(m.slug).find((t) => t.name === CUSTOM_TEST_NAME)?.input ?? null;
	});

	function onCustomEdit(text: string) {
		customInput = text;
		customError = null;
		pendingCustom = { slug: m.slug, input: text };
		clearTimeout(customTimer);
		customTimer = setTimeout(flushCustom, DRAFT_DELAY);
	}
	function flushCustom() {
		clearTimeout(customTimer);
		if (!pendingCustom) return;
		const { slug, input } = pendingCustom;
		pendingCustom = null;
		customSaveFailed = !progress.saveCustomTest(slug, { name: CUSTOM_TEST_NAME, input });
	}

	/** A new custom test starts from the example's rows, and Run switches to it. */
	async function createCustom() {
		customInput = exampleInput(sample.setupSql, p.tables);
		customSaveFailed = !progress.saveCustomTest(m.slug, { name: CUSTOM_TEST_NAME, input: customInput });
		runOn = 'custom';
		await tick();
		customEditor?.focus();
	}
	function confirmCustom(which: 'reset' | 'delete'): boolean {
		if (customConfirm === which) {
			clearTimeout(customConfirmTimer);
			customConfirm = null;
			return true;
		}
		customConfirm = which;
		clearTimeout(customConfirmTimer);
		customConfirmTimer = setTimeout(() => (customConfirm = null), 4000);
		return false;
	}
	function resetCustom() {
		if (confirmCustom('reset')) customEditor?.setDoc(exampleInput(sample.setupSql, p.tables));
	}
	async function deleteCustom() {
		if (!confirmCustom('delete')) return;
		clearTimeout(customTimer);
		pendingCustom = null;
		progress.deleteCustomTest(m.slug, CUSTOM_TEST_NAME);
		customInput = null;
		customError = null;
		customSaveFailed = false;
		if (runOn === 'custom') runOn = 0;
		if (outcomeOn === 'custom') {
			outcome = null;
			match = null;
			reference = null;
			outcomeOn = 0;
		}
		await tick();
		document.querySelector<HTMLElement>('[data-custom-create]')?.focus();
	}
	/**
	 * From a failed Submit: one of the problem's tests becomes the custom test (replacing any),
	 * Run points at it, and its tab opens so the rows can be changed.
	 */
	async function copyToCustom(test: number) {
		const t = p.tests[test];
		clearTimeout(customTimer);
		pendingCustom = null;
		customInput = testInput(t.setupSql, test + 1, t.name);
		customError = null;
		customSaveFailed = !progress.saveCustomTest(m.slug, { name: CUSTOM_TEST_NAME, input: customInput });
		runOn = 'custom';
		resultsTab = 'custom';
		await tick();
		customEditor?.focus();
	}

	/** From the Custom test tab (or Mod-Enter in its editor): Run on it, now and from now on. */
	function runOnCustom() {
		runOn = 'custom';
		void run();
	}
	function editCustom() {
		resultsTab = 'custom';
		void tick().then(() => customEditor?.focus());
	}

	/** From a failed Submit: point Run at that test's data and run on it now. */
	function runOnTest(test: number) {
		runOn = test;
		void run();
	}

	const compareOpts = $derived({
		ordered: m.ordered,
		compareColumnNames: m.compareColumnNames,
		floatTolerance: m.floatTolerance
	});

	async function submit() {
		if (busy || !editor) return;
		const slug = m.slug;
		const sql = editor.getDoc();
		const tests = p.tests;
		const wasSolved = progress.get(slug)?.status === 'solved';
		submitting = true;
		submissions++;
		resultsTab = 'tests';
		verdict = null;
		inputs = null;
		testStates = tests.map(() => 'pending');
		editor.markError(null);
		try {
			const v = await submitAll({
				expected: tests.map((t) => t.expected),
				compare: compareOpts,
				run: (i) => engine.run(sql, i),
				recheck: (i) => engine.run(sql, i, SLOW_CHECK_MS),
				onTest: (i, state) => {
					if (slug === m.slug) testStates[i] = state;
				},
				// Each test takes about a millisecond; a short beat lets the strip tick in visibly.
				pause: () => new Promise((r) => setTimeout(r, ms(70)))
			});
			if (slug !== m.slug) return;
			verdict = v;
			verdictHelp = v.kind === 'error' ? explain(v, sql) : null;
			announce(announceVerdict(v));
			if (v.kind === 'error') editor.markError(v.line);
			if (v.kind === 'accepted') {
				// A first solve gets the confetti and the status chip's pop (chunk 21c).
				if (!wasSolved) {
					statusPop = true;
					confetti = submissions;
					clearTimeout(confettiTimer);
					confettiTimer = setTimeout(() => (confetti = 0), 1800);
				}
				progress.recordSubmit(slug, sql, v.kind, { passed: v.total, total: v.total, ms: v.ms });
			} else if (v.kind === 'slow') {
				progress.recordSubmit(slug, sql, v.kind, { passed: v.total, total: v.total });
			} else if (v.kind === 'wrong' || v.kind === 'error' || v.kind === 'timeout') {
				progress.recordSubmit(slug, sql, v.kind, { passed: v.test, total: v.total });
			}
			void growResults(v.kind === 'wrong' || v.kind === 'error');
			if (v.kind === 'wrong' || v.kind === 'error') inputs = await loadInputs(slug, v.test);
		} finally {
			submitting = false;
		}
	}

	/** The failing test's tables, read back from the engine (the example's come with the page). */
	async function loadInputs(slug: string, test: number): Promise<SampleTable[] | null> {
		if (test === 0) return p.sampleTables;
		const out: SampleTable[] = [];
		for (const t of p.sampleTables) {
			const r = await engine.run(`SELECT * FROM "${t.name}"`, test);
			if (slug !== m.slug) return null;
			if (r.kind === 'ok') out.push({ name: t.name, data: r.result });
		}
		return out;
	}

	function selectResults(id: ResultsTab) {
		resultsTab = id;
	}
	// The custom test's editor needs room (critique #18): opening it grows the results card.
	const customOpen = $derived.by(() => resultsTab === 'custom' && customInput !== null);
	$effect(() => {
		if (customOpen) untrack(() => void growResults(true));
	});
	function resultsKey(e: KeyboardEvent) {
		const i = RESULT_TABS.findIndex((t) => t.id === resultsTab);
		const n = RESULT_TABS.length;
		const at =
			e.key === 'ArrowRight'
				? (i + 1) % n
				: e.key === 'ArrowLeft'
					? (i - 1 + n) % n
					: e.key === 'Home'
						? 0
						: e.key === 'End'
							? n - 1
							: -1;
		if (at === -1) return;
		e.preventDefault();
		const next = RESULT_TABS[at].id;
		resultsTab = next;
		document.getElementById(`rtab-${next}`)?.focus();
	}

	// ---- Editor tools: selection, format, wrap, shortcuts, insert ----

	function showEditorNote(text: string) {
		editorNote = text;
		clearTimeout(editorNoteTimer);
		editorNoteTimer = setTimeout(() => (editorNote = ''), 7000);
	}
	async function formatQuery() {
		if (!editor || formatting) return;
		formatting = true;
		try {
			const err = await editor.format();
			if (err) showEditorNote(err);
			else editorNote = '';
		} finally {
			formatting = false;
		}
	}
	function toggleWrap() {
		wrap = !wrap;
		writePrefs({ editorWrap: wrap });
	}
	const SETTING_PREF = {
		vim: 'editorVim',
		brackets: 'editorBrackets',
		guides: 'editorGuides',
		check: 'editorCheck'
	} as const;
	/** What a Postgres error means and what to try, with this problem's tables for did-you-mean. */
	const explain = (e: { message: string; code?: string | null; position?: number | null }, sql: string) =>
		explainError({ message: e.message, code: e.code ?? null, position: e.position ?? null }, { sql, tables: p.tables });
	/**
	 * Check as you type: parse and analyse in the engine; undefined when it skipped (busy). The
	 * underline's hover carries the same help as Run (chunk 12h).
	 */
	const checkQuery: CheckFn = async (sql) => {
		const out = await engine.check(sql, m.slug);
		if (!out) return undefined;
		const found = out.result;
		return found && { ...found, help: found.code ? explain(found, sql) : null };
	};
	function changeSetting(key: keyof EditorSettings, on: boolean) {
		settings = { ...settings, [key]: on };
		writePrefs({ [SETTING_PREF[key]]: on });
	}
	const insertName = (name: string) => editor?.insert(name);

	function resizeFont(delta: number) {
		fontSize = Math.max(EDITOR_FONT.min, Math.min(EDITOR_FONT.max, fontSize + delta));
		writePrefs({ editorFontSize: fontSize });
	}

	function reset() {
		if (!confirmReset) {
			confirmReset = true;
			clearTimeout(resetTimer);
			resetTimer = setTimeout(() => (confirmReset = false), 4000);
			return;
		}
		clearTimeout(resetTimer);
		confirmReset = false;
		editor?.setDoc(p.starter);
	}

	const runKeys = $derived(mac ? '⌘↵' : 'Ctrl+↵');
	const fmtKeys = $derived(mac ? '⇧⌥F' : 'Shift+Alt+F');
	const wrapKeys = $derived(mac ? '⌥Z' : 'Alt+Z');
	const submitKeys = $derived(mac ? '⌘⇧↵' : 'Ctrl+Shift+↵');
	const bookmarkKeys = $derived(mac ? '⇧⌥S' : 'Shift+Alt+S');
</script>

<PageMeta
	title="{num(m.id)} · {m.title} · SQL Atlas"
	description="{m.title}: a {m.difficulty} PostgreSQL practice problem ({m.categories
		.map((c) => catLabel.get(c) ?? c)
		.join(', ')}). Graded in your browser."
	image={m.slug}
	imageAlt="SQL Atlas problem {num(m.id)}: {m.title} ({m.difficulty})"
	type="article"
/>

<svelte:window onkeydown={onWindowKey} />

<div class="narrow">
	<DesktopNotice />
</div>

<div class="ws">
	<div class="bar">
		<a class="back" href={`${resolve('/problems')}/`}>
			<svg viewBox="0 0 16 16" aria-hidden="true"><path d="M10 3 5 8l5 5" /></svg>
			Problems
		</a>
		<h1>
			<span class="num">{num(m.id)}</span>
			<span class="title">{m.title}</span>
		</h1>
		<button
			type="button"
			class="star"
			class:on={bookmarked}
			aria-pressed={bookmarked}
			aria-label="Bookmark"
			aria-keyshortcuts="Shift+Alt+S"
			title="{bookmarked ? 'Remove the bookmark' : 'Bookmark this problem'} ({bookmarkKeys})"
			data-bookmark
			onclick={toggleBookmark}><MarkIcon kind="star" filled={bookmarked} /></button
		>
		<span class="pill pill--{m.difficulty}">{m.difficulty}</span>
		{#if status}
			{#key status}
				<!-- A first solve on this page swaps ◐ for ✓ with a pop (chunk 21c). -->
				<span
					class="status status--{status}"
					class:pop={statusPop && status === 'solved'}
					data-status={status}
					in:fade={{ duration: ms(statusPop ? 0 : 160) }}
					><span class="glyph" aria-hidden="true">{status === 'solved' ? '✓' : '◐'}</span>
					{status === 'solved' ? 'Solved' : 'Attempted'}</span
				>
			{/key}
		{/if}
		<nav class="pn" aria-label={inPlan ? `Steps in ${inPlan.title}` : 'Neighbouring problems'}>
			{#if inPlan}
				<a class="plan-chip" href={planHref} data-plan-step="{inPlan.step}/{inPlan.total}" in:fade={{ duration: ms(160) }}
					>Step {inPlan.step} of {inPlan.total} <span class="plan-name">in {inPlan.title}</span></a
				>
			{/if}
			{#if prevLink}
				<a class="btn btn--sm" href={prevLink.href} title={prevLink.title}
					><svg viewBox="0 0 16 16" aria-hidden="true"><path d="M10 3 5 8l5 5" /></svg>Prev</a
				>
			{:else}
				<span class="btn btn--sm off" aria-disabled="true"
					><svg viewBox="0 0 16 16" aria-hidden="true"><path d="M10 3 5 8l5 5" /></svg>Prev</span
				>
			{/if}
			{#if nextLink}
				<a class="btn btn--sm" href={nextLink.href} title={nextLink.title}
					>{nextLink.label}<svg viewBox="0 0 16 16" aria-hidden="true"><path d="m6 3 5 5-5 5" /></svg></a
				>
			{:else}
				<span class="btn btn--sm off" aria-disabled="true"
					>Next<svg viewBox="0 0 16 16" aria-hidden="true"><path d="m6 3 5 5-5 5" /></svg></span
				>
			{/if}
		</nav>
	</div>

	<div
		class="panes"
		class:focus
		bind:clientWidth={panesOuter}
		style:--left="{leftFrac * 100}%"
		style:grid-template-columns={focus
			? '1fr'
			: panesW
				? `${leftPx}px ${BAR}px minmax(0, 1fr)`
				: undefined}
	>
		{#if !focus}
			<section class="left" id="pane-left" aria-label="Problem" in:fade={{ duration: ms(160) }}>
				<div
					class="tabs"
					role="tablist"
					aria-label="Problem details"
					tabindex="-1"
					onkeydown={tabKey}
					use:tabstrip={tab}
				>
					{#each TABS as t (t.id)}
						<button
							type="button"
							role="tab"
							id="tab-{t.id}"
							aria-selected={tab === t.id}
							aria-controls="panel-{t.id}"
							tabindex={tab === t.id ? 0 : -1}
							class:on={tab === t.id}
							onclick={() => selectTab(t.id)}
							>{#if t.short}<span class="long">{t.label}</span><span class="short">{t.short}</span
								>{:else}{t.label}{/if}{#if t.id === 'submissions' && subs.length}<span class="count"
									>{subs.length}</span
								>{:else if t.id === 'notes' && noteText.trim()}<span class="dot" data-note-dot
									><span class="visually-hidden">(has a note)</span></span
								>{/if}</button
						>
					{/each}
				</div>

				<div class="body" bind:this={leftBody}>
					{#if tab === 'description'}
						<div role="tabpanel" id="panel-description" aria-labelledby="tab-description" class="panel" tabindex="0">
							<div class="tags">
								{#each m.categories as c (c)}
									<a class="tag" href={listHref(`cat=${c}`)}>{catLabel.get(c) ?? c}</a>
								{/each}
								<a class="tag tag--domain" href={listHref(`domain=${m.domain}`)}
									>{domainLabel.get(m.domain) ?? m.domain}</a
								>
							</div>

							<!-- Compiled at build time from the repo's own markdown. -->
							<div class="prose">{@html p.statementHtml}</div>

							<ul class="rules" aria-label="How this problem is graded">
								<li>
									<b>Row order</b>
									{m.ordered ? 'must match: the statement asks for an ORDER BY' : "doesn't matter"}
								</li>
								<li>
									<b>Column names</b>
									{m.compareColumnNames ? 'must match' : "don't matter; column order does"}
								</li>
								<li><b>Tests</b> 1 sample + {hidden} hidden</li>
							</ul>

							<h2>Tables</h2>
							<div class="schemas">
								{#each p.tables as t (t.name)}
									<SchemaCard table={t} oninsert={desktop ? insertName : undefined} />
								{/each}
							</div>

							<h2>Example input</h2>
							{#each p.sampleTables as t (t.name)}
								<h3><code>{t.name}</code></h3>
								<ResultTable
									data={t.data}
									maxHeight="300px"
									types={tableTypes.get(t.name)}
									label="Example input: {t.name}"
								/>
							{/each}

							<h2>Expected output</h2>
							<ResultTable data={sample.expected} maxHeight="300px" label="Expected output for the example" />
							<p class="checks">{sample.checks}</p>

							<p class="added">Added {m.added}</p>
						</div>
					{:else if tab === 'tables'}
						<div role="tabpanel" id="panel-tables" aria-labelledby="tab-tables" class="panel" tabindex="0">
							<p class="lead">
								Every table with the example's rows. Hidden tests use the same tables with different
								data.
							</p>
							{#each p.sampleTables as t (t.name)}
								{@const info = p.tables.find((x) => x.name === t.name)}
								<div class="tbl">
									{#if info}<SchemaCard
										table={info}
										rows={sampleRows.get(t.name)}
										oninsert={desktop ? insertName : undefined}
									/>{/if}
									<ResultTable data={t.data} types={tableTypes.get(t.name)} label="Rows of {t.name}" />
								</div>
							{/each}
							<details class="ddl">
								<summary>CREATE TABLE statements</summary>
								<!-- Focusable so the keyboard can scroll long lines sideways. -->
								<!-- svelte-ignore a11y_no_noninteractive_tabindex -->
								<pre tabindex="0" role="region" aria-label="CREATE TABLE statements"><code
										>{p.schemaSql}</code
									></pre>
							</details>
						</div>
					{:else if tab === 'hints'}
						<div role="tabpanel" id="panel-hints" aria-labelledby="tab-hints" class="panel" tabindex="0">
							{#if m.hints.length === 0}
								<p class="lead">This problem has no hints. The Solution tab explains it in full.</p>
							{:else}
								<p class="lead">
									Stuck? Reveal one hint at a time; each gives away a little more than the last.
								</p>
								<ol class="hints">
									{#each m.hints as h, i (i)}
										<li
											class="hint"
											class:shown={i < hintsShown}
											class:locked={i > hintsShown}
											data-hint={i + 1}
										>
											<span class="hint-n" aria-hidden="true">{i + 1}</span>
											{#if i < hintsShown}
												<!-- One line on purpose: whitespace between the tags would show in the text. -->
												<p class:unveil={i === freshHint} tabindex="-1" data-hint-text>{#each hintParts(h, i === m.hints.length - 1) as part, k (k)}{#if !part.code}{part.text}{:else if part.sql}<code class="hint-sql">{#each part.sql as seg, j (j)}{#if seg.cls}<span class={seg.cls}>{seg.text}</span>{:else}{seg.text}{/if}{/each}</code>{:else}<code>{part.text}</code>{/if}{/each}</p>
											{:else}
												<!-- Blurred lines the hint's length stand in for it; its text isn't in the page yet. -->
												<div class="veil">
													<span class="ghost" aria-hidden="true">
														{#each ghostLines(h) as w, k (k)}<span style:width="{w}%"></span>{/each}
													</span>
													{#if i === hintsShown}
														<button type="button" class="btn btn--sm" onclick={revealHint}
															>Show hint {i + 1}</button
														>
													{:else}
														<span class="hint-locked">
															<svg viewBox="0 0 16 16" aria-hidden="true"
																><rect x="3.5" y="7" width="9" height="6.5" rx="1.5" /><path
																	d="M5.5 7V5a2.5 2.5 0 0 1 5 0v2"
																/></svg
															>Hint {i + 1}
														</span>
													{/if}
												</div>
											{/if}
										</li>
									{/each}
								</ol>
								{#if hintsShown === m.hints.length}
									<p class="after">
										That's every hint. The
										<button type="button" class="linkish" onclick={() => selectTab('solution')}
											>Solution</button
										>
										tab walks through a full answer.
									</p>
								{/if}
							{/if}
						</div>
					{:else if tab === 'solution'}
						<div role="tabpanel" id="panel-solution" aria-labelledby="tab-solution" class="panel" tabindex="0">
							{#if !solutionOpen}
								<div class="gate" data-gate>
									<!-- The solution's shape, blurred: line lengths and keyword spots, none of its text. -->
									<div class="ghost-code" aria-hidden="true">
										{#each solutionShape as line, k (k)}
											<span class="gl" style:padding-left="{line.indent}ch"
												>{#each line.words as w, j (j)}<span class:kw={w.kw} style:width="{w.ch}ch"
													></span>{/each}</span
											>
										{/each}
									</div>
									<div class="gate-card">
										<h2>Try it yourself first?</h2>
										<p>
											You'll learn more from a wrong submission than from reading the answer.
											{#if m.hints.length}The
												<button type="button" class="linkish" onclick={() => selectTab('hints')}
													>hints</button
												>
												give it away a step at a time.{/if}
											Once you solve the problem, this tab opens by itself.
										</p>
										<button type="button" class="btn btn--sm" onclick={showSolution}>Show solution</button>
									</div>
								</div>
							{:else}
								<div class="sol" class:unveil={freshSolution}>
								<div class="sol-head">
									<h2 tabindex="-1" data-sol-head>Reference solution</h2>
									<button
										type="button"
										class="btn btn--sm"
										onclick={() => loadCode(p.solution, 'the reference solution')}
										>Copy to editor</button
									>
								</div>
								<SqlBlock code={p.solution} label="Reference solution" />
								{#if p.explanationHtml}
									<!-- Compiled at build time from the repo's own markdown. -->
									<div class="prose explain">{@html p.explanationHtml}</div>
								{/if}
								{#if p.alternatives.length}
									<h2>Other correct answers</h2>
									<p class="lead">Each of these also passes every test.</p>
									{#each p.alternatives as a, i (i)}
										<div class="alt">
											{#if a.note}<p class="alt-note">{a.note}</p>{/if}
											<SqlBlock code={a.sql} label="Alternative solution {i + 1}" />
										</div>
									{/each}
								{/if}
								</div>
							{/if}
						</div>
					{:else if tab === 'submissions'}
						<div role="tabpanel" id="panel-submissions" aria-labelledby="tab-submissions" class="panel" tabindex="0">
							{#if subs.length === 0}
								<div class="zero"><ZeroRows sql={`SELECT * FROM submissions\nWHERE problem = ${m.id};`} /></div>
								<p class="lead">
									Your submissions to this problem show up here, newest first: the last 20, kept in
									this browser. Submit with <kbd>{submitKeys}</kbd>.
								</p>
							{:else}
								<p class="lead">
									{subs.length === 1
										? 'Your one submission in this browser. Open it to see its code.'
										: `Your last ${subs.length} submissions in this browser, newest first. Open one to see its code.`}
								</p>
								<ul class="subs">
									{#each subs as s (s.at)}
										{@const v = VERDICT_LABEL[s.verdict]}
										<li>
											<details class="sub" data-sub={s.verdict}>
												<summary>
													<span class="pill pill--{v.cls}">{v.text}</span>
													<span class="sub-tests"
														>{s.verdict === 'slow' ? 'right, too slow' : `${s.passed}/${s.total} tests`}</span
													>
													{#if s.ms !== undefined}<span class="sub-ms">{formatMs(s.ms)} ms</span>{/if}
													<time datetime={s.at} title={fullTime(s.at)}>{timeAgo(s.at)}</time>
												</summary>
												<div class="sub-body">
													<SqlBlock code={s.code} label="Submitted code" />
													<button
														type="button"
														class="btn btn--sm"
														onclick={() => loadCode(s.code, `the submission from ${timeAgo(s.at)}`)}
														>Load into editor</button
													>
												</div>
											</details>
										</li>
									{/each}
								</ul>
							{/if}
						</div>
					{:else}
						<!-- No tabindex: the textarea is the panel's tab stop. -->
						<div role="tabpanel" id="panel-notes" aria-labelledby="tab-notes" class="panel notes">
							<p class="lead" id="note-help">
								Private notes on this problem, kept in this browser. Plain text, saved as you type.
							</p>
							<textarea
								bind:value={noteText}
								oninput={onNoteInput}
								onblur={flushNote}
								maxlength={MAX_NOTE}
								aria-label="Notes on this problem"
								aria-describedby="note-help"
								placeholder="What tripped you up, the trick that worked, what to try next time…"
								spellcheck="true"
								data-note
							></textarea>
							<p class="note-foot">
								{#if noteState === 'failed'}
									<span class="note-failed" role="alert">Not saved: this browser's storage is full.</span>
								{:else if noteState === 'saved'}
									<span class="note-saved" data-note-saved>Saved</span>
								{/if}
								{#if noteText.length >= NOTE_COUNT_FROM}
									<span class="note-count" class:full={noteText.length >= MAX_NOTE} data-note-count
										>{noteCount} / {MAX_NOTE.toLocaleString('en-GB')}</span
									>
								{/if}
							</p>
						</div>
					{/if}
				</div>
				{#if loadedNote}
					<p class="loaded" role="status" transition:fade={{ duration: ms(160) }}>{loadedNote}</p>
				{/if}
			</section>

			<Splitter
				axis="x"
				value={leftPx}
				min={MIN_LEFT}
				max={leftMax}
				onresize={resizeLeft}
				onreset={() => resizeLeft(DEFAULT_LEFT * panesW)}
				label="Resize problem and editor panes"
				controls="pane-left"
			/>
		{/if}

		<section
			class="right"
			class:easing
			aria-label="Editor and results"
			bind:clientHeight={rightH}
			style:grid-template-rows={rightH ? `${editorShown}px ${BAR}px minmax(0, 1fr)` : undefined}
		>
			<div class="editor" id="pane-editor">
				<div class="toolbar">
					<EngineChip status={engine.status} version={engine.version} source={engine.bootSource} />
					<div class="tools">
						<button
							type="button"
							class="icon"
							title="Format SQL ({fmtKeys})"
							aria-keyshortcuts="Shift+Alt+F"
							disabled={formatting}
							onclick={formatQuery}
							data-format
						>
							<span class="visually-hidden">Format SQL</span>
							<svg viewBox="0 0 16 16" aria-hidden="true"><path d="M2 3.5h12M5 6.5h9M5 9.5h7M2 12.5h12" /></svg>
						</button>
						<button
							type="button"
							class="icon"
							aria-pressed={wrap}
							title={wrap ? `Stop wrapping long lines (${wrapKeys})` : `Wrap long lines (${wrapKeys})`}
							onclick={toggleWrap}
							data-wrap
						>
							<span class="visually-hidden">Wrap long lines</span>
							<svg viewBox="0 0 16 16" aria-hidden="true"
								><path d="M2 4h12M2 8h9.5a2.25 2.25 0 0 1 0 4.5H8m1.5-1.75L7.75 12.5l1.75 1.75M2 12.5h3" /></svg
							>
						</button>
						<span class="sep" aria-hidden="true"></span>
						<div class="font" role="group" aria-label="Editor font size">
							<button
								type="button"
								class="icon"
								title="Smaller text"
								disabled={fontSize <= EDITOR_FONT.min}
								onclick={() => resizeFont(-1)}
								><span class="visually-hidden">Smaller text</span><span aria-hidden="true" class="a a--sm"
									>A</span
								></button
							>
							<span class="size" aria-live="polite">{fontSize}px</span>
							<button
								type="button"
								class="icon"
								title="Larger text"
								disabled={fontSize >= EDITOR_FONT.max}
								onclick={() => resizeFont(1)}
								><span class="visually-hidden">Larger text</span><span aria-hidden="true" class="a">A</span
								></button
							>
						</div>
						<button
							type="button"
							class="btn btn--sm reset"
							class:confirm={confirmReset}
							title="Replace your query with the starter code"
							onclick={reset}>{confirmReset ? 'Click again to reset' : 'Reset'}</button
						>
						<button
							type="button"
							class="icon"
							title="Keyboard shortcuts"
							aria-haspopup="dialog"
							onclick={() => sheet?.open()}
							data-shortcuts-open
						>
							<span class="visually-hidden">Keyboard shortcuts</span>
							<span aria-hidden="true" class="q">?</span>
						</button>
						<EditorSettingsMenu {settings} onchange={changeSetting} />
					</div>
					<button
						type="button"
						class="icon"
						aria-pressed={focus}
						title={focus ? 'Show the problem' : 'Focus mode: hide the problem'}
						onclick={toggleFocus}
					>
						<span class="visually-hidden">Focus mode</span>
						{#if focus}
							<svg viewBox="0 0 16 16" aria-hidden="true"
								><path d="M6 2v4H2M10 2v4h4M6 14v-4H2M10 14v-4h4" /></svg
							>
						{:else}
							<svg viewBox="0 0 16 16" aria-hidden="true"
								><path d="M2 6V2h4M14 6V2h-4M2 10v4h4M14 10v4h-4" /></svg
							>
						{/if}
					</button>
				</div>
				{#key m.slug}
					<SqlEditor
						bind:this={editor}
						doc={openingDoc}
						tables={p.tables}
						{fontSize}
						{wrap}
						vim={settings.vim}
						brackets={settings.brackets}
						guides={settings.guides}
						oncheck={settings.check ? checkQuery : undefined}
						onchange={onEdit}
						onrun={run}
						onsubmit={submit}
						onselection={(on) => (hasSelection = on)}
						onformat={formatQuery}
						onwraptoggle={toggleWrap}
					/>
				{/key}
				{#if editorNote}
					<p class="enote" role="status" transition:fade={{ duration: ms(160) }}>{editorNote}</p>
				{/if}
				<ShortcutsSheet bind:this={sheet} {mac} />
			</div>

			<Splitter
				axis="y"
				value={editorShown}
				min={MIN_EDITOR}
				max={editorMax}
				onresize={resizeEditor}
				onreset={() => resizeEditor(DEFAULT_EDITOR * rightH)}
				label="Resize editor and results"
				controls="pane-editor"
			/>

			<div class="results" bind:this={resultsEl}>
				<div class="toolbar">
					<div
						class="rtabs"
						role="tablist"
						aria-label="Results"
						tabindex="-1"
						onkeydown={resultsKey}
						use:tabstrip={resultsTab}
					>
						{#each RESULT_TABS as t (t.id)}
							<button
								type="button"
								role="tab"
								id="rtab-{t.id}"
								class="rtab"
								class:on={resultsTab === t.id}
								aria-selected={resultsTab === t.id}
								aria-controls="rpanel-{t.id}"
								tabindex={resultsTab === t.id ? 0 : -1}
								onclick={() => selectResults(t.id)}
								>{t.label}{#if t.id === 'custom' && customInput !== null}<span
										class="dot"
										class:live={runOn === 'custom'}
										aria-hidden="true"
									></span>{/if}</button
							>
						{/each}
					</div>
					<!-- The last Run's size and time (chunk 21b), where the eye already is. -->
					{#if resultsTab === 'output' && outcome?.kind === 'ok' && !running}
						{#key outcome}
							<span class="rstat" data-run-stat in:fade={{ duration: ms(200) }}
								>{runStat(outcome.result.rows.length, outcome.ms, MAX_RESULT_ROWS)}</span
							>
						{/key}
					{:else if customOpen}
						<!-- Which data Run uses, where the eye is (critique #18). -->
						<span class="rstat cstat" data-custom-target={runOn === 'custom' ? 'custom' : 'other'}
							>{#if runOn === 'custom'}<span class="live" aria-hidden="true"></span>Run uses this test{:else}Run uses
								{runWhere(runOn)}{/if}</span
						>
					{/if}
					<button
						type="button"
						class="icon max"
						aria-pressed={maxed}
						aria-label="Maximise results"
						title={maxed ? 'Give the editor its room back' : 'Maximise results: shrink the editor'}
						onclick={toggleMaximise}
						data-maximise
					>
						<svg viewBox="0 0 16 16" aria-hidden="true"
							>{#if maxed}<path d="m4 6 4 4 4-4" />{:else}<path d="m4 10 4-4 4 4" />{/if}</svg
						>
					</button>
				</div>
				{#if resultsTab === 'output'}
					<div
						class="out"
						id="rpanel-output"
						role="tabpanel"
						aria-labelledby="rtab-output"
						aria-busy={running}
					>
						{#if runOn === 'custom'}
							<p class="runon" data-run-on="custom">
								<span
									>Run uses <b>your custom test</b> · compared with the reference solution; nothing
									hidden is checked</span
								>
								<span class="links">
									<button type="button" class="link" onclick={editCustom}>Edit it</button>
									<button
										type="button"
										class="link"
										onclick={() => {
											runOn = 0;
											void run();
										}}>Back to the example</button
									>
								</span>
							</p>
						{:else if runOn > 0}
							<p class="runon" data-run-on={runOn + 1}>
								<span
									>Run uses <b>test {runOn + 1}</b> · {p.tests[runOn].name}</span
								>
								<button
									type="button"
									class="link"
									onclick={() => {
										runOn = 0;
										void run();
									}}>Back to the example</button
								>
							</p>
						{/if}
						{#if outcome || (running && waiting)}
							<RunOutput
								{outcome}
								{match}
								selection={ranSelection}
								test={typeof outcomeOn === 'number' && outcomeOn > 0
									? { n: outcomeOn + 1, expected: p.tests[outcomeOn].expected }
									: null}
								custom={outcomeOn === 'custom' ? { reference } : null}
								waiting={running ? waiting : null}
								help={outcomeHelp}
							/>
						{:else}
							<p class="empty">
								Run your query to see its output here. Run uses {runOn === 'custom'
									? 'your custom test'
									: "the example's data"}; Submit checks every hidden test too. To try rows of your
								own, open <b>Custom test</b>.
							</p>
						{/if}
					</div>
				{:else if resultsTab === 'custom'}
					<div class="out custom" id="rpanel-custom" role="tabpanel" aria-labelledby="rtab-custom">
						{#if customInput === null}
							<div class="cempty">
								<p>
									Try your query on rows you write yourself. A custom test starts as a copy of the
									example's rows, written as <code>INSERT</code> statements. Change them, then Run: your
									output shows beside the reference solution's output on the same rows.
								</p>
								<p class="cfine">
									It checks nothing hidden, and never counts toward Submit or your solved status. It
									stays in this browser, with your other progress.
								</p>
								<button type="button" class="btn btn--sm" onclick={createCustom} data-custom-create
									>+ Create a custom test</button
								>
							</div>
						{:else}
							<div class="chead">
								<p class="cnote">
									Only <code>INSERT … VALUES</code> into this problem's tables; nothing hidden is checked.
								</p>
								<div class="ctools">
									<button
										type="button"
										class="btn btn--sm"
										class:confirm={customConfirm === 'reset'}
										title="Replace these rows with the example's"
										onclick={resetCustom}
										data-custom-reset
										>{customConfirm === 'reset' ? 'Click again to reset' : 'Reset to example'}</button
									>
									<button
										type="button"
										class="btn btn--sm"
										class:confirm={customConfirm === 'delete'}
										title="Delete this custom test"
										onclick={deleteCustom}
										data-custom-delete
										>{customConfirm === 'delete' ? 'Click again to delete' : 'Delete'}</button
									>
									<button
										type="button"
										class="btn btn--sm btn--primary"
										aria-disabled={busy}
										title="Run your query on this test ({runKeys} in either editor)"
										onclick={runOnCustom}
										data-custom-run>Run on this test</button
									>
								</div>
							</div>
							{#if customError}
								<div class="box box--fail" role="alert" data-custom-error>
									<p class="head">
										This test's data has an error{#if customError.line !== null}<span class="where"
												>{` · line ${customError.line}, column ${customError.column}`}</span
											>{/if}
									</p>
									<pre class="msg">{customError.message}</pre>
								</div>
							{/if}
							{#if customSaveFailed}
								<p class="cwarn" role="status">
									This browser's storage is full, so this test lasts only until you leave the page.
								</p>
							{/if}
							<div class="ceditor" data-custom-editor>
								{#key m.slug}
									<SqlEditor
										bind:this={customEditor}
										doc={customInput}
										tables={p.tables}
										{fontSize}
										vim={settings.vim}
										brackets={settings.brackets}
										guides={settings.guides}
										label="Custom test rows"
										onchange={onCustomEdit}
										onrun={runOnCustom}
										onsubmit={submit}
									/>
								{/key}
							</div>
						{/if}
					</div>
				{:else}
					<div
						class="out"
						id="rpanel-tests"
						role="tabpanel"
						aria-labelledby="rtab-tests"
						aria-busy={submitting}
					>
						{#if testStates.length}
							<div class="tests" data-submission={submissions}>
								<Verdict
									{verdict}
									states={testStates}
									tests={p.tests}
									{inputs}
									{tableTypes}
									nextHref={inPlan ? (nextLink?.href ?? null) : data.next ? problemHref(data.next.slug) : null}
									nextLabel={inPlan ? (inPlan.next ? 'Next in plan →' : `Back to ${inPlan.title} →`) : undefined}
									listHref={`${resolve('/problems')}/`}
									onruntest={runOnTest}
									oncopytest={copyToCustom}
									customExists={customInput !== null}
									help={verdictHelp}
								>
									{#snippet pending()}
										{#if submitting && waiting}
											<p class="empty">{waiting}</p>
										{:else if submitting && checking >= 0}
											<div class="checking" data-checking>
												<p>
													Test {checking + 1} went past the {DEADLINE_MS / 1000} s limit. Running it again
													with up to {SLOW_CHECK_MS / 1000} s, to see whether your answer is right but slow…
												</p>
												<button type="button" class="btn btn--sm" data-stop onclick={() => engine.stop()}
													>Stop</button
												>
											</div>
										{/if}
									{/snippet}
								</Verdict>
							</div>
						{:else}
							<p class="empty">
								Submit to check your query against every test: the example and {hidden} hidden ones.
							</p>
						{/if}
					</div>
				{/if}
				<p class="visually-hidden" aria-live="polite" data-announce>{announcement}</p>
				<div class="actions">
					<button
						type="button"
						class="btn btn--sm run"
						class:busy={running}
						aria-keyshortcuts={mac ? 'Meta+Enter' : 'Control+Enter'}
						aria-disabled={busy}
						title={hasSelection
							? `Run only the selected SQL on ${runWhere(runOn)} (${runKeys})`
							: `Run on ${runWhere(runOn)} (${runKeys})`}
						onclick={run}
						data-run-selection={hasSelection}
					>
						{#if running}<span class="spin" aria-hidden="true"></span>{/if}
						{hasSelection ? 'Run selection' : 'Run'}
						<kbd aria-hidden="true">{runKeys}</kbd>
					</button>
					<button
						type="button"
						class="btn btn--sm btn--primary submit"
						class:busy={submitting}
						aria-keyshortcuts={mac ? 'Meta+Shift+Enter' : 'Control+Shift+Enter'}
						aria-disabled={busy}
						title="Check against every test ({submitKeys})"
						onclick={submit}
					>
						{#if submitting}<span class="spin" aria-hidden="true"></span>{/if}
						Submit
						<kbd aria-hidden="true">{submitKeys}</kbd>
					</button>
				</div>
			</div>
			{#if confetti}
				{#key confetti}<Confetti />{/key}
			{/if}
		</section>
	</div>
</div>

<style>
	/* Desktop only: below 1024 px or on touch-only devices, the notice replaces the workspace. */
	.narrow {
		display: none;
	}
	@media (max-width: 1023.98px), (hover: none) and (pointer: coarse) {
		.narrow {
			display: block;
		}
		.ws {
			display: none !important;
		}
	}

	.ws {
		display: flex;
		flex-direction: column;
		/* Fills <main>, which the layout sizes to the window below the header. */
		height: 100%;
	}

	/* ---- Problem bar ---- */
	.bar {
		display: flex;
		align-items: center;
		gap: 14px;
		height: 50px;
		padding: 0 16px 0 12px;
		border-top: 1px solid var(--border-soft);
		border-bottom: 1px solid var(--border);
		background: var(--surface);
		flex: none;
	}
	.back {
		display: inline-flex;
		align-items: center;
		gap: 4px;
		padding: 4px 8px;
		border-radius: var(--radius-sm);
		color: var(--text-muted);
		font-size: 0.86rem;
		font-weight: 500;
	}
	.back:hover {
		background: var(--bg-alt);
	}
	svg {
		width: 14px;
		height: 14px;
		fill: none;
		stroke: currentColor;
		stroke-width: 1.7;
		stroke-linecap: round;
		stroke-linejoin: round;
		flex: none;
	}
	h1 {
		display: flex;
		align-items: baseline;
		gap: 10px;
		min-width: 0;
		font-size: 1.02rem;
		letter-spacing: -0.01em;
	}
	.num {
		font-family: var(--font-mono);
		font-size: 0.8rem;
		font-weight: 500;
		color: var(--text-muted);
	}
	.title {
		overflow: hidden;
		white-space: nowrap;
		text-overflow: ellipsis;
	}
	.bar .pill {
		text-transform: capitalize;
		flex: none;
	}
	/* Bookmark toggle beside the title (chunk 12i). */
	.star {
		display: grid;
		place-items: center;
		flex: none;
		width: 30px;
		height: 30px;
		margin-left: -8px;
		border: 0;
		border-radius: var(--radius-sm);
		background: none;
		color: var(--text-muted);
		font-size: 1.02rem;
		cursor: pointer;
		transition:
			color 0.18s var(--ease),
			background 0.18s var(--ease);
	}
	.star:hover {
		background: var(--bg-alt);
		color: var(--text);
	}
	.star.on {
		color: var(--star);
	}
	.star.on :global(svg) {
		animation: pop 0.3s var(--ease);
	}
	@keyframes pop {
		50% {
			transform: scale(1.25);
		}
	}
	.status {
		flex: none;
		font-size: 0.8rem;
		font-weight: 600;
		white-space: nowrap;
	}
	.status--solved {
		color: var(--pass);
	}
	/* A first solve (chunk 21c): the chip springs in, its tick turns once, a ripple goes out. */
	.status.pop {
		position: relative;
		/* Its own stacking layer, so the ripple (z-index -1) sits behind the text, not the bar. */
		isolation: isolate;
		display: inline-block;
		animation: chip-pop 0.46s 0.3s var(--ease-spring) both;
	}
	.status.pop .glyph {
		display: inline-block;
		animation: tick-turn 0.46s 0.3s var(--ease-spring) both;
	}
	.status.pop::after {
		content: '';
		position: absolute;
		inset: -3px -7px;
		border-radius: 999px;
		background: var(--pass-soft);
		box-shadow: 0 0 0 1px color-mix(in srgb, var(--pass) 50%, transparent);
		opacity: 0;
		z-index: -1;
		animation: chip-ripple 0.8s 0.36s var(--ease) both;
	}
	@keyframes chip-pop {
		from {
			opacity: 0;
			transform: scale(0.5);
		}
	}
	@keyframes tick-turn {
		from {
			transform: rotate(-120deg) scale(0.4);
		}
	}
	@keyframes chip-ripple {
		0% {
			opacity: 0.9;
			transform: scale(0.8);
		}
		100% {
			opacity: 0;
			transform: scale(1.25);
		}
	}
	.status--attempted {
		color: var(--warn);
	}
	.pn {
		display: flex;
		gap: 6px;
		margin-left: auto;
		flex: none;
	}
	:global(.btn.btn--sm) {
		height: 32px;
		padding: 0 12px;
		gap: 6px;
		font-size: 0.84rem;
	}
	.off {
		opacity: 0.45;
		pointer-events: none;
	}
	.plan-chip {
		display: inline-flex;
		align-items: center;
		gap: 5px;
		max-width: 320px;
		height: 32px;
		padding: 0 12px;
		margin-right: 4px;
		border: 1px solid var(--accent-line);
		border-radius: 999px;
		background: var(--accent-soft);
		color: var(--text);
		font-size: 0.8rem;
		font-weight: 600;
		white-space: nowrap;
	}
	.plan-chip:hover {
		border-color: var(--accent);
		color: var(--text);
	}
	.plan-name {
		overflow: hidden;
		text-overflow: ellipsis;
		font-weight: 500;
		color: var(--text-muted);
	}

	/* ---- Panes: three cards on the page background (chunk 21c) ---- */
	.panes {
		flex: 1;
		min-height: 0;
		display: grid;
		/* Before the width is measured (first paint), CSS does the clamping. */
		grid-template-columns: clamp(320px, var(--left), calc(100% - 428px)) 8px minmax(0, 1fr);
		padding: 8px;
		background: var(--bg);
	}
	.left,
	.editor,
	.results {
		border: 1px solid var(--pane-border);
		border-radius: var(--radius);
		background: var(--surface);
		box-shadow: var(--pane-depth);
	}
	/* The left and results cards clip their contents to the corners (nothing in them pops out:
	   the confetti is meant to stay inside). The editor card doesn't, so the settings menu can
	   hang below a short editor; its parts round their own corners instead. */
	.left,
	.results {
		overflow: hidden;
	}
	.editor .toolbar {
		border-radius: var(--radius) var(--radius) 0 0;
	}
	.editor :global(.sql-editor) {
		border-radius: 0 0 calc(var(--radius) - 1px) calc(var(--radius) - 1px);
		overflow: hidden;
	}
	.panes.focus {
		grid-template-columns: 1fr;
	}
	.left,
	.right {
		min-width: 0;
		min-height: 0;
	}
	.left {
		display: flex;
		flex-direction: column;
		/* The tab strip shortens a label when the pane is narrow (below). */
		container: left-pane / inline-size;
	}
	.tabs {
		position: relative;
		display: flex;
		height: 42px;
		padding: 0 8px;
		border-bottom: 1px solid var(--border);
		flex: none;
		/* Six tabs can outgrow a narrow pane: scroll sideways (the selected tab scrolls into
		   view), with a fade at whichever edge has more (tabstrip.ts sets data-fade-*). */
		overflow-x: auto;
		overflow-y: hidden;
		scrollbar-width: none;
		--fade-l: 0px;
		--fade-r: 0px;
		mask-image: linear-gradient(
			to right,
			transparent,
			#000 var(--fade-l),
			#000 calc(100% - var(--fade-r)),
			transparent
		);
	}
	.tabs:global([data-fade-l]) {
		--fade-l: 28px;
	}
	.tabs:global([data-fade-r]) {
		--fade-r: 36px;
	}
	.tabs::-webkit-scrollbar {
		display: none;
	}
	/* 16 px between labels (8 px padding a side). */
	.tabs button {
		position: relative;
		display: inline-flex;
		align-items: center;
		flex: none;
		white-space: nowrap;
		padding: 0 8px;
		border: 0;
		background: none;
		color: var(--text-muted);
		font-size: 0.86rem;
		font-weight: 500;
		cursor: pointer;
		transition: color var(--dur-feedback) var(--ease);
	}
	.tabs button:hover {
		color: var(--text);
	}
	.tabs button.on {
		color: var(--text);
	}
	.tabs .short {
		display: none;
	}
	@container left-pane (max-width: 480px) {
		.tabs .long {
			display: none;
		}
		.tabs .short {
			display: inline;
		}
	}
	/* The underline: per tab until hydrated, then one bar that slides to the selected tab. */
	.tabs button::after,
	.tabs:global([data-ink])::after {
		content: '';
		position: absolute;
		bottom: 0;
		height: 2px;
		border-radius: 2px;
		background: var(--accent);
	}
	.tabs button::after {
		left: 6px;
		right: 6px;
		transform: scaleX(0);
		transition: transform 0.2s var(--ease);
	}
	.tabs button.on::after {
		transform: scaleX(1);
	}
	.tabs:global([data-ink]) button::after {
		display: none;
	}
	.tabs:global([data-ink])::after {
		left: 6px;
		width: calc(var(--ink-w) - 12px);
		transform: translateX(var(--ink-x));
	}
	.tabs:global([data-ink='slide'])::after {
		transition:
			transform 180ms var(--ease),
			width 180ms var(--ease);
	}
	.tabs button:focus-visible {
		outline-offset: -4px;
	}
	.body {
		flex: 1;
		min-height: 0;
		overflow-y: auto;
		overscroll-behavior: contain;
	}
	.panel {
		padding: 20px 24px 40px;
	}
	/* A tab switch fades the new panel in (120 ms), on both tab strips. */
	.panel,
	.out {
		animation: panel-in 120ms var(--ease) both;
	}
	@keyframes panel-in {
		from {
			opacity: 0;
		}
	}
	/* Tab stop after the tab strip (ARIA tabs pattern): from here the arrow keys scroll the pane. */
	.panel:focus-visible {
		outline-offset: -3px;
		border-radius: 0;
	}
	.tags {
		display: flex;
		flex-wrap: wrap;
		gap: 6px;
		margin-bottom: 18px;
	}
	.tag {
		padding: 2px 10px;
		border: 1px solid var(--border);
		border-radius: 999px;
		color: var(--text-muted);
		font-size: 0.76rem;
	}
	.tag:hover {
		border-color: var(--accent);
		color: var(--accent);
	}
	.tag--domain {
		border-style: dashed;
	}
	.rules {
		display: grid;
		gap: 4px;
		margin-top: 20px;
		padding: 12px 14px;
		border-radius: var(--radius-sm);
		background: var(--bg-alt);
		list-style: none;
		font-size: 0.84rem;
		color: var(--text-muted);
	}
	.rules b {
		display: inline-block;
		min-width: 112px;
		color: var(--text);
		font-weight: 500;
	}
	.panel h2 {
		margin: 28px 0 10px;
		font-family: var(--font-mono);
		font-size: 0.74rem;
		font-weight: 500;
		letter-spacing: 0.08em;
		text-transform: uppercase;
		color: var(--accent);
	}
	.panel h3 {
		margin: 14px 0 6px;
		font-size: 0.86rem;
		font-weight: 500;
	}
	.schemas {
		display: grid;
		gap: 10px;
	}
	.checks {
		margin-top: 8px;
		font-size: 0.82rem;
		color: var(--text-muted);
	}
	.added {
		margin-top: 28px;
		font-family: var(--font-mono);
		font-size: 0.72rem;
		color: var(--text-faint);
	}
	/* Notes tab: the textarea fills the pane. */
	.notes {
		display: flex;
		flex-direction: column;
		min-height: 100%;
		padding-bottom: 20px;
	}
	.notes textarea {
		flex: 1;
		min-height: 240px;
		width: 100%;
		padding: 12px 14px;
		border: 1px solid var(--border);
		border-radius: var(--radius-sm);
		background: var(--code-bg);
		color: var(--text);
		font-family: var(--font-mono);
		font-size: 0.84rem;
		line-height: 1.6;
		resize: none;
		transition: border-color 0.18s var(--ease);
	}
	.notes textarea:hover {
		border-color: var(--text-faint);
	}
	.notes textarea:focus-visible {
		outline: 2px solid var(--accent);
		outline-offset: 1px;
		border-color: var(--accent);
	}
	.notes textarea::placeholder {
		color: var(--text-faint);
	}
	.note-foot {
		display: flex;
		gap: 12px;
		min-height: 1.4em;
		margin-top: 8px;
		font-size: 0.78rem;
		color: var(--text-faint);
	}
	.note-failed {
		color: var(--fail);
	}
	.note-count {
		margin-left: auto;
		font-family: var(--font-mono);
		font-variant-numeric: tabular-nums;
	}
	.note-count.full {
		color: var(--warn);
	}
	.lead {
		margin-bottom: 16px;
		font-size: 0.88rem;
		color: var(--text-muted);
	}
	.tbl {
		display: grid;
		gap: 8px;
		margin-bottom: 26px;
	}
	.ddl summary {
		cursor: pointer;
		font-size: 0.86rem;
		font-weight: 500;
		color: var(--accent);
	}
	.ddl pre {
		margin-top: 10px;
		padding: 12px 14px;
		border: 1px solid var(--border-soft);
		border-radius: var(--radius-sm);
		background: var(--code-bg);
		font-size: 0.8rem;
		line-height: 1.6;
		overflow-x: auto;
	}

	/* ---- Hints, solution, submissions ---- */
	.count {
		display: inline-grid;
		place-items: center;
		min-width: 18px;
		height: 18px;
		margin-left: 6px;
		padding: 0 5px;
		border-radius: 999px;
		background: var(--bg-alt);
		font-family: var(--font-mono);
		font-size: 0.66rem;
		color: var(--text-muted);
	}
	.zero {
		margin-bottom: 18px;
	}
	.linkish {
		padding: 0;
		border: 0;
		background: none;
		color: var(--accent);
		font: inherit;
		text-decoration: underline;
		text-underline-offset: 2px;
		cursor: pointer;
	}
	.panel kbd {
		padding: 1px 6px;
		border: 1px solid var(--border);
		border-bottom-width: 2px;
		border-radius: 4px;
		background: var(--surface-2);
		font-family: var(--font-mono);
		font-size: 0.72rem;
	}
	.hints {
		display: grid;
		gap: 10px;
		list-style: none;
		padding: 0;
	}
	.hint {
		display: grid;
		grid-template-columns: 26px minmax(0, 1fr);
		align-items: center;
		gap: 12px;
		min-height: 52px;
		padding: 12px 14px;
		border: 1px dashed var(--border);
		border-radius: var(--radius);
		transition:
			background-color var(--dur-entry) var(--ease),
			border-color var(--dur-entry) var(--ease);
	}
	.hint.shown {
		align-items: start;
		border-style: solid;
		border-color: var(--accent-line);
		background: var(--accent-soft);
	}
	.hint-n {
		display: grid;
		place-items: center;
		width: 26px;
		height: 26px;
		border-radius: 50%;
		background: var(--bg-alt);
		font-family: var(--font-mono);
		font-size: 0.75rem;
		font-weight: 600;
		color: var(--text-muted);
		transition:
			background-color var(--dur-entry) var(--ease),
			color var(--dur-entry) var(--ease);
	}
	.hint.shown .hint-n {
		background: var(--accent);
		color: var(--on-accent);
	}
	.hint:not(.shown, .locked) {
		border-color: var(--accent-line);
	}
	.hint.locked .hint-n {
		opacity: 0.7;
	}
	.hint p {
		margin: 2px 0 0;
		font-size: 0.92rem;
		line-height: 1.6;
	}
	/* A long run of SQL wraps inside the card instead of widening it. */
	.hint p code {
		overflow-wrap: anywhere;
		-webkit-box-decoration-break: clone;
		box-decoration-break: clone;
	}
	/* An unrevealed hint: blurred lines where its text will be, the button (or a lock) on top. */
	.veil {
		display: grid;
		align-items: center;
		justify-items: center;
	}
	.veil > * {
		grid-area: 1 / 1;
	}
	/* Blurred layers stack above plain content, so what sits on them is lifted explicitly. */
	.veil > :not(.ghost),
	.gate-card {
		position: relative;
		z-index: 1;
	}
	.ghost,
	.ghost-code {
		pointer-events: none;
		user-select: none;
	}
	.ghost {
		display: grid;
		gap: 15px;
		justify-self: stretch;
		padding: 7px 0;
		filter: blur(3.5px);
		opacity: 0.5;
	}
	.ghost span {
		display: block;
		height: 8px;
		border-radius: 4px;
		background: var(--text-faint);
	}
	.hint.locked .ghost {
		filter: blur(4px);
		opacity: 0.28;
	}
	.veil .btn {
		box-shadow: 0 6px 18px -8px var(--shadow);
	}
	.hint-locked {
		display: inline-flex;
		align-items: center;
		gap: 6px;
		padding: 2px 10px;
		border-radius: 999px;
		background: var(--surface);
		font-size: 0.82rem;
		color: var(--text-faint);
	}
	.hint-locked svg {
		width: 12px;
		height: 12px;
		fill: none;
		stroke: currentColor;
		stroke-width: 1.4;
	}
	/* Just revealed: the text sharpens out of the blur (240 ms). */
	.unveil {
		animation: unveil var(--dur-entry) var(--ease) backwards;
	}
	@keyframes unveil {
		from {
			opacity: 0;
			filter: blur(6px);
		}
		50% {
			opacity: 1;
		}
		to {
			filter: blur(0);
		}
	}
	.after {
		margin-top: 16px;
		font-size: 0.86rem;
		color: var(--text-muted);
	}
	/* The Solution gate: the answer's shape, blurred, under a card that asks you to try first. */
	.gate {
		position: relative;
		display: grid;
		/* The ghost lines never widen the gate; they are cut at its edge. */
		grid-template-columns: minmax(0, 1fr);
		min-height: 280px;
		border: 1px solid var(--border);
		border-radius: var(--radius);
		background: var(--code-bg);
		overflow: hidden;
	}
	.gate > * {
		grid-area: 1 / 1;
	}
	.ghost-code {
		display: grid;
		align-content: start;
		gap: 12px;
		padding: 20px 22px;
		font-family: var(--font-mono);
		font-size: 0.8rem;
		filter: blur(4px);
		opacity: 0.6;
	}
	.gl {
		display: flex;
		gap: 1ch;
		height: 9px;
		min-width: 0;
		overflow: hidden;
	}
	.gl span {
		flex: none;
	}
	.gl span {
		height: 100%;
		border-radius: 3px;
		background: var(--text-faint);
	}
	.gl span.kw {
		background: var(--syn-keyword);
	}
	.gate-card {
		display: grid;
		justify-items: start;
		gap: 12px;
		align-self: center;
		justify-self: center;
		max-width: min(440px, calc(100% - 40px));
		margin: 24px 0;
		padding: 20px 22px;
		border: 1px solid var(--border);
		border-radius: var(--radius);
		background: var(--surface);
		box-shadow:
			var(--card-depth),
			0 18px 40px -22px var(--shadow);
	}
	.panel .gate h2 {
		margin: 0;
		font-family: var(--font-display);
		font-size: 1.1rem;
		font-weight: 600;
		letter-spacing: -0.01em;
		text-transform: none;
		color: var(--text);
	}
	.gate p {
		margin: 0;
		font-size: 0.9rem;
		color: var(--text-muted);
		max-width: 52ch;
	}
	.sol-head {
		display: flex;
		align-items: center;
		justify-content: space-between;
		gap: 12px;
		margin-bottom: 10px;
	}
	.panel .sol-head h2 {
		margin: 0;
	}
	.explain {
		margin-top: 22px;
	}
	.alt {
		display: grid;
		gap: 8px;
		margin-bottom: 18px;
	}
	.alt-note {
		margin: 0;
		font-size: 0.88rem;
		color: var(--text-muted);
	}
	.subs {
		display: grid;
		gap: 8px;
		list-style: none;
		padding: 0;
	}
	.sub {
		border: 1px solid var(--border);
		border-radius: var(--radius-sm);
		background: var(--surface);
	}
	.sub[open] {
		border-color: var(--accent-line);
	}
	.sub summary {
		display: flex;
		align-items: center;
		gap: 12px;
		padding: 9px 12px;
		font-size: 0.84rem;
		cursor: pointer;
		list-style: none;
	}
	.sub summary::-webkit-details-marker {
		display: none;
	}
	.sub summary::after {
		content: '';
		width: 7px;
		height: 7px;
		margin-left: 4px;
		border-right: 1.6px solid var(--text-faint);
		border-bottom: 1.6px solid var(--text-faint);
		transform: rotate(-45deg);
		transition: transform 0.18s var(--ease);
	}
	.sub[open] summary::after {
		transform: rotate(45deg);
	}
	.sub summary:hover {
		background: var(--bg-alt);
	}
	.sub .pill {
		min-width: 104px;
		justify-content: center;
	}
	.sub-tests,
	.sub-ms {
		font-family: var(--font-mono);
		font-size: 0.76rem;
		color: var(--text-muted);
	}
	.sub time {
		margin-left: auto;
		font-size: 0.8rem;
		color: var(--text-faint);
		white-space: nowrap;
	}
	.sub-body {
		display: grid;
		justify-items: start;
		gap: 10px;
		padding: 2px 12px 12px;
	}
	.sub-body :global(.sqlblock) {
		justify-self: stretch;
	}
	.loaded {
		flex: none;
		margin: 0;
		padding: 9px 16px;
		border-top: 1px solid var(--accent-line);
		background: var(--accent-soft);
		font-size: 0.84rem;
	}

	/* ---- Editor tools ---- */
	.sep {
		width: 1px;
		height: 18px;
		margin: 0 2px;
		background: var(--border);
	}
	.q {
		font-family: var(--font-display);
		font-size: 0.92rem;
		font-weight: 600;
		line-height: 1;
	}
	.enote {
		flex: none;
		margin: 0;
		padding: 8px 16px;
		border-top: 1px solid var(--warn-soft);
		background: var(--warn-soft);
		font-size: 0.82rem;
	}

	/* ---- Right pane ---- */
	.right {
		display: grid;
		/* minmax(0, …): wide results scroll inside their pane instead of widening it. */
		grid-template-columns: minmax(0, 1fr);
		grid-template-rows: 56% 8px minmax(0, 1fr);
	}
	/* The results growing or maximising eases the splitter (260 ms); drags never animate. */
	.right.easing {
		transition: grid-template-rows 260ms var(--ease);
	}
	.editor,
	.results {
		display: flex;
		flex-direction: column;
		min-height: 0;
	}
	/* The confetti covers the whole column (it flies up over the editor and falls). */
	.right {
		position: relative;
	}
	.toolbar {
		display: flex;
		align-items: center;
		gap: 10px;
		height: 42px;
		padding: 0 10px 0 16px;
		border-bottom: 1px solid var(--border);
		flex: none;
	}
	.tools {
		display: flex;
		align-items: center;
		gap: 8px;
		margin-left: auto;
	}
	.font {
		display: flex;
		align-items: center;
	}
	.font .icon {
		margin-left: 0;
	}
	.icon:disabled {
		opacity: 0.4;
		cursor: default;
	}
	.a {
		font-family: var(--font-display);
		font-size: 0.95rem;
		font-weight: 600;
		line-height: 1;
	}
	.a--sm {
		font-size: 0.72rem;
	}
	.size {
		min-width: 34px;
		text-align: center;
		font-family: var(--font-mono);
		font-size: 0.7rem;
		color: var(--text-faint);
	}
	.reset.confirm {
		border-color: var(--fail);
		color: var(--fail);
	}
	.icon {
		display: grid;
		place-items: center;
		width: 30px;
		height: 30px;
		border: 1px solid transparent;
		border-radius: var(--radius-sm);
		background: none;
		color: var(--text-muted);
		cursor: pointer;
	}
	.icon:hover,
	.icon[aria-pressed='true'] {
		border-color: var(--border);
		color: var(--accent);
	}
	.rtabs {
		position: relative;
		display: flex;
		gap: 14px;
		height: 100%;
	}
	.rtab {
		position: relative;
		padding: 0 4px;
		height: 100%;
		display: grid;
		grid-auto-flow: column;
		place-items: center;
		border: 0;
		background: none;
		font-size: 0.86rem;
		font-weight: 500;
		color: var(--text-faint);
		cursor: pointer;
		transition: color var(--dur-feedback) var(--ease);
	}
	.rtab:hover {
		color: var(--text);
	}
	.rtab:focus-visible {
		outline-offset: -4px;
	}
	.tests {
		display: grid;
		grid-template-columns: minmax(0, 1fr);
	}
	.rtab.on {
		color: var(--text);
	}
	/* The underline: per tab until hydrated, then one bar that slides (tabstrip.ts). */
	.rtab.on::after,
	.rtabs:global([data-ink])::after {
		content: '';
		position: absolute;
		left: 0;
		bottom: -1px;
		height: 2px;
		background: var(--accent);
	}
	.rtab.on::after {
		right: 0;
	}
	.rtabs:global([data-ink]) .rtab::after {
		display: none;
	}
	.rtabs:global([data-ink])::after {
		width: var(--ink-w);
		transform: translateX(var(--ink-x));
	}
	.rtabs:global([data-ink='slide'])::after {
		transition:
			transform 180ms var(--ease),
			width 180ms var(--ease);
	}
	.rstat {
		margin-left: auto;
		display: inline-flex;
		align-items: center;
		gap: 6px;
		font-family: var(--font-mono);
		font-size: 0.74rem;
		font-variant-numeric: tabular-nums;
		color: var(--text-muted);
		white-space: nowrap;
	}
	.cstat {
		font-family: var(--font-body);
		font-size: 0.8rem;
	}
	.cstat .live {
		width: 7px;
		height: 7px;
		border-radius: 50%;
		background: var(--accent);
	}
	/* Maximise results: after the stat, or at the right when there is none. */
	.max {
		flex: none;
		margin-left: auto;
	}
	.rstat + .max {
		margin-left: 0;
	}
	.out {
		flex: 1;
		min-height: 0;
		overflow: auto;
		padding: 12px 16px 16px;
	}
	.empty {
		color: var(--text-faint);
		font-size: 0.88rem;
	}
	.checking {
		display: flex;
		align-items: center;
		gap: 12px;
		color: var(--text-muted);
		font-size: 0.88rem;
	}
	.runon {
		display: flex;
		flex-wrap: wrap;
		align-items: center;
		justify-content: space-between;
		gap: 4px 12px;
		margin-bottom: 12px;
		padding: 8px 12px;
		border: 1px solid var(--accent-line);
		border-radius: var(--radius-sm);
		background: var(--accent-soft);
		font-size: 0.84rem;
	}
	.runon b {
		font-weight: 600;
	}
	.runon .link {
		padding: 0;
		border: 0;
		background: none;
		color: var(--accent);
		font: inherit;
		font-weight: 500;
		text-decoration: underline;
		text-underline-offset: 2px;
		cursor: pointer;
	}
	.runon .link:hover {
		color: var(--accent-hover);
	}
	.runon .links {
		display: inline-flex;
		gap: 14px;
	}
	/* A dot on the Custom test tab: a test exists (hollow), Run uses it (filled). */
	.dot {
		display: inline-block;
		width: 7px;
		height: 7px;
		margin-left: 6px;
		border: 1.5px solid var(--accent);
		border-radius: 50%;
		vertical-align: 1px;
	}
	.dot.live {
		background: var(--accent);
	}
	/* Custom test tab: notes and tools on top, the INSERT editor fills the rest. */
	.out.custom {
		display: flex;
		flex-direction: column;
		gap: 10px;
		padding: 12px 16px;
	}
	.cempty {
		display: grid;
		justify-items: start;
		gap: 10px;
		max-width: 62ch;
		font-size: 0.88rem;
		color: var(--text-muted);
	}
	.cfine {
		font-size: 0.82rem;
		color: var(--text-faint);
	}
	.chead {
		display: flex;
		flex-wrap: wrap;
		align-items: center;
		justify-content: space-between;
		gap: 8px 16px;
		flex: none;
	}
	.cnote {
		flex: 1 1 220px;
		font-size: 0.8rem;
		color: var(--text-muted);
	}
	/* One compact row of buttons (critique #18). */
	.ctools {
		display: flex;
		flex-wrap: nowrap;
		gap: 6px;
	}
	.ctools :global(.btn.btn--sm) {
		height: 28px;
		padding: 0 10px;
		font-size: 0.8rem;
		white-space: nowrap;
	}
	.ctools .confirm {
		border-color: var(--fail);
		color: var(--fail);
	}
	.cwarn {
		flex: none;
		padding: 6px 10px;
		border-radius: var(--radius-sm);
		background: var(--warn-soft);
		color: var(--warn);
		font-size: 0.82rem;
	}
	.ceditor {
		display: flex;
		flex: 1;
		min-height: 140px;
		border: 1px solid var(--border);
		border-radius: var(--radius-sm);
		overflow: hidden;
	}
	.box {
		display: grid;
		flex: none;
		gap: 6px;
		padding: 10px 14px;
		border: 1px solid;
		border-radius: var(--radius-sm);
		font-size: 0.86rem;
	}
	.box--fail {
		border-color: var(--fail);
		background: var(--fail-soft);
	}
	.box .head {
		font-weight: 600;
		color: var(--fail);
	}
	.box .where {
		font-weight: 500;
	}
	.box .msg {
		margin: 0;
		font-family: var(--font-mono);
		font-size: 0.8rem;
		white-space: pre-wrap;
		color: var(--text);
	}
	/* Run / Submit: the results card's footer (chunk 21c). */
	.actions {
		display: flex;
		align-items: center;
		justify-content: flex-end;
		gap: 8px;
		height: 52px;
		padding: 0 10px;
		border-top: 1px solid var(--border-soft);
		background: var(--surface-2);
		flex: none;
	}
	/* Run / Submit carry their shortcut inside the button. */
	.actions .run,
	.actions .submit {
		height: 36px;
		padding: 0 8px 0 14px;
		gap: 10px;
		font-size: 0.88rem;
	}
	.actions kbd {
		display: inline-grid;
		place-items: center;
		min-width: 30px;
		height: 22px;
		padding: 0 6px;
		border: 1px solid var(--border);
		border-bottom-width: 2px;
		border-radius: 4px;
		background: var(--surface-2);
		/* The body font draws ⌘ ⇧ ↵ larger and clearer than the mono font. */
		font-family: var(--font-body);
		font-size: 0.8rem;
		font-weight: 500;
		line-height: 1;
		letter-spacing: 0.06em;
		color: var(--text-muted);
	}
	.actions .submit kbd {
		border-color: color-mix(in srgb, var(--on-accent) 32%, transparent);
		/* Darken, never lighten: a white tint under white text fell to 4.1:1 in light mode (axe on
		   CI, where the label is "Ctrl+Shift+Enter"; axe skips the Mac's ⌘⇧↵ symbols). */
		background: rgba(0, 0, 0, 0.18);
		color: var(--on-accent);
	}
	.run.busy,
	.submit.busy {
		cursor: progress;
	}
	.spin {
		width: 12px;
		height: 12px;
		border: 2px solid currentColor;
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
		.spin {
			animation-duration: 2s;
		}
	}
	.actions .btn:disabled {
		opacity: 0.5;
		cursor: not-allowed;
	}
</style>
