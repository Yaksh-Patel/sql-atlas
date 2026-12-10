// Generated test: seven warehouses (about 600 nodes) with skipped levels, empty branches and orphaned chains, from a fixed seed.
import { randInt, seededRandom } from '../../../tools/lib/rng';

export const name = 'Larger layout';
export const checks =
	'Seven warehouses with and without zones, floor bins, empty shelves, node ids in shuffled order and a few deleted nodes that orphan whole branches: catches fixed-depth joins, partial codes and wrong padding at scale.';

type Node = { id: number; parent: number | null; kind: string; num: number };

export default function generate(): string {
	const rand = seededRandom(89062025);
	const nodes: Node[] = [];
	// Ids are handed out from a shuffled pool, so they say nothing about depth.
	const pool = Array.from({ length: 2000 }, (_, i) => i + 1);
	for (let i = pool.length - 1; i > 0; i--) {
		const j = Math.floor(rand() * (i + 1));
		[pool[i], pool[j]] = [pool[j], pool[i]];
	}
	let next = 0;
	const add = (parent: number | null, kind: string, num: number) => {
		const node = { id: pool[next++], parent, kind, num };
		nodes.push(node);
		return node.id;
	};
	const fillAisle = (aisle: number) => {
		let bin = 1;
		if (rand() < 0.3) for (let k = randInt(rand, 2, 4); k > 0; k--) add(aisle, 'bin', bin++);
		const shelves = randInt(rand, 1, 4);
		for (let s = 1; s <= shelves; s++) {
			const shelf = add(aisle, 'shelf', s);
			if (rand() < 0.1) continue; // a new shelf with nothing on it yet
			for (let k = randInt(rand, 1, 6); k > 0; k--) add(shelf, 'bin', bin++);
		}
	};
	for (let w = 1; w <= 7; w++) {
		const wh = add(null, 'warehouse', w);
		if (w % 2 === 1) {
			for (let z = 1, zones = randInt(rand, 2, 3); z <= zones; z++) {
				const zone = add(wh, 'zone', z);
				if (rand() < 0.1) continue; // an empty zone
				for (let a = 1, aisles = randInt(rand, 3, 6); a <= aisles; a++) fillAisle(add(zone, 'aisle', z * 20 + a));
			}
		} else {
			for (let a = 1, aisles = randInt(rand, 4, 12); a <= aisles; a++) fillAisle(add(wh, 'aisle', a));
		}
	}
	// Take a few nodes out of the system; whatever was under them is left orphaned.
	const deleted = new Set<number>();
	while (deleted.size < 6) {
		const n = nodes[randInt(rand, 0, nodes.length - 1)];
		if (n.kind !== 'warehouse') deleted.add(n.id);
	}
	const rows = nodes
		.filter((n) => !deleted.has(n.id))
		.map((n) => `(${n.id}, ${n.parent ?? 'NULL'}, '${n.kind}', ${n.num})`);
	return `INSERT INTO storage_nodes VALUES\n${rows.join(',\n')};\n`;
}
