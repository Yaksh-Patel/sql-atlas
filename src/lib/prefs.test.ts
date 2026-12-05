import { readFileSync } from 'node:fs';
import { beforeEach, describe, expect, it } from 'vitest';
import { EDITOR_FONT, PREFS_KEY, STORAGE_PREFIX, editorFontSize, readPrefs, writePrefs } from './prefs';

class MemoryStorage {
	#data = new Map<string, string>();
	getItem(k: string) {
		return this.#data.get(k) ?? null;
	}
	setItem(k: string, v: string) {
		this.#data.set(k, v);
	}
	removeItem(k: string) {
		this.#data.delete(k);
	}
	clear() {
		this.#data.clear();
	}
}

describe('prefs', () => {
	beforeEach(() => {
		(globalThis as { localStorage?: unknown }).localStorage = new MemoryStorage();
	});

	it('uses the namespaced key', () => {
		expect(STORAGE_PREFIX).toBe('sql-atlas:v1:');
		expect(PREFS_KEY.startsWith(STORAGE_PREFIX)).toBe(true);
	});

	it('the no-flash script in app.html reads the same key', () => {
		const html = readFileSync(new URL('../app.html', import.meta.url), 'utf8');
		expect(html).toContain(`localStorage.getItem('${PREFS_KEY}')`);
	});

	it('merges writes and survives bad JSON', () => {
		expect(readPrefs()).toEqual({});
		writePrefs({ theme: 'dark' });
		expect(readPrefs()).toEqual({ theme: 'dark' });
		localStorage.setItem(PREFS_KEY, '{not json');
		expect(readPrefs()).toEqual({});
	});

	it('accepts only whole editor font sizes in range', () => {
		expect(editorFontSize({})).toBe(EDITOR_FONT.default);
		expect(editorFontSize({ editorFontSize: 16 })).toBe(16);
		expect(editorFontSize({ editorFontSize: EDITOR_FONT.max + 1 })).toBe(EDITOR_FONT.default);
		expect(editorFontSize({ editorFontSize: 13.5 })).toBe(EDITOR_FONT.default);
		expect(editorFontSize({ editorFontSize: '18' as unknown as number })).toBe(EDITOR_FONT.default);
	});
});
