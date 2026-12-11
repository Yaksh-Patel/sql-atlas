/**
 * The problem build: validate sources, run every solution and trap in PGlite with exactly the
 * browser's engine settings, enforce the quality gates (CONTENT §4), and write the JSON the site
 * reads (ARCHITECTURE §4).
 */
import { mkdirSync, readFileSync, rmSync, writeFileSync } from 'node:fs';
import { basename, join } from 'node:path';
import { PGlite } from '@electric-sql/pglite';
import { Marked } from 'marked';
import {
	dropSchema,
	loadSchema,
	openSession,
	PGLITE_VERSION,
	QueryError,
	runInSchema,
	START_PARAMS,
	type ResultSet,
	type Session
} from '../../src/lib/engine/session';
import { compare, type CompareOptions } from '../../src/lib/grader/compare';
import { highlightSql } from '../../src/lib/sql-highlight';
import {
	DATA_VERSION,
	type CompiledProblem,
	type ColumnInfo,
	type Plan,
	type ProblemIndex,
	type SampleTable,
	type TableInfo
} from '../../src/lib/problems/types';
import {
	listProblemDirs,
	loadPlans,
	loadTaxonomy,
	readProblem,
	rel,
	type Issue,
	type ProblemSource,
	type Taxonomy
} from './source';

export type { Issue } from './source';

/** Expected output must stay under this many rows (gate 9). */
export const MAX_EXPECTED_ROWS = 1000;
/**
 * Gate 10: the reference and every alt must run each test this fast in the build. The browser
 * stops a query after 3 s (DEADLINE_MS in engine/client.svelte.ts) on slower machines than this
 * one, so a correct answer that is close to that limit here would time out for users.
 */
export const MAX_QUERY_MS = 1000;

export interface BuildOptions {
	problemsDir: string;
	/** Defaults to `problems/_taxonomy.yaml` (shared by test fixtures kept elsewhere). */
	taxonomyFile?: string;
	/** Defaults to `problems/_domains`. */
	domainsDir?: string;
	/** Study plans; defaults to `<problemsDir>/_plans.yaml`. Missing file: no plans. */
	plansFile?: string;
	/** Where to write `index.json` and `problems/<slug>.json`; null to only check. */
	outDir: string | null;
	/** Gate 10's limit per query, in ms. Defaults to MAX_QUERY_MS. */
	maxQueryMs?: number;
}

export interface ProblemSummary {
	folder: string;
	difficulty: string;
	tests: number;
	traps: number;
	alts: number;
	/** For each trap, the ids of the tests it fails. */
	catches: { trap: string; tests: string[] }[];
}

export interface BuildReport {
	problems: CompiledProblem[];
	summaries: ProblemSummary[];
	errors: Issue[];
	warnings: Issue[];
}

export async function buildProblems(opts: BuildOptions): Promise<BuildReport> {
	const errors: Issue[] = [];
	const warnings: Issue[] = [];
	const report: BuildReport = { problems: [], summaries: [], errors, warnings };

	const pinned = JSON.parse(readFileSync('package.json', 'utf8')).dependencies?.['@electric-sql/pglite'];
	if (pinned !== PGLITE_VERSION) {
		errors.push({
			file: 'src/lib/engine/session.ts',
			message: `PGLITE_VERSION is ${PGLITE_VERSION} but package.json pins @electric-sql/pglite ${pinned}; pin an exact version and update both`
		});
		return report;
	}
	const taxonomy = loadTaxonomy(opts.taxonomyFile ?? 'problems/_taxonomy.yaml', errors);
	if (!taxonomy) return report;
	const domainsDir = opts.domainsDir ?? 'problems/_domains';

	const sources: ProblemSource[] = [];
	for (const dir of listProblemDirs(opts.problemsDir, errors)) {
		const p = await readProblem(dir, taxonomy, domainsDir, errors);
		if (p) sources.push(p);
	}
	checkUnique(sources, errors);
	const plans = loadPlans(
		opts.plansFile ?? join(opts.problemsDir, '_plans.yaml'),
		new Set(sources.map((p) => p.fm.slug)),
		errors
	);

	const session = await openSession(new PGlite({ startParams: START_PARAMS }));
	try {
		for (const p of sources) {
			const catches: ProblemSummary['catches'] = [];
			const compiled = await buildOne(session, p, taxonomy, errors, warnings, catches, opts.maxQueryMs ?? MAX_QUERY_MS);
			if (compiled) {
				report.problems.push(compiled);
				report.summaries.push({
					folder: p.folder,
					difficulty: p.fm.difficulty,
					tests: p.tests.length,
					traps: p.traps.length,
					alts: p.alts.length,
					catches
				});
			}
		}
	} finally {
		await session.db.close();
	}

	if (errors.length === 0 && opts.outDir) writeOutput(opts.outDir, report.problems, taxonomy, plans);
	return report;
}

