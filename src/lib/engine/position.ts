/**
 * Turns a Postgres error position (a 1-based character offset into the user's SQL, already
 * shifted past the cursor prefix by session.ts) into a 1-based line and column.
 * Postgres counts characters, not UTF-16 units, so this walks code points.
 */
export function lineColumn(sql: string, position: number): { line: number; column: number } | null {
	if (!Number.isInteger(position) || position < 1) return null;
	let line = 1;
	let column = 1;
	let i = 1;
	for (const ch of sql) {
		if (i === position) return { line, column };
		if (ch === '\n') {
			line++;
			column = 1;
		} else column++;
		i++;
	}
	// Postgres may point just past the end ("syntax error at end of input").
	return i === position ? { line, column } : null;
}
