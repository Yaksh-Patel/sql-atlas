// Generated test: a 300-person organisation with a random reporting tree, from a fixed seed.
import { pick, randInt, seededRandom } from '../../../tools/lib/rng';

export const name = 'Larger organisation';
export const checks = 'A 300-person organisation with ids in no particular order and some shared names: catches joins that drop, repeat or mix up people.';

const FIRST = ['Ada', 'Bram', 'Cleo', 'Dev', 'Esme', 'Farid', 'Greta', 'Hal', 'Ines', 'Jun', 'Kit', 'Lior', 'Mina', 'Nils', 'Orla', 'Pavel'] as const;
const LAST = ['Ashby', 'Brennan', 'Castell', 'Dunmore', 'Eklund', 'Fairley', 'Gorman', 'Hesketh', 'Iqbal', 'Jarvis', 'Kowal', 'Lund'] as const;
const TITLES = ['Engineer', 'Designer', 'Analyst', 'Consultant', 'Coordinator', 'Accountant'] as const;

export default function generate(): string {
	const rand = seededRandom(20261206);
	const n = 300;
	// Position k in the tree gets a random employee id, so managers don't always have smaller ids.
	const ids = Array.from({ length: n }, (_, k) => k + 1);
	for (let k = n - 1; k > 0; k--) {
		const j = randInt(rand, 0, k);
		[ids[k], ids[j]] = [ids[j], ids[k]];
	}
	const rows: string[] = [];
	for (let k = 0; k < n; k++) {
		let manager = 'NULL';
		let title: string = pick(rand, TITLES);
		if (k === 0) title = 'Chief Executive';
		else if (k < 4 && rand() < 0.5) manager = 'NULL'; // a few new hires with no manager recorded
		else manager = String(ids[randInt(rand, 0, Math.min(k - 1, 40))]);
		rows.push(`(${ids[k]}, '${pick(rand, FIRST)} ${pick(rand, LAST)}', ${manager}, '${title}')`);
	}
	return `INSERT INTO employees VALUES\n${rows.join(',\n')};\n`;
}
