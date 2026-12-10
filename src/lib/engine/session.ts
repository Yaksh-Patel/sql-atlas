/**
 * Engine session rules shared by the build (Node) and the browser worker (chunk 6).
 *
 * Expected outputs are computed at build time and compared with the user's results in the browser,
 * so both sides must run queries in exactly the same way: same start params, same session
 * settings, values read as Postgres text, and the same read-only cursor wrapper.
 * ARCHITECTURE §3 explains each rule; docs/spikes/engine.md has the measurements.
 */
import type { PGliteInterface } from '@electric-sql/pglite';

/** The engine version every artifact is built against. Keep in step with package.json. */
export const PGLITE_VERSION = '0.6.1';

/**
 * PGlite 0.6.1's own start params. Passing `startParams` replaces them, so they are repeated here.
 * Re-check them in node_modules/@electric-sql/pglite when upgrading.
 */
const PGLITE_DEFAULT_START_PARAMS = [
	'--single', '-F', '-O', '-j',
	'-c', 'search_path=public',
	'-c', 'exit_on_error=false',
	'-c', 'log_checkpoints=false',
	'-c', 'max_worker_processes=0',
	'-c', 'max_parallel_workers=0',
	'-c', 'max_parallel_workers_per_gather=0',
	'-c', 'io_method=sync',
	'-c', 'max_parallel_maintenance_workers=0'
];

/** Lower memory per tab (spike: ~400 MB). Never set `initialMemory`; below 128 MB PGlite hangs. */
export const START_PARAMS = [
	...PGLITE_DEFAULT_START_PARAMS,
	'-c', 'shared_buffers=16MB',
	'-c', 'max_connections=5'
];

const SESSION_SQL =
	"SET TimeZone = 'UTC'; SET DateStyle = 'ISO, YMD'; SET IntervalStyle = 'postgres'";

/** A user query may return at most this many rows; one more is fetched to detect "too many". */
export const MAX_RESULT_ROWS = 10_000;
const CURSOR_PREFIX = 'DECLARE user_q NO SCROLL CURSOR FOR ';

export type Cell = string | null;
export interface Column {
	name: string;
	/** Postgres type OID; the grader normalises values by it. */
	type: number;
}
export interface ResultSet {
	columns: Column[];
	rows: Cell[][];
}

export class QueryError extends Error {
	constructor(
		message: string,
		/** 1-based character offset into the user's SQL, when Postgres reported one. */
		readonly position: number | null,
		readonly code: string | null
	) {
		super(message);
		this.name = 'QueryError';
	}
}

type Parsers = Record<number, (s: string) => string>;

/** One engine with its session prepared. Create with `openSession`. */
export interface Session {
	db: PGliteInterface;
	parsers: Parsers;
}

/**
 * Applies the session settings and registers an identity parser for every type, so every value
 * arrives as the text Postgres printed. Call again after creating types (`refreshParsers`).
 */
export async function openSession(db: PGliteInterface): Promise<Session> {
	await db.waitReady;
	await db.exec(SESSION_SQL);
	const session: Session = { db, parsers: {} };
	await refreshParsers(session);
	return session;
}

export async function refreshParsers(session: Session): Promise<void> {
	const oids = await session.db.query<{ oid: number }>('SELECT oid::int AS oid FROM pg_type');
	session.parsers = Object.fromEntries(oids.rows.map((r) => [r.oid, (s: string) => s]));
}

/** Creates (or recreates) a schema and runs the given SQL inside it. */
export async function loadSchema(session: Session, schema: string, ...sql: string[]): Promise<void> {
	assertSchemaName(schema);
	await session.db.exec(
		`DROP SCHEMA IF EXISTS ${schema} CASCADE; CREATE SCHEMA ${schema}; SET search_path TO ${schema};`
	);
	try {
		for (const s of sql) await session.db.exec(s);
	} finally {
		await session.db.exec('SET search_path TO public');
	}
	await refreshParsers(session);
}

/**
 * Loads a custom test (chunk 12b): the problem's tables plus the solver's own rows, in `schema`.
 * Call only with input that passed `checkTestInput`. A Postgres error in the rows (a bad date, a
 * missing foreign key) becomes a QueryError whose position points into `input`; the schema is
 * then left with empty tables, so the caller must not treat it as loaded.
 */
export async function loadCustomSchema(
	session: Session,
	schema: string,
	schemaSql: string,
	input: string
): Promise<void> {
	await loadSchema(session, schema, schemaSql);
	await session.db.exec(`SET search_path TO ${schema}`);
	try {
		// One exec: Postgres runs the statements as one implicit transaction, so an error leaves
		// no half-loaded rows behind.
		await session.db.exec(input);
	} catch (e) {
		throw toQueryError(e, 0);
	} finally {
		await session.db.exec('SET search_path TO public');
	}
}

