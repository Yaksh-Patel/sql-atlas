/**
 * The main thread's side of the engine (ARCHITECTURE §3). One per tab, kept across client-side
 * navigation so moving between problems doesn't restart Postgres.
 *
 * - Downloads the engine files itself (so it can show progress), compiles the WebAssembly once
 *   and hands the compiled modules to every worker it starts.
 * - The first worker ever dumps a clean data directory; it is kept for restarts in this tab and,
 *   gzipped, in Cache Storage so later visits skip initdb.
 * - Requests run one at a time. A query gets a deadline (`statement_timeout` does nothing in
 *   WASM); past it the worker is terminated and a new one boots from the data directory, then
 *   the current problem's tests are loaded again.
 *
 * Browser only: nothing here runs during prerendering.
 */
import pgliteWasmUrl from '@electric-sql/pglite/pglite.wasm?url';
import pgliteDataUrl from '@electric-sql/pglite/pglite.data?url';
import initdbWasmUrl from '@electric-sql/pglite/initdb.wasm?url';
import type { CheckResult, InitResult, Request, ResultFor, Response, WireError } from './protocol';
import { lineColumn } from './position';
import { checkTestInput } from '../custom-test';
import { PGLITE_VERSION, checkQueryShape, queryStart, type ResultSet } from './session';

/** Per-query deadline (ARCHITECTURE §3, §5). */
export const DEADLINE_MS = 3000;
/**
 * The longer deadline for the second run of a Submit test that went past DEADLINE_MS: enough to
 * tell a correct but slow answer from a wrong or runaway one (ARCHITECTURE §5, chunk 12d).
 */
export const SLOW_CHECK_MS = 20000;

// Cache Storage is shared by the whole github.io origin, hence the prefixed name. The URL is only
// a key: nothing is ever fetched from it.
const CACHE_NAME = 'sql-atlas:v1:engine';
const dataDirUrl = (version: string) =>
	new URL(`/sql-atlas-engine/datadir-pglite-${version}.tar.gz`, location.origin).href;

export type EngineStatus =
	| { state: 'idle' }
	| { state: 'downloading'; loaded: number; total: number }
	| { state: 'starting' }
	| { state: 'ready' }
	| { state: 'restarting' }
	| { state: 'failed'; message: string };

export type RunOutcome =
	| { kind: 'ok'; result: ResultSet; ms: number }
	/** Caught before running: empty input, or not a SELECT. */
	| { kind: 'invalid'; message: string }
	/** Postgres rejected the query. */
	| {
			kind: 'error';
			message: string;
			line: number | null;
			column: number | null;
			code: string | null;
			/** 1-based offset into the SQL that ran, as Postgres reported it (for `explainError`). */
			position?: number | null;
		}
	/** Past the deadline (`seconds`), or `stopped` with `engine.stop()`; the worker was restarted. */
	| { kind: 'timeout'; seconds: number; stopped?: true }
	/** The engine itself failed (download, start, crash). */
	| { kind: 'engine'; message: string };

/** A Run on a custom test (chunk 12b). */
export type CustomOutcome =
	/** The test's input was refused (not plain INSERT … VALUES) or Postgres rejected its rows. */
	| { kind: 'input'; message: string; line: number | null; column: number | null }
	/** The input loaded. `reference` is null when the user's query didn't produce a result. */
	| { kind: 'ran'; user: RunOutcome; reference: RunOutcome | null };

export interface ProblemData {
	slug: string;
	schemaSql: string;
	/** Each test's INSERTs; index 0 is the sample. */
	tests: string[];
	/** The problem's table names (what a custom test may insert into). */
	tables: string[];
}

interface Assets {
	wasmModule: WebAssembly.Module;
	initdbModule: WebAssembly.Module;
	fsBundle: Blob;
}

class TimeoutError extends Error {}
/** The user stopped a running query (`engine.stop()`). */
class StoppedError extends Error {}
class EngineError extends Error {}
class WireQueryError extends Error {
	constructor(readonly wire: WireError) {
		super(wire.message);
	}
}

