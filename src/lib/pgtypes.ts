// Postgres type OIDs, for showing results (alignment, header tooltips). Not used for grading:
// the grader has its own rules (src/lib/grader/compare.ts).

const NAMES: Record<number, string> = {
	16: 'boolean',
	18: 'char',
	20: 'bigint',
	21: 'smallint',
	23: 'integer',
	25: 'text',
	26: 'oid',
	114: 'json',
	700: 'real',
	701: 'double precision',
	790: 'money',
	1042: 'character',
	1043: 'varchar',
	1082: 'date',
	1083: 'time',
	1114: 'timestamp',
	1184: 'timestamptz',
	1186: 'interval',
	1700: 'numeric',
	2950: 'uuid',
	3802: 'jsonb'
};

const NUMERIC = new Set([20, 21, 23, 26, 700, 701, 790, 1700]);

export function typeName(oid: number): string | undefined {
	return NAMES[oid];
}

/** Postgres's long type spellings, shortened for display (`timestamp without time zone`). */
export function shortType(name: string): string {
	return name
		.replace(/^timestamp(\(\d+\))? without time zone$/, 'timestamp$1')
		.replace(/^timestamp(\(\d+\))? with time zone$/, 'timestamptz$1')
		.replace(/^time(\(\d+\))? without time zone$/, 'time$1')
		.replace(/^character varying/, 'varchar')
		.replace(/^double precision$/, 'float8');
}

/** Numbers are right-aligned in result tables. */
export function isNumericType(oid: number): boolean {
	return NUMERIC.has(oid);
}
