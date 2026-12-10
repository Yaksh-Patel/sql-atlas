/// <reference lib="webworker" />
/**
 * The engine worker: one plain PGlite per worker, never shared between tabs (ARCHITECTURE §3).
 * It runs queries exactly as the build does (session.ts), so expected outputs computed at build
 * time and the user's results here are produced the same way. The main thread kills this worker
 * when a query runs past its deadline, then starts a new one from the dumped data directory.
 */
import { PGlite } from '@electric-sql/pglite';
import { checkTestInput } from '../custom-test';
import type { CheckResult, InitRequest, InitResult, Request, Response, RunResult, WireError } from './protocol';
import {
	START_PARAMS,
	QueryError,
	checkInSchema,
	dropSchema,
	loadCustomSchema,
	loadSchema,
	openSession,
	runInSchema,
	type Session
} from './session';

declare const self: DedicatedWorkerGlobalScope;

let session: Session | null = null;
let loaded = 0;
/** The loaded problem's CREATE TABLE statements, for custom tests. */
let schemaSql = '';
let customLoaded = false;
const CUSTOM_SCHEMA = 'tcustom';

async function init(req: InitRequest): Promise<InitResult> {
	const db = new PGlite({
		pgliteWasmModule: req.wasmModule,
		initdbWasmModule: req.initdbModule,
		fsBundle: req.fsBundle,
		startParams: START_PARAMS,
		...(req.dataDir ? { loadDataDir: req.dataDir } : {})
	});
	await db.waitReady;
	// First boot ran initdb: dump the clean directory before any test touches it, so restarts
	// (and later visits) skip initdb.
	const dataDir = req.dataDir ? undefined : await db.dumpDataDir('none');
	session = await openSession(db);
	const version = (await db.query<{ v: string }>("SELECT current_setting('server_version') AS v")).rows[0]?.v ?? '';
	return { dataDir, version };
}

async function load(sql: string, tests: string[]): Promise<null> {
	const s = need();
	customLoaded = false;
	await dropSchema(s, CUSTOM_SCHEMA);
	for (let i = 0; i < tests.length; i++) await loadSchema(s, `t${i}`, sql, tests[i]);
	for (let i = tests.length; i < loaded; i++) await dropSchema(s, `t${i}`);
	loaded = tests.length;
	schemaSql = sql;
	return null;
}

async function custom(input: string, tables: string[]): Promise<null> {
	const s = need();
	if (!loaded) throw new Error('No problem loaded');
	customLoaded = false;
	// The page checked already; this is the guard that matters.
	const check = checkTestInput(input, tables);
	if (!check.ok) throw new QueryError(check.message, null, null);
	await loadCustomSchema(s, CUSTOM_SCHEMA, schemaSql, input);
	customLoaded = true;
	return null;
}

async function run(test: number | 'custom', sql: string): Promise<RunResult> {
	const s = need();
	if (test === 'custom') {
		if (!customLoaded) throw new Error('No custom test loaded');
	} else if (!Number.isInteger(test) || test < 0 || test >= loaded) throw new Error(`No test ${test}`);
	const t0 = performance.now();
	const result = await runInSchema(s, test === 'custom' ? CUSTOM_SCHEMA : `t${test}`, sql);
	return { result, ms: performance.now() - t0 };
}

/** Problems are answers, not exceptions: a QueryError comes back as data. */
async function check(sql: string): Promise<CheckResult> {
	const s = need();
	if (!loaded) return null;
	try {
		await checkInSchema(s, 't0', sql);
		return null;
	} catch (e) {
		if (e instanceof QueryError) return { message: e.message, position: e.position, code: e.code };
		throw e;
	}
}

function need(): Session {
	if (!session) throw new Error('Engine not started');
	return session;
}

function handle(req: Request): Promise<unknown> {
	switch (req.type) {
		case 'init':
			return init(req);
		case 'load':
			return load(req.schemaSql, req.tests);
		case 'custom':
			return custom(req.input, req.tables);
		case 'run':
			return run(req.test, req.sql);
		case 'check':
			return check(req.sql);
	}
}

function toWire(e: unknown): WireError {
	if (e instanceof QueryError) {
		return { message: e.message, position: e.position, code: e.code, query: true };
	}
	const err = e as { message?: string; code?: string };
	return { message: err?.message ?? String(e), position: null, code: err?.code ?? null, query: false };
}

// Requests are handled one at a time, in order; the main thread queues them anyway.
let chain: Promise<void> = Promise.resolve();
self.onmessage = ({ data }: MessageEvent<Request & { id: number }>) => {
	chain = chain.then(async () => {
		let msg: Response;
		try {
			msg = { id: data.id, ok: true, result: await handle(data) };
		} catch (e) {
			msg = { id: data.id, ok: false, error: toWire(e) };
		}
		self.postMessage(msg);
	});
};
