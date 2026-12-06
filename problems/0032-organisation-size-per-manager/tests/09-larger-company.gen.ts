// Generated test: about 1,800 people ever employed (a sixth of them leavers) in a few separate trees, from a fixed seed.
import { pick, randInt, seededRandom } from '../../../tools/lib/rng';

export const name = 'Larger company';
export const checks = 'About 1,800 people in deep trees with leavers and chains of leavers: catches walks that stop early, multiplied counts, leavers counted and slow approaches.';

const FIRST = ['Ada', 'Bram', 'Cleo', 'Dev', 'Esme', 'Farid', 'Greta', 'Hal', 'Ines', 'Jun', 'Kit', 'Lior', 'Mina', 'Nils', 'Orla', 'Pavel', 'Rhea', 'Sol'] as const;
const LAST = ['Ashby', 'Brennan', 'Castell', 'Dunmore', 'Eklund', 'Fairley', 'Gorman', 'Hesketh', 'Iqbal', 'Jarvis', 'Kowal', 'Lund', 'Marlow', 'Nakamura'] as const;

export default function generate(): string {
	const rand = seededRandom(20261206);
	// Ids are handed out in order and a manager always has a smaller id, so there are no cycles.
	const currentManagers: number[] = []; // current employees who may take on reports
	const leavers: number[] = [];
	const rows: string[] = [];
	const leftOn = () => `'${2016 + randInt(rand, 0, 9)}-${String(randInt(rand, 1, 12)).padStart(2, '0')}-${String(randInt(rand, 1, 28)).padStart(2, '0')}'`;
	// Prefer recently added managers, so chains grow several levels deep.
	const chooseManager = (pool: number[]) =>
		rand() < 0.6 ? pool[Math.max(0, pool.length - randInt(rand, 1, 12))] : pick(rand, pool);
	for (let id = 1; id <= 1800; id++) {
		const leaver = id > 1 && rand() < 0.17;
		let manager = 'NULL';
		if (leaver) {
			// A leaver reported to a current employee or to another leaver.
			const pool = leavers.length > 0 && rand() < 0.3 ? leavers : currentManagers;
			manager = String(chooseManager(pool));
			leavers.push(id);
		} else {
			// The odd current employee has no manager recorded and starts a tree of their own.
			if (id > 1 && rand() >= 0.006) manager = String(chooseManager(currentManagers));
			if (id === 1 || rand() < 0.22) currentManagers.push(id);
		}
		rows.push(`(${id}, '${pick(rand, FIRST)} ${pick(rand, LAST)}', ${manager}, ${leaver ? leftOn() : 'NULL'})`);
	}
	return `INSERT INTO employees VALUES\n${rows.join(',\n')};\n`;
}