function checkUnique(sources: ProblemSource[], errors: Issue[]): void {
	for (const key of ['id', 'slug'] as const) {
		const seen = new Map<string | number, string>();
		for (const p of sources) {
			const other = seen.get(p.fm[key]);
			if (other) errors.push({ file: rel(join(p.dir, 'problem.md')), message: `${key} ${p.fm[key]} is also used by ${other}` });
			else seen.set(p.fm[key], p.folder);
		}
	}
}

/** Runs every gate for one problem. Returns null if any gate failed. */
async function buildOne(
	session: Session,
	p: ProblemSource,
	taxonomy: Taxonomy,
	errors: Issue[],
	warnings: Issue[],
	catches: ProblemSummary['catches'],
	maxQueryMs: number
): Promise<CompiledProblem | null> {
	const before = errors.length;
	const err = (file: string, message: string) => errors.push({ file, message });
	const tooSlow = (file: string, test: string, ms: number) =>
		err(
			file,
			`takes ${Math.round(ms)} ms on ${test}; keep every correct answer under ${maxQueryMs} ms, ` +
				'because the browser stops a query after 3 s on slower machines (make the data smaller, or drop this approach)'
		);
	const warn = (file: string, message: string) => warnings.push({ file, message });
	const opts: CompareOptions = {
		ordered: p.fm.ordered,
		compareColumnNames: p.fm.compare_column_names,
		floatTolerance: p.fm.float_tolerance
	};
	const schemas: string[] = [];

	try {
		// Gate 8: enough tests for the difficulty.
		const min = taxonomy.difficulties.find((d) => d.slug === p.fm.difficulty)?.min_tests ?? 0;
		if (p.tests.length < min) {
			err(rel(join(p.dir, 'tests')), `has ${p.tests.length} tests; a ${p.fm.difficulty} problem needs at least ${min} (CONTENT §3)`);
		}

		// Gate 2: the schema and every test load. Each test gets schema tN, and a copy rN with every
		// table's rows in reverse order for the determinism gate.
		try {
			await loadSchema(session, 'scheck', p.schema.sql);
			schemas.push('scheck');
		} catch (e) {
			err(p.schema.file, `doesn't load: ${message(e)}`);
			return null;
		}
		let loaded = true;
		for (const [i, t] of p.tests.entries()) {
			try {
				schemas.push(`t${i}`, `r${i}`);
				await loadSchema(session, `t${i}`, p.schema.sql, t.sql);
				await loadSchema(session, `r${i}`, p.schema.sql, t.sql);
				await reverseRows(session, `r${i}`);
			} catch (e) {
				err(t.file, `doesn't load: ${message(e)}`);
				loaded = false;
			}
		}
		if (!loaded) return null;

		// Gate 3: the reference runs on every test; the sample is non-empty.
		const expected: ResultSet[] = [];
		for (const [i, t] of p.tests.entries()) {
			try {
				const t0 = performance.now();
				expected.push(await runInSchema(session, `t${i}`, p.solution.sql));
				const ms = performance.now() - t0;
				if (ms > maxQueryMs) tooSlow(p.solution.file, t.file, ms); // Gate 10
			} catch (e) {
				err(p.solution.file, `fails on ${t.file}: ${message(e)}`);
			}
		}
		if (expected.length !== p.tests.length) return null;
		if (expected[0].rows.length === 0 && !p.fm.sample_may_be_empty) {
			err(p.tests[0].file, 'the sample must have a non-empty expected output (or set sample_may_be_empty: true)');
		}

		// Gate 9: expected outputs stay small.
		for (const [i, t] of p.tests.entries()) {
			if (expected[i].rows.length >= MAX_EXPECTED_ROWS) {
				err(t.file, `expected output has ${expected[i].rows.length} rows; keep it under ${MAX_EXPECTED_ROWS}`);
			}
		}

		// Gate 6: determinism. Same answer with every table's rows inserted in reverse order.
		for (const [i, t] of p.tests.entries()) {
			const again = await runInSchema(session, `r${i}`, p.solution.sql);
			const r = compare(again, expected[i], opts);
			if (!r.pass) {
				err(
					p.solution.file,
					`gives a different answer when the rows of ${t.file} are inserted in reverse order (${r.message.replace(/\.$/, '')}). ` +
						'The result depends on row order: add a tie-breaker to the ORDER BY or ranking, ' +
						'and say how ties are broken in the statement.'
				);
			}
		}

		// Gate 7: the tests can tell answers apart.
		if (expected.length > 1 && expected.every((e) => compare(e, expected[0], opts).pass)) {
			err(rel(join(p.dir, 'tests')), 'every test has the same expected output, so the tests cannot tell answers apart');
		}

		// Gate 4: every alternative solution passes every test.
		for (const alt of p.alts) {
			for (const [i, t] of p.tests.entries()) {
				const t0 = performance.now();
				const r = await grade(session, i, alt.sql, expected[i], opts);
				const ms = performance.now() - t0;
				if (!r.pass) {
					err(alt.file, `fails ${t.file} ("${t.name}"): ${r.message}`);
					break;
				}
				if (ms > maxQueryMs) {
					tooSlow(alt.file, t.file, ms); // Gate 10
					break;
				}
			}
		}

		// Gate 5: every trap fails at least one test, and runs on the sample (a trap that is just a
		// syntax error proves nothing about the tests).
		const caught = new Set<number>();
		for (const trap of p.traps) {
			const results = [];
			for (let i = 0; i < p.tests.length; i++) results.push(await grade(session, i, trap.sql, expected[i], opts));
			if (results[0].error) {
				err(trap.file, `errors on the sample instead of returning a wrong answer: ${results[0].message}`);
				continue;
			}
			const failing = results.flatMap((r, i) => (r.pass ? [] : [i]));
			failing.forEach((i) => caught.add(i));
			catches.push({ trap: basename(trap.file, '.sql'), tests: failing.map((i) => p.tests[i].id) });
			if (failing.length === 0) {
				err(trap.file, 'passes every test. Add a test that this wrong answer fails (CONTENT §3).');
			}
		}

		// Warnings.
		if (p.traps.length < 3) warn(rel(join(p.dir, 'traps')), `has ${p.traps.length} traps; aim for 3–6`);
		for (const [i, t] of p.tests.entries()) {
			if (i > 0 && p.traps.length > 0 && !caught.has(i)) warn(t.file, 'catches none of the traps (possibly redundant)');
		}
		if (p.fm.ordered && !/\border\b/i.test(p.statementMd)) {
			warn(rel(join(p.dir, 'problem.md')), 'ordered: true but the statement never says how to order the rows');
		}

		if (errors.length > before) return null;

		return {
			dataVersion: DATA_VERSION,
			meta: {
				id: p.fm.id,
				slug: p.fm.slug,
				title: p.fm.title,
				difficulty: p.fm.difficulty,
				categories: p.fm.categories,
				domain: p.fm.domain,
				ordered: p.fm.ordered,
				compareColumnNames: p.fm.compare_column_names,
				...(p.fm.float_tolerance !== undefined && { floatTolerance: p.fm.float_tolerance }),
				hints: p.fm.hints,
				added: p.fm.added,
				testCount: p.tests.length
			},
			statementHtml: markdown(p.statementMd),
			schemaSql: p.schema.sql.trim() + '\n',
			tables: await describeTables(session, 'scheck'),
			sampleTables: await sampleTables(session, 't0'),
			starter: p.starter,
			tests: p.tests.map((t, i) => ({
				id: t.id,
				name: t.name,
				checks: t.checks,
				setupSql: t.sql.trim() + '\n',
				expected: expected[i]
			})),
			solution: p.solution.sql.trim() + '\n',
			explanationHtml: markdown(p.explanationMd),
			alternatives: p.alts.map((a) => splitNote(a.sql))
		};
	} finally {
		for (const s of schemas) await dropSchema(session, s);
	}
}

