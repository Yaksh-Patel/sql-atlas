/**
 * Messages between the main thread (engine/client.ts) and the engine worker (engine/worker.ts).
 * Every request carries an id; the worker answers each with exactly one Response.
 */
import type { ResultSet } from './session';

export interface InitRequest {
	type: 'init';
	/** pglite.wasm, compiled once on the main thread and reused by every worker. */
	wasmModule: WebAssembly.Module;
	/** initdb.wasm, compiled likewise; PGlite only runs it when there is no data directory. */
	initdbModule: WebAssembly.Module;
	/** pglite.data (Postgres share files). */
	fsBundle: Blob;
	/** A clean data directory dumped by an earlier worker; absent on the very first boot. */
	dataDir?: Blob;
}

export interface LoadRequest {
	type: 'load';
	schemaSql: string;
	/** Each test's INSERTs, loaded into schemas t0…tN-1 after the schema SQL. */
	tests: string[];
}

/** Loads a custom test: the loaded problem's tables plus the solver's own rows (chunk 12b). */
export interface CustomRequest {
	type: 'custom';
	/** INSERT … VALUES statements only; the worker checks again before running them. */
	input: string;
	/** The problem's table names (what the input may insert into). */
	tables: string[];
}

export interface RunRequest {
	type: 'run';
	/** Index into the loaded tests (0 = the sample), or the loaded custom test. */
	test: number | 'custom';
	sql: string;
}

/** Parse and analyse only, never execute, against test 0's tables (check as you type, 12f). */
export interface CheckRequest {
	type: 'check';
	sql: string;
}

export type Request = InitRequest | LoadRequest | CustomRequest | RunRequest | CheckRequest;

export interface InitResult {
	/** Set on a first boot: the clean data directory, dumped before any test was loaded. */
	dataDir?: Blob;
	version: string;
}
export interface RunResult {
	result: ResultSet;
	/** Time spent in the worker, in ms. */
	ms: number;
}

export type ResultFor<R extends Request> = R extends InitRequest
	? InitResult
	: R extends RunRequest
		? RunResult
		: R extends CheckRequest
			? CheckResult
			: null;

/** The first problem Postgres found, or null when the query parses and every name resolves. */
export type CheckResult = { message: string; position: number | null; code?: string | null } | null;

export interface WireError {
	message: string;
	/** 1-based character offset into the user's SQL. */
	position: number | null;
	code: string | null;
	/** True for errors in the user's SQL (QueryError); false for engine failures. */
	query: boolean;
}

export type Response =
	| { id: number; ok: true; result: unknown }
	| { id: number; ok: false; error: WireError };
