// Display preferences (theme now; pane sizes later). Not progress: that goes through
// ProgressStore. Every key on this origin is prefixed, because yaksh-patel.github.io is
// shared with the personal site and ML Atlas.

export const STORAGE_PREFIX = 'sql-atlas:v1:';
export const PREFS_KEY = `${STORAGE_PREFIX}prefs`;

export type Theme = 'light' | 'dark';

export interface Prefs {
	/** Absent until the user picks one; until then the site follows the OS. */
	theme?: Theme;
	/** The problem list's last query string (no `?`), restored when /problems opens bare. */
	lastFilters?: string;
	/** Workspace layout. Sizes are fractions (0–1) of the container, clamped on use. */
	panes?: {
		/** Left pane width. */
		left?: number;
		/** Editor height within the right pane. */
		editor?: number;
		/** Focus mode: left pane hidden. */
		focus?: boolean;
	};
	/** Editor font size in px (EDITOR_FONT.min–max). */
	editorFontSize?: number;
	/** Wrap long lines in the editor (Alt-Z). */
	editorWrap?: boolean;
}

export const EDITOR_FONT = { min: 11, max: 22, default: 14 } as const;

/** The saved editor font size, or the default when it is missing or out of range. */
export function editorFontSize(prefs: Prefs): number {
	const v = prefs.editorFontSize;
	return typeof v === 'number' && Number.isInteger(v) && v >= EDITOR_FONT.min && v <= EDITOR_FONT.max
		? v
		: EDITOR_FONT.default;
}

export function readPrefs(): Prefs {
	try {
		const raw = localStorage.getItem(PREFS_KEY);
		const parsed: unknown = raw ? JSON.parse(raw) : {};
		return parsed && typeof parsed === 'object' ? (parsed as Prefs) : {};
	} catch {
		return {};
	}
}

export function writePrefs(patch: Partial<Prefs>): void {
	try {
		localStorage.setItem(PREFS_KEY, JSON.stringify({ ...readPrefs(), ...patch }));
	} catch {
		// Private mode or storage full: the choice lasts for this page only.
	}
}
