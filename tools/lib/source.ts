/**
 * Reads problem folders and the taxonomy from disk and validates everything that doesn't need
 * the engine (CONTENT §4 gate 1 and the file layout from ARCHITECTURE §4).
 */
import { existsSync, readdirSync, readFileSync, statSync } from 'node:fs';
import { basename, join, relative } from 'node:path';
import { pathToFileURL } from 'node:url';
import { parse as parseYaml } from 'yaml';
import { z } from 'zod';
import type { Plan } from '../../src/lib/problems/types';

export interface Issue {
	/** Path relative to the working directory, so it can be clicked in a terminal. */
	file: string;
	message: string;
}

const Slug = z.string().regex(/^[a-z0-9]+(-[a-z0-9]+)*$/, 'lower-case words joined by hyphens');

const TaxonomySchema = z
	.object({
		difficulties: z.array(
			z.object({ slug: z.enum(['easy', 'medium', 'hard']), label: z.string(), min_tests: z.number().int().positive() }).strict()
		),
		categories: z.array(z.object({ slug: Slug, label: z.string() }).strict()).min(1),
		domains: z.array(z.object({ slug: Slug, label: z.string() }).strict()).min(1)
	})
	.strict();
export type Taxonomy = z.infer<typeof TaxonomySchema>;

const FrontMatterSchema = z
	.object({
		id: z.number().int().positive(),
		slug: Slug,
		title: z.string().min(3),
		difficulty: z.enum(['easy', 'medium', 'hard']),
		categories: z.array(z.string()).min(1).max(4),
		domain: z.string(),
		ordered: z.boolean(),
		compare_column_names: z.boolean().default(false),
		float_tolerance: z.number().positive().optional(),
		/** For problems about empty results: allows the sample's expected output to be empty. */
		sample_may_be_empty: z.boolean().default(false),
		hints: z.array(z.string().min(1)).min(1).max(3),
		added: z.iso.date()
	})
	.strict();
export type FrontMatter = z.infer<typeof FrontMatterSchema>;

export interface SqlFile {
	file: string;
	sql: string;
}

export interface TestSource extends SqlFile {
	/** File name without extension(s), e.g. `03-ties`. */
	id: string;
	num: number;
	name: string;
	checks: string;
}

export interface ProblemSource {
	dir: string;
	folder: string;
	fm: FrontMatter;
	statementMd: string;
	schema: SqlFile;
	tests: TestSource[];
	solution: SqlFile;
	alts: SqlFile[];
	traps: SqlFile[];
	explanationMd: string;
	starter: string;
}

const DEFAULT_STARTER = '-- Write your query here\n';
const FOLDER_RE = /^(\d{4})-([a-z0-9]+(?:-[a-z0-9]+)*)$/;
const TEST_RE = /^(\d{2})-[a-z0-9]+(?:-[a-z0-9]+)*\.(sql|gen\.ts)$/;

export const rel = (p: string) => relative(process.cwd(), p) || '.';

export function loadTaxonomy(file: string, issues: Issue[]): Taxonomy | null {
	if (!existsSync(file)) {
		issues.push({ file: rel(file), message: 'taxonomy file not found' });
		return null;
	}
	const parsed = TaxonomySchema.safeParse(parseYaml(readFileSync(file, 'utf8')));
	if (!parsed.success) {
		for (const m of zodMessages(parsed.error)) issues.push({ file: rel(file), message: m });
		return null;
	}
	return parsed.data;
}

const PlansSchema = z
	.object({
		plans: z.array(
			z
				.object({
					slug: Slug,
					title: z.string().min(3),
					blurb: z.string().min(10),
					sections: z
						.array(z.object({ title: z.string().min(1).optional(), problems: z.array(Slug).min(1) }).strict())
						.min(1)
				})
				.strict()
		)
	})
	.strict();

/**
 * Reads the study plans (`_plans.yaml`, chunk 12e) and checks them against the problems that
 * exist: every slug must be a problem, a plan may not list a problem twice, plan slugs are
 * unique. A missing file means no plans (scratch and fixture folders have none).
 */