/** An alt solution's leading `--` comment lines become its note; the rest is its SQL. */
export function splitNote(sql: string): { note: string; sql: string } {
	const lines = sql.trim().split('\n');
	const note: string[] = [];
	while (lines.length && /^\s*--/.test(lines[0])) note.push(lines.shift()!.replace(/^\s*--\s?/, '').trim());
	return { note: note.join(' ').trim(), sql: lines.join('\n').trim() + '\n' };
}

export type Graded = { pass: true; error?: undefined } | { pass: false; message: string; error: boolean };

export async function grade(session: Session, i: number, sql: string, expected: ResultSet, opts: CompareOptions): Promise<Graded> {
	let got: ResultSet;
	try {
		got = await runInSchema(session, `t${i}`, sql);
	} catch (e) {
		return { pass: false, message: `error: ${message(e)}`, error: true };
	}
	const r = compare(got, expected, opts);
	return r.pass ? { pass: true } : { pass: false, message: r.message, error: false };
}

/**
 * Rewrites every table in the schema with its rows in reverse physical order. FK triggers are off
 * while rows move; a temp table keeps user-defined types intact (they are per schema).
 */
export async function reverseRows(session: Session, schema: string): Promise<void> {
	const tables = await session.db.query<{ name: string }>(
		`SELECT c.relname AS name FROM pg_class c JOIN pg_namespace n ON n.oid = c.relnamespace
		 WHERE n.nspname = $1 AND c.relkind = 'r' ORDER BY c.oid`,
		[schema]
	);
	let sql = `SET search_path TO ${schema}; SET session_replication_role = replica;`;
	for (const { name } of tables.rows) {
		const t = '"' + name.replaceAll('"', '""') + '"';
		sql += `CREATE TEMP TABLE _rev AS SELECT * FROM ${t} ORDER BY ctid DESC; DELETE FROM ${t};
			INSERT INTO ${t} OVERRIDING SYSTEM VALUE SELECT * FROM _rev; DROP TABLE _rev;`;
	}
	try {
		await session.db.exec(sql);
	} finally {
		await session.db.exec('RESET session_replication_role; SET search_path TO public');
	}
}