export async function dropSchema(session: Session, schema: string): Promise<void> {
	assertSchemaName(schema);
	await session.db.exec(`DROP SCHEMA IF EXISTS ${schema} CASCADE`);
}

const NOT_A_QUERY = 'Only SELECT queries are graded. Start with SELECT or WITH.';
const EMPTY_QUERY = 'Write a query first.';
const MULTIPLE_STATEMENTS = 'Only one statement is graded. Remove the extra statements.';

/**
 * Cheap pre-check before running: returns a message for the user, or null when the SQL starts
 * like a query. The read-only cursor is the real guard; this only gives a friendlier message.
 */
export function checkQueryShape(sql: string): string | null {
	const rest = stripLeadingComments(sql);
	if (rest === '' || /^;+\s*$/.test(rest)) return EMPTY_QUERY;
	if (rest.startsWith('(')) return null;
	const word = /^[A-Za-z]+/.exec(rest)?.[0]?.toUpperCase();
	return word && ['SELECT', 'WITH', 'VALUES', 'TABLE'].includes(word) ? null : NOT_A_QUERY;
}

/** The 1-based position of the first thing after leading spaces and comments (the first keyword). */
export function queryStart(sql: string): number {
	return sql.length - stripLeadingComments(sql).length + 1;
}

function stripLeadingComments(sql: string): string {
	let s = sql.trimStart();
	for (;;) {
		if (s.startsWith('--')) {
			const nl = s.indexOf('\n');
			s = nl === -1 ? '' : s.slice(nl + 1).trimStart();
		} else if (s.startsWith('/*')) {
			// Postgres block comments nest.
			let depth = 0;
			let i = 0;
			for (; i < s.length; i++) {
				if (s.startsWith('/*', i)) (depth++, i++);
				else if (s.startsWith('*/', i)) {
					depth--;
					i++;
					if (depth === 0) break;
				}
			}
			s = s.slice(i + 1).trimStart();
		} else return s;
	}
}

/**
 * Runs one query against one test schema: read-only transaction, the schema as the only search
 * path, one statement only (the cursor rejects anything but SELECT/VALUES/WITH … SELECT), at most
 * MAX_RESULT_ROWS + 1 rows read, and the transaction always rolled back.
 */
export async function runInSchema(session: Session, schema: string, sql: string): Promise<ResultSet> {
	assertSchemaName(schema);
	const { db, parsers } = session;
	await db.exec(`BEGIN READ ONLY; SET LOCAL search_path TO ${schema};`);
	try {
		await db.query(CURSOR_PREFIX + sql, [], { parsers });
		const r = await db.query<Cell[]>(`FETCH FORWARD ${MAX_RESULT_ROWS + 1} FROM user_q`, [], {
			parsers,
			rowMode: 'array'
		});
		return { columns: r.fields.map((f) => ({ name: f.name, type: f.dataTypeID })), rows: r.rows };
	} catch (e) {
		throw toQueryError(e);
	} finally {
		await db.exec('ROLLBACK');
	}
}

/**
 * Parses and analyses `sql` against `schema`'s tables without running it (Postgres's Parse and
 * Describe, the extended protocol's steps before Execute), for the editor's check as you type
 * (chunk 12f). Catches syntax errors and unknown tables, columns and functions, at the position
 * Postgres reports; a query that would loop or sleep returns at once. Throws a QueryError, as
 * `runInSchema` does. About 1–3 ms per call.
 */
export async function checkInSchema(session: Session, schema: string, sql: string): Promise<void> {
	assertSchemaName(schema);
	const { db } = session;
	await db.exec(`BEGIN READ ONLY; SET LOCAL search_path TO ${schema};`);
	try {
		await db.describeQuery(sql);
	} catch (e) {
		throw toQueryError(e, 0);
	} finally {
		await db.exec('ROLLBACK');
	}
}

/** `offset` is how much text the engine saw before the user's own (the cursor's prefix). */
function toQueryError(e: unknown, offset = CURSOR_PREFIX.length): QueryError {
	const err = e as { message?: string; position?: string | number; code?: string };
	const raw = err.position === undefined || err.position === null ? NaN : Number(err.position);
	const pos = raw - offset;
	let message = err.message ?? String(e);
	if (message.includes('cannot insert multiple commands')) message = MULTIPLE_STATEMENTS;
	return new QueryError(
		message,
		Number.isFinite(pos) && pos >= 1 ? pos : null,
		err.code ?? null
	);
}

function assertSchemaName(schema: string): void {
	if (!/^[a-z_][a-z0-9_]*$/.test(schema)) throw new Error(`Bad schema name: ${schema}`);
}
