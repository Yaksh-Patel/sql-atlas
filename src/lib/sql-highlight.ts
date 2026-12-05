/**
 * Static SQL highlighting for code that isn't in the editor (solutions, alternatives,
 * submissions): the editor's own PostgreSQL parser and the same token colours, as spans with
 * `syn-*` classes (styled in base.css from the `--syn-*` tokens). Pure, so it also prerenders.
 */
import { PostgreSQL } from '@codemirror/lang-sql';
import { highlightCode, tagHighlighter, tags as t } from '@lezer/highlight';

/** Keep in step with the HighlightStyle in SqlEditor.svelte. */
const highlighter = tagHighlighter([
	{ tag: [t.keyword, t.operatorKeyword, t.modifier, t.typeName, t.standard(t.name)], class: 'syn-k' },
	{ tag: [t.string, t.special(t.string)], class: 'syn-s' },
	{ tag: [t.number, t.bool, t.null], class: 'syn-n' },
	{ tag: [t.function(t.variableName), t.special(t.name)], class: 'syn-f' },
	{ tag: t.operator, class: 'syn-o' },
	{ tag: [t.punctuation, t.bracket, t.separator], class: 'syn-p' },
	{ tag: [t.lineComment, t.blockComment], class: 'syn-c' }
]);

export interface Segment {
	text: string;
	/** Empty for plain text. */
	cls: string;
}

export function highlightSql(code: string): Segment[] {
	const out: Segment[] = [];
	const push = (text: string, cls: string) => {
		const last = out[out.length - 1];
		if (last && last.cls === cls) last.text += text;
		else out.push({ text, cls });
	};
	highlightCode(code, PostgreSQL.language.parser.parse(code), highlighter, push, () => push('\n', ''));
	return out;
}