async function describeTables(session: Session, schema: string): Promise<TableInfo[]> {
	await session.db.exec(`SET search_path TO ${schema}`);
	try {
		const r = await session.db.query<{ table: string; column: string; type: string }>(
			`SELECT c.relname AS table, a.attname AS column, format_type(a.atttypid, a.atttypmod) AS type
			 FROM pg_attribute a
			 JOIN pg_class c ON c.oid = a.attrelid
			 JOIN pg_namespace n ON n.oid = c.relnamespace
			 WHERE n.nspname = $1 AND c.relkind = 'r' AND a.attnum > 0 AND NOT a.attisdropped
			 ORDER BY c.oid, a.attnum`,
			[schema]
		);
		// Primary and foreign keys, one row per constrained column.
		const keys = await session.db.query<{ table: string; column: string; kind: 'p' | 'f'; ref: string | null }>(
			`SELECT c.relname AS table, a.attname AS column, con.contype AS kind,
			        fc.relname || '.' || fa.attname AS ref
			 FROM pg_constraint con
			 JOIN pg_class c ON c.oid = con.conrelid
			 JOIN pg_namespace n ON n.oid = c.relnamespace
			 CROSS JOIN LATERAL unnest(con.conkey) WITH ORDINALITY AS k(attnum, ord)
			 JOIN pg_attribute a ON a.attrelid = c.oid AND a.attnum = k.attnum
			 LEFT JOIN pg_class fc ON fc.oid = con.confrelid
			 LEFT JOIN pg_attribute fa ON fa.attrelid = con.confrelid AND fa.attnum = con.confkey[k.ord]
			 WHERE n.nspname = $1 AND con.contype IN ('p', 'f')`,
			[schema]
		);
		const tables: TableInfo[] = [];
		for (const row of r.rows) {
			let t = tables.at(-1);
			if (t?.name !== row.table) tables.push((t = { name: row.table, columns: [] }));
			const col: ColumnInfo = { name: row.column, type: row.type };
			for (const k of keys.rows) {
				if (k.table !== row.table || k.column !== row.column) continue;
				if (k.kind === 'p') col.pk = true;
				else if (k.ref) col.ref = k.ref;
			}
			t.columns.push(col);
		}
		return tables;
	} finally {
		await session.db.exec('SET search_path TO public');
	}
}

