/**
 * Transfer links: progress, drafts, bookmarks and the activity log, deflated and base64url-encoded into a URL hash, so
 * another browser can import them by opening the link. The hash never reaches a server.
 *
 *   <site>/progress/#import=1<base64url(deflate-raw(JSON))>
 *
 * The leading "1" is the link format, so the encoding can change without breaking old links.
 * Chunk 13 reuses this to forward progress from github.io to a custom domain.
 */
import type { ProgressFile } from './types';

export const TRANSFER_PARAM = 'import';
const FORMAT = '1';

async function pipe(bytes: Uint8Array, stream: CompressionStream | DecompressionStream) {
	const out = new Blob([bytes as BlobPart]).stream().pipeThrough(stream);
	return new Uint8Array(await new Response(out).arrayBuffer());
}

function toBase64Url(bytes: Uint8Array): string {
	let bin = '';
	for (let i = 0; i < bytes.length; i += 0x8000)
		bin += String.fromCharCode(...bytes.subarray(i, i + 0x8000));
	return btoa(bin).replace(/\+/g, '-').replace(/\//g, '_').replace(/=+$/, '');
}

function fromBase64Url(s: string): Uint8Array {
	const bin = atob(s.replace(/-/g, '+').replace(/_/g, '/'));
	return Uint8Array.from(bin, (c) => c.charCodeAt(0));
}

/**
 * The hash payload (without `#import=`). Submission history, custom tests and notes are left
 * out to keep links short.
 */
export async function encodeTransfer(file: ProgressFile): Promise<string> {
	const { submissions: _subs, customTests: _custom, notes: _notes, ...slim } = file;
	const json = new TextEncoder().encode(JSON.stringify(slim));
	return FORMAT + toBase64Url(await pipe(json, new CompressionStream('deflate-raw')));
}

export class TransferError extends Error {
	override name = 'TransferError';
}

/** The parsed (still untrusted) file inside a payload. Throws TransferError. */
export async function decodeTransfer(payload: string): Promise<unknown> {
	if (!payload.startsWith(FORMAT) || !/^[A-Za-z0-9_-]+$/.test(payload.slice(1)))
		throw new TransferError("This transfer link isn't complete. Copy the whole link and try again.");
	try {
		const bytes = await pipe(fromBase64Url(payload.slice(1)), new DecompressionStream('deflate-raw'));
		return JSON.parse(new TextDecoder().decode(bytes));
	} catch {
		throw new TransferError("This transfer link is damaged. Copy the whole link and try again.");
	}
}

/** The payload in a location hash like `#import=…`, if there is one. */
export function transferPayload(hash: string): string | null {
	const params = new URLSearchParams(hash.replace(/^#/, ''));
	return params.get(TRANSFER_PARAM);
}
