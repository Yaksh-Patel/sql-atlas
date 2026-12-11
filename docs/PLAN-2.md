# Plan 2: Phase 2 (custom domain, sign-in)

> Moved out of `docs/PLAN.md` on 2026-12-11. **Parked** (see below): don't propose these chunks
> until Yaksh raises them. Design notes: ARCHITECTURE §9 (domain) and §10 (sign-in).

## Chunks (detail them when Yaksh picks Phase 2 up)

**Parked, 2026-12-09 (Yaksh):** "keep custom domain and sign-in aside for quite some long time,
since that requires a lot of thinking from my end." Don't propose chunks 13–15 until he raises
them.

### Chunk 13: Custom domain · `sonnet` · Needs Yaksh (buy domain, DNS)
- Launch was on github.io (decided 2026-12-05), so users will have progress there. Follow
  ARCHITECTURE §9 **option 2**: serve the new domain from Cloudflare Pages / Netlify, keep the
  github.io build as a "we moved" page that forwards progress via `#import=…`, and only then
  announce the new address. Don't set a custom domain on the GitHub Pages repo itself (that
  redirects server-side and strands the data).

### Chunk 14: Sign-in + sync design · `opus` · Needs Yaksh (accounts)
- Choose Supabase vs Firebase, write the schema and RLS policy, sync protocol and conflict rules
  (ARCHITECTURE §10), privacy page draft. Keys outside the repo (`~/.sql-atlas/`) and in CI secrets.

### Chunk 15: Sign-in + sync build · `sonnet`
- `SyncedProgressStore`, sign-in UI (header avatar menu, "sync your progress" prompt after a few
  solves), first-sign-in merge, sign-out, delete account.
