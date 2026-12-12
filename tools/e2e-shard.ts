/**
 * The e2e tests for one CI runner, split by recorded time (tools/lib/shard.ts; chunk 21b).
 *
 *   tsx tools/e2e-shard.ts pick 3/8 shard.txt   writes runner 3's tests, for `playwright test --test-list shard.txt`
 *   tsx tools/e2e-shard.ts plan 8               prints every runner's share, without writing
 *   tsx tools/e2e-shard.ts record report.json…  rewrites e2e/durations.json from JSON reports
 *
 * Record after adding many tests, or when a CI run's shards drift apart: run the whole suite with
 * `--reporter=json` (PLAYWRIGHT_JSON_OUTPUT_NAME=report.json), built as CI builds and with
 * E2E_TRAPS_JSON set (ARCHITECTURE §8), and record it. Tests missing from
 * the record still run: they weigh their file's median.
 */
import { execFileSync } from 'node:child_process';
import { readFileSync, writeFileSync } from 'node:fs';
import { assignShards, listProblems, weigh, type Durations, type ListedTest } from './lib/shard';

const DURATIONS = 'e2e/durations.json';

interface JsonSuite {
	title: string;
	file: string;
	specs?: {
		title: string;
		file: string;
		tests: { projectName: string; results: { duration: number }[] }[];
	}[];
	suites?: JsonSuite[];
}

/** Every test in a Playwright JSON report (or `--list --reporter=json`), with its last result's time. */
function walk(report: { suites: JsonSuite[] }): (ListedTest & { seconds?: number })[] {
	const out: (ListedTest & { seconds?: number })[] = [];
	const visit = (suite: JsonSuite, path: string[]) => {
		for (const spec of suite.specs ?? []) {
			if ([...path, spec.title].some((title) => title.includes('›'))) {
				throw new Error(`A test list can't name a test with "›" in its title: ${spec.title}`);
			}
			const id = [spec.file, ...path, spec.title].join(' › ');
			for (const t of spec.tests) {
				const last = t.results.at(-1);
				out.push({ id, project: t.projectName, file: spec.file, seconds: last && last.duration / 1000 });
			}
		}
		for (const s of suite.suites ?? []) visit(s, [...path, s.title]);
	};
	// The top-level suites are the files; their titles aren't part of a test's title path.
	for (const file of report.suites) visit(file, []);
	return out;
}

function playwrightList(extra: string[] = []): ListedTest[] {
	const json = execFileSync('npx', ['playwright', 'test', '--list', '--reporter=json', ...extra], {
		encoding: 'utf8',
		maxBuffer: 256 * 1024 * 1024,
		stdio: ['ignore', 'pipe', 'inherit']
	});
	return walk(JSON.parse(json));
}

function readDurations(): Durations {
	try {
		return JSON.parse(readFileSync(DURATIONS, 'utf8')) as Durations;
	} catch {
		console.warn(`No ${DURATIONS}: every test weighs the same.`);
		return {};
	}
}

function split(total: number) {
	const tests = playwrightList();
	const problems = listProblems(tests);
	if (problems.length) throw new Error(`Can't split the tests by name:\n${problems.join('\n')}`);
	const weights = weigh(tests, readDurations());
	const shard = assignShards(weights, total);
	const load = new Array<number>(total).fill(0);
	shard.forEach((s, i) => (load[s] += weights[i]));
	return { tests, shard, load };
}

const fmt = (s: number) => `${Math.round(s)} s`;

const [cmd, arg, out] = process.argv.slice(2);
if (cmd === 'pick' || cmd === 'plan') {
	const m = /^(?:(\d+)\/)?(\d+)$/.exec(arg ?? '');
	const total = Number(m?.[2]);
	const current = Number(m?.[1] ?? 0);
	if (!m || total < 1 || (cmd === 'pick' && (current < 1 || current > total || !out))) {
		throw new Error('usage: e2e-shard.ts pick <current>/<total> <out-file> | plan <total>');
	}
	const { tests, shard, load } = split(total);
	const sum = load.reduce((a, b) => a + b, 0);
	console.log(
		`${tests.length} tests, ${fmt(sum)} recorded; per runner ${fmt(Math.min(...load))}–${fmt(Math.max(...load))}`
	);
	if (cmd === 'plan') {
		load.forEach((l, s) => console.log(`  ${s + 1}/${total}: ${shard.filter((x) => x === s).length} tests, ${fmt(l)}`));
	} else {
		const mine = tests.filter((_, i) => shard[i] === current - 1);
		writeFileSync(out, mine.map((t) => `[${t.project}] › ${t.id}`).join('\n') + '\n');
		// Check that Playwright picks exactly these tests from the file.
		const picked = playwrightList(['--test-list', out]);
		const want = new Set(mine.map((t) => `${t.project} ${t.id}`));
		if (picked.length !== mine.length || picked.some((t) => !want.has(`${t.project} ${t.id}`))) {
			throw new Error(`Playwright picks ${picked.length} tests from ${out}, not the ${mine.length} written`);
		}
		console.log(`Runner ${current}/${total}: ${mine.length} tests, ${fmt(load[current - 1])} → ${out}`);
	}
} else if (cmd === 'record' && arg) {
	// One report of the whole suite, or one per runner.
	const tests = process.argv.slice(3).flatMap((file) => walk(JSON.parse(readFileSync(file, 'utf8'))));
	const durations: Durations = {};
	for (const t of tests) {
		if (t.seconds !== undefined && t.project === 'chrome') durations[t.id] = Math.round(t.seconds * 10) / 10;
	}
	const sorted = Object.fromEntries(Object.entries(durations).sort(([a], [b]) => (a < b ? -1 : 1)));
	writeFileSync(DURATIONS, JSON.stringify(sorted, null, '\t') + '\n');
	console.log(`${Object.keys(sorted).length} test times → ${DURATIONS}`);
} else {
	throw new Error('usage: e2e-shard.ts pick <current>/<total> <out-file> | plan <total> | record <report.json>…');
}