/** One worker and its pending requests. */
class Connection {
	readonly worker: Worker;
	private seq = 0;
	private pending = new Map<number, { resolve: (v: unknown) => void; reject: (e: Error) => void }>();
	dead = false;

	/** A request is waiting on the worker. */
	get busy(): boolean {
		return this.pending.size > 0;
	}

	constructor(onDeath: () => void) {
		this.worker = new Worker(new URL('./worker.ts', import.meta.url), { type: 'module' });
		this.worker.onmessage = ({ data }: MessageEvent<Response>) => {
			const p = this.pending.get(data.id);
			if (!p) return;
			this.pending.delete(data.id);
			if (data.ok) p.resolve(data.result);
			else p.reject(data.error.query ? new WireQueryError(data.error) : new EngineError(data.error.message));
		};
		const die = (message: string) => {
			if (this.dead) return;
			this.kill(new EngineError(message));
			onDeath();
		};
		this.worker.onerror = (e) => die(e.message || 'The engine stopped unexpectedly.');
		this.worker.onmessageerror = () => die('The engine sent a message the page could not read.');
	}

	call<R extends Request>(req: R, deadlineMs = 0, transfer: Transferable[] = []): Promise<ResultFor<R>> {
		if (this.dead) return Promise.reject(new EngineError('The engine is not running.'));
		const id = ++this.seq;
		return new Promise((resolve, reject) => {
			let timer: ReturnType<typeof setTimeout> | undefined;
			this.pending.set(id, {
				resolve: (v) => (clearTimeout(timer), resolve(v as ResultFor<R>)),
				reject: (e) => (clearTimeout(timer), reject(e))
			});
			if (deadlineMs) timer = setTimeout(() => this.kill(new TimeoutError()), deadlineMs);
			this.worker.postMessage({ id, ...req }, transfer);
		});
	}

	/** Terminates the worker and fails everything still waiting on it. */
	kill(reason: Error): void {
		if (this.dead) return;
		this.dead = true;
		this.worker.terminate();
		for (const p of this.pending.values()) p.reject(reason);
		this.pending.clear();
	}
}

class Engine {
	status: EngineStatus = $state({ state: 'idle' });
	/** Postgres version reported by the running engine, once started. */
	version = $state('');
	/**
	 * How the running engine started: `initdb` (first visit), `cache` (data directory from an
	 * earlier visit) or `restart` (data directory kept in this tab). For tests and debugging.
	 */
	bootSource: '' | 'initdb' | 'cache' | 'restart' = $state('');

	private assetsP: Promise<Assets> | null = null;
	private dataDir: Blob | null = null;
	private dataDirP: Promise<Blob | null> | null = null;
	private conn: Connection | null = null;
	private bootP: Promise<Connection> | null = null;
	private problem: ProblemData | null = null;
	private loadedSlug: string | null = $state(null);
	/** The problem whose tests the running worker holds (reactive; check as you type waits on it). */
	get loadedProblem(): string | null {
		return this.loadedSlug;
	}
	/** The custom test input loaded in the running worker, if any. */
	private customInput: string | null = null;
	private queue: Promise<unknown> = Promise.resolve();
	/** Queued jobs not yet finished (the check as you type only goes ahead when this is 0). */
	private jobs = 0;

	/** Starts downloading and booting, if not already under way. Safe to call repeatedly. */
	start(): void {
		void this.connection().catch(() => {});
	}

	/** Makes `problem` the one whose tests are loaded, and loads them as soon as possible. */
	use(problem: ProblemData): void {
		this.problem = problem;
		void this.enqueue(() => this.ready()).catch(() => {});
	}

	/** Runs one query against one loaded test (0 = the sample), stopped after `deadlineMs`. */
	run(sql: string, test = 0, deadlineMs = DEADLINE_MS): Promise<RunOutcome> {
		const shape = checkQueryShape(sql);
		if (shape) return Promise.resolve({ kind: 'invalid', message: shape });
		return this.enqueue(async (): Promise<RunOutcome> => {
			let conn: Connection;
			try {
				conn = await this.ready();
			} catch (e) {
				if (e instanceof StoppedError) return { kind: 'timeout', seconds: deadlineMs / 1000, stopped: true };
				return { kind: 'engine', message: messageOf(e) };
			}
			return this.query(conn, sql, test, deadlineMs);
		});
	}

