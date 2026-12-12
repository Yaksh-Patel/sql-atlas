/**
 * Blurred placeholders for content that is hidden until asked for (chunk 21b): unrevealed hints
 * and the Solution gate. They give the hidden thing its rough shape (how many lines, how long,
 * where the keywords sit) without putting any of its text in the page: the real text must not
 * be in the DOM until it is revealed. Pure, so it prerenders and is unit-tested.
 */

/** Line widths in % for a paragraph of `text`, wrapped at about `perLine` characters. */
export function ghostLines(text: string, perLine = 64, maxLines = 4): number[] {
	const lines = Math.min(maxLines, Math.max(1, Math.ceil(text.length / perLine)));
	// Full lines vary a little, as wrapped text does; the last line is as long as what is left.
	const full = [96, 91, 98, 93];
	const rest = text.length - (lines - 1) * perLine;
	const last = lines === Math.ceil(text.length / perLine) ? Math.round((rest / perLine) * 100) : 88;
	return Array.from({ length: lines }, (_, i) =>
		i < lines - 1 ? full[i % full.length] : Math.min(96, Math.max(28, last))
	);
}

export interface GhostWord {
	/** Width in characters. */
	ch: number;
	/** Drawn in the keyword colour. */
	kw: boolean;
}
export interface GhostLine {
	/** Leading spaces. */
	indent: number;
	words: GhostWord[];
}

const KEYWORD = /^[A-Z][A-Z_]+$/;

/**
 * The shape of a SQL text: per line, its indent and its words' lengths, with all-caps words
 * marked as keywords. At least `minLines` lines (repeating the text's shape), at most `maxLines`.
 */
export function codeShape(sql: string, minLines = 9, maxLines = 12): GhostLine[] {
	const src = sql
		.replace(/\t/g, '    ')
		.split('\n')
		.filter((l) => l.trim() !== '');
	if (src.length === 0) return [];
	const out: GhostLine[] = [];
	for (let i = 0; out.length < Math.max(minLines, Math.min(src.length, maxLines)); i++) {
		const line = src[i % src.length];
		out.push({
			indent: Math.min(16, line.length - line.trimStart().length),
			words: line
				.trim()
				.split(/\s+/)
				.slice(0, 8)
				.map((w) => ({ ch: Math.min(18, w.length), kw: KEYWORD.test(w) }))
		});
		if (out.length >= maxLines) break;
	}
	return out;
}