export function loadPlans(file: string, problemSlugs: ReadonlySet<string>, issues: Issue[]): Plan[] {
	if (!existsSync(file)) return [];
	const parsed = PlansSchema.safeParse(parseYaml(readFileSync(file, 'utf8')));
	if (!parsed.success) {
		for (const m of zodMessages(parsed.error)) issues.push({ file: rel(file), message: m });
		return [];
	}
	return checkPlans(
		parsed.data.plans.map((p) => ({
			...p,
			blurb: p.blurb.trim(),
			sections: p.sections.map((s) => ({ title: s.title ?? null, problems: s.problems }))
		})),
		problemSlugs,
		rel(file),
		issues
	);
}

/** The cross-checks of loadPlans, separate so unit tests can call it without a file. */
export function checkPlans(plans: Plan[], problemSlugs: ReadonlySet<string>, file: string, issues: Issue[]): Plan[] {
	const seenPlans = new Set<string>();
	for (const plan of plans) {
		if (seenPlans.has(plan.slug)) issues.push({ file, message: `plan "${plan.slug}" is defined twice` });
		seenPlans.add(plan.slug);
		const seen = new Set<string>();
		for (const slug of plan.sections.flatMap((s) => s.problems)) {
			if (!problemSlugs.has(slug)) issues.push({ file, message: `plan "${plan.slug}": no problem "${slug}"` });
			if (seen.has(slug)) issues.push({ file, message: `plan "${plan.slug}": "${slug}" is listed twice` });
			seen.add(slug);
		}
	}
	return plans;
}

/** Folders under `problemsDir` that hold problems (`NNNN-slug`); `_` and `.` folders are skipped. */
export function listProblemDirs(problemsDir: string, issues: Issue[]): string[] {
	const dirs: string[] = [];
	for (const name of readdirSync(problemsDir).sort()) {
		const full = join(problemsDir, name);
		if (name.startsWith('_') || name.startsWith('.') || !statSync(full).isDirectory()) continue;
		if (!FOLDER_RE.test(name)) {
			issues.push({ file: rel(full), message: 'problem folders are named NNNN-slug, e.g. 0004-second-highest-order' });
			continue;
		}
		dirs.push(full);
	}
	return dirs;
}

/**
 * Reads one problem folder. Returns null (with issues recorded) when anything is missing or
 * invalid, so the engine phase never sees a half-read problem.
 */
export async function readProblem(
	dir: string,
	taxonomy: Taxonomy,
	domainsDir: string,
	issues: Issue[]
): Promise<ProblemSource | null> {
	const before = issues.length;
	const folder = basename(dir);
	const file = (name: string) => join(dir, name);
	const err = (f: string, message: string) => issues.push({ file: rel(f), message });

	const readRequired = (name: string): string => {
		const f = file(name);
		if (!existsSync(f)) {
			err(f, 'missing (every problem needs problem.md, schema.sql, tests/, solution.sql, explanation.md)');
			return '';
		}
		const text = readFileSync(f, 'utf8');
		if (!text.trim()) err(f, 'is empty');
		return text;
	};

	// problem.md: front matter + statement
	const problemMd = readRequired('problem.md');
	let fm: FrontMatter | null = null;
	let statementMd = '';
	if (problemMd) {
		const m = /^---\r?\n([\s\S]*?)\r?\n---\r?\n?([\s\S]*)$/.exec(problemMd);
		if (!m) err(file('problem.md'), 'must start with YAML front matter between --- lines');
		else {
			statementMd = m[2].trim();
			if (!statementMd) err(file('problem.md'), 'has no statement after the front matter');
			let raw: unknown;
			try {
				raw = parseYaml(m[1]);
			} catch (e) {
				err(file('problem.md'), `front matter is not valid YAML: ${(e as Error).message}`);
			}
			if (raw !== undefined) {
				const parsed = FrontMatterSchema.safeParse(raw);
				if (!parsed.success) for (const msg of zodMessages(parsed.error)) err(file('problem.md'), `front matter ${msg}`);
				else fm = parsed.data;
			}
		}
	}

	if (fm) {
		const [, num, slug] = FOLDER_RE.exec(folder)!;
		if (Number(num) !== fm.id) err(file('problem.md'), `id ${fm.id} doesn't match the folder number ${num}`);
		if (slug !== fm.slug) err(file('problem.md'), `slug "${fm.slug}" doesn't match the folder name "${slug}"`);
		const cats = new Set(taxonomy.categories.map((c) => c.slug));
		for (const c of fm.categories) {
			if (!cats.has(c)) err(file('problem.md'), `unknown category "${c}" (see problems/_taxonomy.yaml)`);
		}
		if (new Set(fm.categories).size !== fm.categories.length) err(file('problem.md'), 'categories are listed twice');
		if (!taxonomy.domains.some((d) => d.slug === fm.domain)) {
			err(file('problem.md'), `unknown domain "${fm.domain}" (see problems/_taxonomy.yaml)`);
		} else if (!existsSync(join(domainsDir, `${fm.domain}.md`))) {
			err(file('problem.md'), `domain "${fm.domain}" has no house style yet (${rel(join(domainsDir, fm.domain + '.md'))})`);
		}
	}

	const schemaSql = readRequired('schema.sql');
	if (schemaSql && /\binsert\s+into\b/i.test(schemaSql)) {
		err(file('schema.sql'), 'holds CREATE statements only; put rows in the test files');
	}
	const solutionSql = readRequired('solution.sql');
	const explanationMd = readRequired('explanation.md');
	const starter = existsSync(file('starter.sql')) ? readFileSync(file('starter.sql'), 'utf8') : DEFAULT_STARTER;

	const tests = await readTests(join(dir, 'tests'), err);
	const alts = readSqlDir(join(dir, 'alt'));
	const traps = readSqlDir(join(dir, 'traps'));

	if (issues.length > before || !fm) return null;
	return {
		dir,
		folder,
		fm,
		statementMd,
		schema: { file: rel(file('schema.sql')), sql: schemaSql },
		tests,
		solution: { file: rel(file('solution.sql')), sql: solutionSql },
		alts,
		traps,
		explanationMd,
		starter
	};
}