	/**
	 * Parses and analyses `sql` against the loaded problem's tables without running it, for the
	 * editor's check as you type (chunk 12f). Never waits: it is skipped (null) unless the engine
	 * is ready, idle and holding `slug`'s tests, so it can't hold up a Run or Submit. A query that
	 * parses but isn't a SELECT (`DELETE …`) gets Run's message on its first keyword; an empty
	 * editor gets nothing.
	 */
	async check(sql: string, slug: string): Promise<{ result: CheckResult } | null> {
		const conn = this.conn;
		if (!conn || conn.dead || conn.busy || this.jobs > 0) return null;
		if (this.status.state !== 'ready' || this.loadedSlug !== slug) return null;
		const shape = checkQueryShape(sql);
		if (shape === checkQueryShape('')) return { result: null }; // empty: nothing to underline
		try {
			const found = await conn.call({ type: 'check', sql }, DEADLINE_MS);
			if (found || !shape) return { result: found };
			return { result: { message: shape, position: queryStart(sql) } };
		} catch (e) {
			// Parse and analyse can't loop, but a worker that stops answering must not stay.
			if (e instanceof TimeoutError && this.conn === conn) this.lost(conn);
			return null;
		}
	}

	/** Resolves once every request queued so far has finished. */
	whenIdle(): Promise<void> {
		return this.queue.then(() => {});
	}

	/**
	 * Stops whatever the engine is running: the worker is terminated and a new one boots, as after
	 * a timeout. The request in flight ends as a `stopped` timeout. Does nothing when idle.
	 */
	stop(): void {
		const conn = this.conn;
		if (!conn || conn.dead || !conn.busy) return;
		conn.kill(new StoppedError());
		this.lost(conn);
	}

	/**
	 * Runs `sql` on a custom test whose rows are `input` (INSERT … VALUES only), then runs
	 * `reference` (the problem's solution) on the same rows. The input is loaded only when it
	 * differs from what the worker holds, and again after a restart.
	 */
	runCustom(sql: string, input: string, reference: string): Promise<CustomOutcome> {
		const p = this.problem;
		const check = checkTestInput(input, p?.tables ?? []);
		if (!check.ok) return Promise.resolve({ kind: 'input', ...check });
		const shape = checkQueryShape(sql);
		if (shape) return Promise.resolve({ kind: 'ran', user: { kind: 'invalid', message: shape }, reference: null });
		return this.enqueue(async (): Promise<CustomOutcome> => {
			let conn: Connection | null = null;
			try {
				conn = await this.ready();
				if (this.customInput !== input) {
					this.customInput = null;
					await conn.call({ type: 'custom', input, tables: p?.tables ?? [] }, DEADLINE_MS);
					this.customInput = input;
				}
			} catch (e) {
				if (e instanceof WireQueryError) {
					const at = e.wire.position === null ? null : lineColumn(input, e.wire.position);
					return { kind: 'input', message: e.wire.message, line: at?.line ?? null, column: at?.column ?? null };
				}
				if ((e instanceof TimeoutError || e instanceof StoppedError) && conn) this.lost(conn);
				const message =
					e instanceof TimeoutError
						? 'Loading the test data took too long.'
						: e instanceof StoppedError
							? 'Stopped.'
							: messageOf(e);
				return { kind: 'ran', user: { kind: 'engine', message }, reference: null };
			}
			const user = await this.query(conn, sql, 'custom');
			if (user.kind !== 'ok') return { kind: 'ran', user, reference: null };
			return { kind: 'ran', user, reference: await this.query(conn, reference, 'custom') };
		});
	}

