/**
 * Shape of the compiled problem JSON written by tools/build-problems.ts and read by the site.
 * ARCHITECTURE §4. Bump DATA_VERSION when the shape changes.
 */
import type { ResultSet } from '../engine/session';

export const DATA_VERSION = 4;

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

export interface ColumnInfo {
	name: string;
	/** As Postgres prints it, e.g. `numeric(10,2)`. */
	type: string;
	/** Part of the primary key. */
	pk?: true;
	/** Foreign key target, `table.column`. */
	ref?: string;
}

export interface TableInfo {
	name: string;
	/** In declaration order. */
	columns: ColumnInfo[];
}

/** One table's rows in the sample test (01), in insertion order. */
export interface SampleTable {
	name: string;
	data: ResultSet;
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
	/** The sample test's input, per table, for the Description and Tables tabs. */
	sampleTables: SampleTable[];
	starter: string;
	tests: CompiledTest[];
	solution: string;
	explanationHtml: string;
	/** Other correct solutions (each passes every test), from `alt/*.sql`. */
	alternatives: { note: string; sql: string }[];
}

export interface TaxonomyEntry {
	slug: string;
	label: string;
}

/** One heading of a study plan and its problems, in order. */
export interface PlanSection {
	/** Null for a plan that lists its steps with no headings. */
	title: string | null;
	/** Problem slugs, in plan order. */
	problems: string[];
}

/** A study plan (chunk 12e): an ordered path through the problems, from `problems/_plans.yaml`. */
export interface Plan {
	slug: string;
	title: string;
	blurb: string;
	sections: PlanSection[];
}

export interface ProblemIndex {
	dataVersion: number;
	/** PGlite version the expected outputs were computed with. */
	engine: string;
	difficulties: (TaxonomyEntry & { minTests: number })[];
	categories: TaxonomyEntry[];
	domains: TaxonomyEntry[];
	problems: ProblemMeta[];
	/** Study plans in display order (added in data version 4). */
	plans: Plan[];
}
