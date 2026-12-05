/// <reference lib="webworker" />
/**
 * The engine worker: one plain PGlite per worker, never shared between tabs (ARCHITECTURE §3).
 * It runs queries exactly as the build does (session.ts), so expected outputs computed at build
 * time and the user's results here are produced the same way. The main thread kills this worker
 * when a query runs past its deadline, then starts a new one from the dumped data directory.
 */
import { PGlite } from '@electric-sql/pglite';
import type { InitRequest, InitResult, Request, Response, RunResult, WireError } from './protocol';
import {
	START_PARAMS,
	QueryError,
	dropSchema,
	loadSchema,
	openSession,
	runInSchema,
	type Session
} from './session';

declare const self: DedicatedWorkerGlobalScope;

let session: Session | null = null;
let loaded = 0;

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

async function load(schemaSql: string, tests: string[]): Promise<null> {
	const s = need();
	for (let i = 0; i < tests.length; i++) await loadSchema(s, `t${i}`, schemaSql, tests[i]);
	for (let i = tests.length; i < loaded; i++) await dropSchema(s, `t${i}`);
	loaded = tests.length;
	return null;
}

async function run(test: number, sql: string): Promise<RunResult> {
	const s = need();
	if (!Number.isInteger(test) || test < 0 || test >= loaded) throw new Error(`No test ${test}`);
	const t0 = performance.now();
	const result = await runInSchema(s, `t${test}`, sql);
	return { result, ms: performance.now() - t0 };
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
		case 'run':
			return run(req.test, req.sql);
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
