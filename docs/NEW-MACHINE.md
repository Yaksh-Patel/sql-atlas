# Continue on a new machine

1. Install **Node 22 LTS or newer** (the old machine had Node 26) and git. Set your personal git
   identity for this repo if the new machine also has a work identity.
2. `git clone git@github.com:Yaksh-Patel/sql-atlas.git && cd sql-atlas`
3. `npm ci`, then `npm test` (unit tests) and `npm run build:problems` (compile and check the
   problems). Then `npm run dev`.
4. In Claude Code, open the folder and say: *"Read STATUS.md and start the current chunk."*
   `CLAUDE.md` loads automatically and explains the rest.
5. For the theme, the source repos are `Yaksh-Patel/Yaksh-Patel.github.io` and
   `Yaksh-Patel/ml-guide` (see [`docs/DESIGN.md`](DESIGN.md)).
