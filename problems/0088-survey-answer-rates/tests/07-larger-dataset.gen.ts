// Generated test: about 1,500 survey responses across three versions, from a fixed seed.
import { pgTimestamp, pick, randInt, seededRandom } from '../../../tools/lib/rng';

export const name = 'Larger dataset';
export const checks =
	'About 1,500 responses from three survey versions, with answers of every type and skips as JSON null, "" and spaces: catches miscounted skips, wrong denominators and whole-number rates at scale.';

const VERSIONS: Record<number, readonly string[]> = {
	1: ['delivery_rating', 'plant_condition', 'comments'],
	2: ['delivery_rating', 'plant_condition', 'packaging_rating', 'heard_from', 'comments'],
	3: ['delivery_rating', 'packaging_rating', 'heard_from', 'would_recommend', 'comments'],
};
const CONDITIONS = ['perfect', 'minor damage', 'damaged'] as const;
const SOURCES = ['friend', 'search', 'instagram', 'podcast', 'newsletter'] as const;
const COMMENTS = ['Lovely ferns', 'Late by a week', 'Pot cracked', 'Great moss', 'More succulents please', 'ok'] as const;

function answer(rand: () => number, question: string): string {
	switch (question) {
		case 'delivery_rating':
		case 'packaging_rating':
			return String(randInt(rand, 1, 5));
		case 'plant_condition':
			return `"${pick(rand, CONDITIONS)}"`;
		case 'heard_from':
			return `"${pick(rand, SOURCES)}"`;
		case 'would_recommend':
			return rand() < 0.7 ? 'true' : 'false';
		default:
			return `"${pick(rand, COMMENTS)}"`;
	}
}

export default function generate(): string {
	const rand = seededRandom(88102025);
	const rows: string[] = [];
	for (let id = 1; id <= 1500; id++) {
		const version = id <= 400 ? 1 : id <= 900 ? 2 : 3;
		const start = Date.UTC(2025, version === 1 ? 2 : version === 2 ? 5 : 9, 1);
		const at = pgTimestamp(new Date(start + randInt(rand, 0, 80 * 86_400) * 1000));
		const pairs: string[] = [];
		if (rand() >= 0.03) {
			for (const q of VERSIONS[version]) {
				if (q === 'heard_from' && rand() < 0.25) continue; // only asked of first orders
				// Free text is skipped far more often than a rating.
				const skip = rand() < (q === 'comments' ? 0.65 : 0.15);
				let value: string;
				if (!skip) value = answer(rand, q);
				else if (version === 2 || (q !== 'comments' && q !== 'heard_from' && q !== 'plant_condition')) value = 'null';
				else value = pick(rand, ['""', '" "', '"   "', 'null'] as const);
				pairs.push(`"${q}": ${value}`);
			}
		}
		rows.push(`(${id}, ${randInt(rand, 5000, 6200)}, ${version}, '${at}', '{${pairs.join(', ')}}')`);
	}
	return `INSERT INTO survey_responses VALUES\n${rows.join(',\n')};\n`;
}