/** Every table's rows in a loaded test schema, in insertion order (heap order, never updated). */
async function sampleTables(session: Session, schema: string): Promise<SampleTable[]> {
	const out: SampleTable[] = [];
	for (const t of await describeTables(session, schema)) {
		const name = '"' + t.name.replaceAll('"', '""') + '"';
		out.push({ name: t.name, data: await runInSchema(session, schema, `SELECT * FROM ${name}`) });
	}
	return out;
}

const escapeHtml = (t: string) =>
	t.replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;').replace(/"/g, '&quot;');

/** Markdown with ```sql blocks coloured like the editor (base.css `.syn-*`). */
const md = new Marked({
	gfm: true,
	renderer: {
		code({ text, lang }) {
			if ((lang ?? '').trim().toLowerCase() !== 'sql') return false;
			const body = highlightSql(text)
				.map((s) => (s.cls ? `<span class="${s.cls}">${escapeHtml(s.text)}</span>` : escapeHtml(s.text)))
				.join('');
			return `<pre><code class="language-sql">${body}</code></pre>\n`;
		}
	}
});

export function markdown(src: string): string {
	return md.parse(src, { async: false });
}

function message(e: unknown): string {
	return e instanceof QueryError || e instanceof Error ? e.message : String(e);
}

function writeOutput(outDir: string, problems: CompiledProblem[], taxonomy: Taxonomy, plans: Plan[]): void {
	const dir = join(outDir, 'problems');
	rmSync(dir, { recursive: true, force: true });
	mkdirSync(dir, { recursive: true });
	for (const p of problems) writeFileSync(join(dir, `${p.meta.slug}.json`), JSON.stringify(p));
	const index: ProblemIndex = {
		dataVersion: DATA_VERSION,
		engine: PGLITE_VERSION,
		difficulties: taxonomy.difficulties.map((d) => ({ slug: d.slug, label: d.label, minTests: d.min_tests })),
		categories: taxonomy.categories,
		domains: taxonomy.domains,
		problems: problems.map((p) => p.meta).sort((a, b) => a.id - b.id),
		plans
	};
	writeFileSync(join(outDir, 'index.json'), JSON.stringify(index, null, '\t') + '\n');
}
