// Generated test: about 2,500 posts (a fifth of them originals) with reshare chains up to a dozen or more levels deep and some deleted posts, from a fixed seed.
import { pgTimestamp, randInt, seededRandom } from '../../../tools/lib/rng';

export const name = 'Larger dataset';
export const checks = 'About 2,500 posts in deep, branching reshare trees with deleted posts at every level: catches walks that stop early, hidden reshares counted, off-by-one depths and slow approaches.';

export default function generate(): string {
	const rand = seededRandom(49122026);
	let t = Date.UTC(2024, 0, 1);
	const rows: string[] = [];
	const ids: number[] = [];
	// Ids and times only go up, and a reshare always points to an earlier post, so there are no cycles.
	for (let id = 600001; id <= 602500; id++) {
		t += randInt(rand, 30, 3_600) * 1000;
		let from = 'NULL';
		if (ids.length > 0 && rand() >= 0.2) {
			// Mostly reshare something recent, so chains grow deep; sometimes anything older.
			const back = rand() < 0.7 ? randInt(rand, 1, Math.min(25, ids.length)) : randInt(rand, 1, ids.length);
			from = String(ids[ids.length - back]);
		}
		const deleted = rand() < 0.05 ? `'${pgTimestamp(new Date(t + randInt(rand, 60, 30 * 86_400) * 1000))}'` : 'NULL';
		rows.push(`(${id}, ${randInt(rand, 4001, 4400)}, ${from}, '${pgTimestamp(new Date(t))}', ${deleted})`);
		ids.push(id);
	}
	return `INSERT INTO posts VALUES\n${rows.join(',\n')};\n`;
}
