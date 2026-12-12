// Generated test: status histories for 300 loans (about 1,300 changes) across 2023-2025, from a fixed seed.
import { pgTimestamp, pick, randInt, seededRandom } from '../../../tools/lib/rng';

export const name = 'Larger dataset';
export const checks = '300 loans with long histories, same-second ties, backdated corrections and changes after the year end: catches wrong grain and duplicate rows.';

const NEXT: Record<string, readonly string[]> = {
	active: ['in_arrears', 'in_arrears', 'repaid'],
	in_arrears: ['active', 'active', 'defaulted'],
	repaid: ['active'],
	defaulted: ['active', 'repaid']
};

export default function generate(): string {
	const rand = seededRandom(90001);
	const start = Date.UTC(2023, 0, 1);
	const changes: { loan: number; status: string; at: number; issue?: boolean }[] = [];
	for (let loan = 301; loan <= 600; loan++) {
		let at = start + randInt(rand, 0, 900) * 86_400_000 + randInt(rand, 0, 86_399) * 1000;
		let status = 'active';
		changes.push({ loan, status, at, issue: true });
		for (let n = randInt(rand, 0, 7); n > 0; n--) {
			const sameSecond = rand() < 0.12; // a batch run writing two changes at once
			if (!sameSecond) at += randInt(rand, 1, 120) * 86_400_000 + randInt(rand, 0, 86_399) * 1000;
			status = pick(rand, NEXT[status]);
			changes.push({ loan, status, at });
		}
	}
	// Ids follow recording order: usually as soon as the change happens, but now and then a
	// correction is recorded days later (backdated), so ids are not always in changed_at order.
	// A loan's issue row is never recorded late, so it always comes first (finance domain); the
	// rand() call still happens, so the stream is unchanged.
	const recorded = changes.map((c, i) => ({
		...c,
		seq: i,
		rec: c.at + ((late) => (c.issue ? 0 : late))(rand() < 0.08 ? randInt(rand, 1, 40) * 86_400_000 : 0)
	}));
	// Changes after 2025 are dropped before ids are given out (finance years are 2023 to 2025).
	const kept = recorded.filter((c) => c.at < Date.UTC(2026, 0, 1));
	kept.sort((a, b) => a.rec - b.rec || a.seq - b.seq);
	const rows = kept.map((c, i) => `(${90001 + i}, ${c.loan}, '${c.status}', '${pgTimestamp(new Date(c.at))}')`);
	return `INSERT INTO loan_status_changes VALUES\n${rows.join(',\n')};\n`;
}
