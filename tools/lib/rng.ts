/**
 * Seeded random numbers for generated test datasets (`tests/NN-name.gen.ts`). The same seed gives
 * the same data on every machine, so expected outputs never drift.
 */
export function seededRandom(seed: number): () => number {
	// mulberry32
	let a = seed >>> 0;
	return () => {
		a = (a + 0x6d2b79f5) >>> 0;
		let t = a;
		t = Math.imul(t ^ (t >>> 15), t | 1);
		t ^= t + Math.imul(t ^ (t >>> 7), t | 61);
		return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
	};
}

/** Integer in [min, max]. */
export const randInt = (rand: () => number, min: number, max: number) => min + Math.floor(rand() * (max - min + 1));

export const pick = <T>(rand: () => number, items: readonly T[]): T => items[Math.floor(rand() * items.length)];

/** Formats a UTC date-time as a Postgres timestamp literal body: `2024-03-01 09:15:00`. */
export const pgTimestamp = (d: Date) => d.toISOString().slice(0, 19).replace('T', ' ');
