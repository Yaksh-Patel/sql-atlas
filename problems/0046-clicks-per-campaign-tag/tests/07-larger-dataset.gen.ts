// Generated test: 1,500 clicks over a month with tags in every position and case, from a fixed seed.
import { pgTimestamp, pick, randInt, seededRandom } from '../../../tools/lib/rng';

export const name = 'Larger dataset';
export const checks =
	'1,500 clicks with tags in any position and case, fragments, shared links and untagged URLs: catches each parsing slip at scale.';

const TAGS = ['spring-bulbs', 'herb_kit_launch', 'summer-sale', 'grow-your-own', 'rose-week', 'soil-care', 'fern-friday'] as const;
const PATHS = ['', 'bulbs', 'bulbs/tulips', 'herbs/basil', 'pots', 'seeds', 'roses', 'tools/trowels', 'ferns', 'compost'] as const;
const OTHER = ['utm_source=search', 'utm_source=social', 'utm_source=email', 'utm_medium=cpc', 'utm_content=banner-a', 'utm_term=planters'] as const;
const FRAGMENTS = ['reviews', 'sizes', 'care-guide', 'offers'] as const;

/** Upper, lower or capitalised words, as people type tags by hand. */
function vary(rand: () => number, tag: string): string {
	const r = rand();
	if (r < 0.6) return tag;
	if (r < 0.8) return tag.toUpperCase();
	return tag.replace(/(^|[-_])([a-z])/g, (_, sep: string, ch: string) => sep + ch.toUpperCase());
}

export default function generate(): string {
	const rand = seededRandom(46202612);
	const start = Date.UTC(2025, 8, 1); // 1 September 2025
	const rows: string[] = [];
	for (let id = 10000; id < 11500; id++) {
		const params: string[] = [];
		for (let k = randInt(rand, 0, 3); k > 0; k--) params.push(pick(rand, OTHER));
		const r = rand();
		if (r < 0.75) {
			// Tagged: put utm_campaign at a random position among the other parameters.
			params.splice(randInt(rand, 0, params.length), 0, `utm_campaign=${vary(rand, pick(rand, TAGS))}`);
		}
		// Shared links carry the original campaign too, often in front.
		if (rand() < 0.12) params.splice(rand() < 0.7 ? 0 : params.length, 0, `orig_utm_campaign=${pick(rand, TAGS)}`);
		if (rand() < 0.06) params.splice(0, 0, `utm_campaign_id=${randInt(rand, 1, 90)}`);
		const query = params.length > 0 ? `?${params.join('&')}` : '';
		const fragment = rand() < 0.2 ? `#${pick(rand, FRAGMENTS)}` : '';
		const url = `https://brightfern.example/${pick(rand, PATHS)}${query}${fragment}`;
		const at = new Date(start + randInt(rand, 0, 30 * 86_400 - 1) * 1000);
		rows.push(`(${id}, ${randInt(rand, 1000, 1700)}, '${pgTimestamp(at)}', '${url}')`);
	}
	return `INSERT INTO clicks VALUES\n${rows.join(',\n')};\n`;
}
