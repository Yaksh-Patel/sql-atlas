import { describe, expect, it } from 'vitest';
import { loadFonts, problemCard, renderPng, siteCard } from './og';

/** Width and height from a PNG's IHDR chunk. */
const size = (png: Buffer) => ({ width: png.readUInt32BE(16), height: png.readUInt32BE(20) });

describe('Open Graph cards', () => {
	const fonts = loadFonts();
	const card = problemCard(
		{
			id: 7,
			title: 'A long enough title to wrap onto a second line of the card',
			difficulty: 'hard',
			categories: ['Pivoting & conditional aggregation', 'Running totals & moving averages', 'Joins']
		},
		'example.com/sql-atlas'
	);

	it('renders a 1200×630 PNG', async () => {
		const png = await renderPng(card, fonts);
		expect(png.subarray(0, 8)).toEqual(Buffer.from([0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a]));
		expect(size(png)).toEqual({ width: 1200, height: 630 });
	});

	it('is deterministic', async () => {
		const site = siteCard({ problems: 3, byDifficulty: { easy: 1, medium: 1, hard: 1 } }, 'example.com');
		const [a, b] = [await renderPng(site, fonts), await renderPng(site, fonts)];
		expect(a.equals(b)).toBe(true);
	});

	it('drops to one category chip when two would overflow', () => {
		const json = JSON.stringify(card);
		expect(json).toContain('Pivoting & conditional aggregation');
		expect(json).not.toContain('Running totals');
		expect(json).toContain('+2');
	});
});