	/** One query on a running worker, its failure put in words. Call only from a queued job. */
	private async query(
		conn: Connection,
		sql: string,
		test: number | 'custom',
		deadlineMs = DEADLINE_MS
	): Promise<RunOutcome> {
		try {
			const r = await conn.call({ type: 'run', test, sql }, deadlineMs);
			return { kind: 'ok', result: r.result, ms: r.ms };
		} catch (e) {
			if (e instanceof WireQueryError) {
				const at = e.wire.position === null ? null : lineColumn(sql, e.wire.position);
				return {
					kind: 'error',
					message: e.wire.message,
					line: at?.line ?? null,
					column: at?.column ?? null,
					code: e.wire.code,
					position: e.wire.position
				};
			}
			if (e instanceof TimeoutError || e instanceof StoppedError) {
				this.lost(conn);
				const t: RunOutcome = { kind: 'timeout', seconds: deadlineMs / 1000 };
				return e instanceof StoppedError ? { ...t, stopped: true } : t;
			}
			return { kind: 'engine', message: messageOf(e) };
		}
	}

	private enqueue<T>(job: () => Promise<T>): Promise<T> {
		this.jobs++;
		const next = this.queue.then(job, job).finally(() => this.jobs--);
		this.queue = next.catch(() => {});
		return next;
	}

	/** A running worker with the current problem's tests loaded. Call only from a queued job. */
	private async ready(): Promise<Connection> {
		const conn = await this.connection();
		const p = this.problem;
		if (p && this.loadedSlug !== p.slug) {
			this.customInput = null;
			await conn.call({ type: 'load', schemaSql: p.schemaSql, tests: p.tests });
			this.loadedSlug = p.slug;
		}
		if (this.status.state !== 'ready') this.status = { state: 'ready' };
		return conn;
	}

	/** The running worker, booting one if needed. */
	private connection(): Promise<Connection> {
		if (this.conn && !this.conn.dead) return Promise.resolve(this.conn);
		this.bootP ??= this.boot().finally(() => (this.bootP = null));
		return this.bootP;
	}

	private async boot(): Promise<Connection> {
		const restarting = this.version !== '';
		try {
			const assets = await this.assets();
			this.status = { state: restarting ? 'restarting' : 'starting' };
			const inTab = this.dataDir;
			const cached = inTab ?? (await this.cachedDataDir());
			let source: typeof this.bootSource = inTab ? 'restart' : cached ? 'cache' : 'initdb';
			let init: { conn: Connection; result: InitResult };
			try {
				init = await this.spawn(assets, cached);
			} catch (e) {
				// A bad cached data directory must not brick the site: forget it and run initdb.
				if (!cached) throw e;
				console.warn('SQL Atlas: the cached engine data could not be used; starting fresh.', e);
				this.dataDir = null;
				void deleteCachedDataDirs();
				init = await this.spawn(assets, null);
				source = 'initdb';
			}
			this.bootSource = source;
			if (init.result.dataDir) this.keepDataDir(init.result.dataDir);
			this.version = init.result.version;
			this.conn = init.conn;
			this.loadedSlug = null;
			this.customInput = null;
			this.status = { state: 'ready' };
			return init.conn;
		} catch (e) {
			this.status = { state: 'failed', message: messageOf(e) };
			// Let a later Run try again from the start (a network blip during download, say).
			this.assetsP = null;
			throw e;
		}
	}

	private async spawn(assets: Assets, dataDir: Blob | null) {
		const conn = new Connection(() => this.lost(conn));
		try {
			const result = await conn.call({
				type: 'init',
				wasmModule: assets.wasmModule,
				initdbModule: assets.initdbModule,
				fsBundle: assets.fsBundle,
				...(dataDir ? { dataDir } : {})
			});
			return { conn, result };
		} catch (e) {
			conn.kill(new EngineError('start failed'));
			throw e;
		}
	}

	/** The worker died (timeout or crash): boot a replacement now, so it is ready sooner. */
	private lost(conn: Connection): void {
		if (this.conn !== conn) return;
		this.conn = null;
		this.loadedSlug = null;
		this.customInput = null;
		this.status = { state: 'restarting' };
		void this.enqueue(() => this.ready()).catch(() => {});
	}

	private assets(): Promise<Assets> {
		this.assetsP ??= downloadAssets((loaded, total) => {
			this.status = { state: 'downloading', loaded, total };
		});
		return this.assetsP;
	}

