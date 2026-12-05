/**
 * Shape of the compiled problem JSON written by tools/build-problems.ts and read by the site.
 * ARCHITECTURE §4. Bump DATA_VERSION when the shape changes.
 */
import type { ResultSet } from '../engine/session';

export const DATA_VERSION = 1;

export type Difficulty = 'easy' | 'medium' | 'hard';

export interface ProblemMeta {
	id: number;
	slug: string;
	title: string;
	difficulty: Difficulty;
	categories: string[];
	domain: string;
	/** True when the statement demands an order and rows are compared in sequence. */
	ordered: boolean;
	compareColumnNames: boolean;
	floatTolerance?: number;
	hints: string[];
	/** ISO date the problem was published. */
	added: string;
	testCount: number;
}

export interface TableInfo {
	name: string;
	/** Columns in declaration order; `type` as Postgres prints it, e.g. `numeric(10,2)`. */
	columns: { name: string; type: string }[];
}

export interface CompiledTest {
	/** File name without extension, e.g. `03-ties`. Test 01 is the visible sample. */
	id: string;
	name: string;
	/** What this test checks; shown when a submission fails it. */
	checks: string;
	/** INSERT statements, run after the schema in the test's own Postgres schema. */
	setupSql: string;
	expected: ResultSet;
}

export interface CompiledProblem {
	dataVersion: number;
	meta: ProblemMeta;
	statementHtml: string;
	/** CREATE TABLE statements; shown in the left pane and loaded before each test. */
	schemaSql: string;
	tables: TableInfo[];
	starter: string;
	tests: CompiledTest[];
	solution: string;
	explanationHtml: string;
}

export interface TaxonomyEntry {
	slug: string;
	label: string;
}

export interface ProblemIndex {
	dataVersion: number;
	/** PGlite version the expected outputs were computed with. */
	engine: string;
	difficulties: (TaxonomyEntry & { minTests: number })[];
	categories: TaxonomyEntry[];
	domains: TaxonomyEntry[];
	problems: ProblemMeta[];
}