async function readTests(dir: string, err: (f: string, m: string) => void): Promise<TestSource[]> {
	if (!existsSync(dir)) {
		err(dir, 'missing: every problem needs a tests/ folder');
		return [];
	}
	const tests: TestSource[] = [];
	const seen = new Map<number, string>();
	for (const name of readdirSync(dir).sort()) {
		const f = join(dir, name);
		const m = TEST_RE.exec(name);
		if (!m) {
			err(f, 'test files are named NN-slug.sql (or NN-slug.gen.ts for generated data)');
			continue;
		}
		const num = Number(m[1]);
		if (seen.has(num)) {
			err(f, `test number ${m[1]} is also used by ${seen.get(num)}`);
			continue;
		}
		seen.set(num, name);
		const id = name.replace(/\.(sql|gen\.ts)$/, '');
		if (m[2] === 'sql') {
			const sql = readFileSync(f, 'utf8');
			const header = (key: string) => new RegExp(`^--\\s*${key}:\\s*(.+)$`, 'm').exec(sql)?.[1].trim();
			const testName = header('name');
			const checks = header('checks');
			if (!testName || !checks) {
				err(f, 'must start with "-- name: …" and "-- checks: …" comment lines');
				continue;
			}
			tests.push({ file: rel(f), id, num, name: testName, checks, sql });
		} else {
			// Generated data: the module exports `name`, `checks` and a default function returning SQL.
			try {
				const mod = await import(pathToFileURL(f).href);
				const sql = mod.default?.();
				if (typeof mod.name !== 'string' || typeof mod.checks !== 'string' || typeof sql !== 'string') {
					err(f, 'must export `name` and `checks` strings and a default function returning SQL');
					continue;
				}
				tests.push({ file: rel(f), id, num, name: mod.name, checks: mod.checks, sql });
			} catch (e) {
				err(f, `could not run the generator: ${(e as Error).message}`);
			}
		}
	}
	if (tests.length && tests[0].num !== 1) {
		err(dir, 'the first test must be 01 (the visible sample)');
	}
	return tests;
}

function readSqlDir(dir: string): SqlFile[] {
	if (!existsSync(dir)) return [];
	return readdirSync(dir)
		.filter((n) => n.endsWith('.sql'))
		.sort()
		.map((n) => ({ file: rel(join(dir, n)), sql: readFileSync(join(dir, n), 'utf8') }));
}

function zodMessages(error: z.ZodError): string[] {
	return error.issues.map((i) => {
		const path = i.path.length ? `"${i.path.join('.')}"` : '(root)';
		return `${path}: ${i.message}`;
	});
}