	private cachedDataDir(): Promise<Blob | null> {
		this.dataDirP ??= readCachedDataDir().then((b) => (this.dataDir ??= b));
		return this.dataDirP;
	}

	/** Keeps the fresh dump for restarts and stores it gzipped for later visits. */
	private keepDataDir(raw: Blob): void {
		this.dataDir = raw;
		void gzip(raw)
			.then(async (gz) => {
				this.dataDir = gz;
				await writeCachedDataDir(gz);
			})
			.catch(() => {});
	}
}

function messageOf(e: unknown): string {
	return e instanceof Error ? e.message : String(e);
}

// ---- Downloads ----

declare const __ENGINE_BYTES__: { wasm: number; data: number; initdb: number };

async function downloadAssets(progress: (loaded: number, total: number) => void): Promise<Assets> {
	// Pages gzips these files, so Content-Length is the compressed size while the stream yields
	// the raw bytes. The raw sizes come from the installed package at build time.
	const sizes = __ENGINE_BYTES__;
	const total = sizes.wasm + sizes.data + sizes.initdb;
	let loaded = 0;
	// When one file fails, the others are cancelled and report no more progress: a late chunk
	// would otherwise put the chip back to "Loading PostgreSQL N%" after it said "failed".
	const abort = new AbortController();
	const tick = (n: number) => {
		if (!abort.signal.aborted) progress((loaded = Math.min(total, loaded + n)), total);
	};
	progress(0, total);
	const [wasm, data, initdb] = await Promise.all([
		fetchBytes(pgliteWasmUrl, tick, abort.signal),
		fetchBytes(pgliteDataUrl, tick, abort.signal),
		fetchBytes(initdbWasmUrl, tick, abort.signal)
	]).catch((e: unknown) => {
		abort.abort();
		throw e;
	});
	const [wasmModule, initdbModule] = await Promise.all([
		WebAssembly.compile(wasm),
		WebAssembly.compile(initdb)
	]);
	return { wasmModule, initdbModule, fsBundle: new Blob([data]) };
}

async function fetchBytes(url: string, tick: (n: number) => void, signal: AbortSignal): Promise<ArrayBuffer> {
	const res = await fetch(url, { signal });
	if (!res.ok || !res.body) throw new EngineError(`Couldn't download the engine (${res.status}).`);
	const reader = res.body.getReader();
	const chunks: Uint8Array[] = [];
	let size = 0;
	for (;;) {
		const { done, value } = await reader.read();
		if (done) break;
		chunks.push(value);
		size += value.length;
		tick(value.length);
	}
	const out = new Uint8Array(size);
	let at = 0;
	for (const c of chunks) {
		out.set(c, at);
		at += c.length;
	}
	return out.buffer;
}

// ---- Data directory cache ----

const GZIP_TYPE = 'application/x-gzip';

async function gzip(blob: Blob): Promise<Blob> {
	const stream = blob.stream().pipeThrough(new CompressionStream('gzip'));
	return new Blob([await new Response(stream).arrayBuffer()], { type: GZIP_TYPE });
}

async function readCachedDataDir(): Promise<Blob | null> {
	try {
		if (typeof caches === 'undefined') return null;
		const cache = await caches.open(CACHE_NAME);
		const res = await cache.match(dataDirUrl(PGLITE_VERSION));
		if (!res) return null;
		// PGlite recognises a gzipped tarball by its MIME type.
		return new Blob([await res.arrayBuffer()], { type: GZIP_TYPE });
	} catch {
		return null;
	}
}

async function writeCachedDataDir(gz: Blob): Promise<void> {
	if (typeof caches === 'undefined') return;
	const cache = await caches.open(CACHE_NAME);
	const url = dataDirUrl(PGLITE_VERSION);
	await cache.put(url, new Response(gz, { headers: { 'content-type': GZIP_TYPE } }));
	// Drop dumps made by other PGlite versions.
	for (const req of await cache.keys()) if (req.url !== url) await cache.delete(req);
}

async function deleteCachedDataDirs(): Promise<void> {
	try {
		if (typeof caches !== 'undefined') await caches.delete(CACHE_NAME);
	} catch {
		// Nothing to clean up.
	}
}

export const engine = new Engine();
