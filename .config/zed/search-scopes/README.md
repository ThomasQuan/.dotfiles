# search-scopes

Per-repo project-search scopes for Zed.

Each JSON file in this folder is one repo. `scripts/search-scopes.ts` resolves a
config into `pane::DeploySearch` keybindings and rewrites only its own marker
block inside `~/.config/zed/keymap.json`:

```jsonc
// >>> search-scopes: web (generated … do not edit by hand)
{ "context": "…", "bindings": { ", s": ["pane::DeploySearch", { "included_files": "…" }] } },
// <<< search-scopes: web
```

Zed hot-reloads the keymap, so no restart. Files starting with `_` are ignored
by the loader (use them as templates).

## Usage

Run from anywhere inside the repo (the config is matched by `root`):

```sh
node ~/.config/zed/scripts/search-scopes.ts install   # write the keymap block
node ~/.config/zed/scripts/search-scopes.ts print     # block + per-scope stats
node ~/.config/zed/scripts/search-scopes.ts rg        # equivalent ripgrep args
node ~/.config/zed/scripts/search-scopes.ts list      # configured repos
node ~/.config/zed/scripts/search-scopes.ts install --config web --root ~/Projects/web
```

In Zed: `, r s` runs the `search scopes: refresh` task (same as `install`), so
scope drift is one keypress. A backup of the previous keymap is written to
`~/.config/zed/keymap.json.bak` on every install.

## Config schema

```jsonc
{
  "name": "web",              // marker block id + `--config` name
  "root": "~/Projects/web",    // discovery root; `~` is expanded
  "keyPrefix": ",",            // "," -> `, s`; ", w" -> `, w s` (default ",")
  "context": "…",              // optional keymap context override
  "multiRoot": false,          // true when a window holds >1 folder: prefixes
                               // globs with the folder name, which Zed requires
                               // for include/exclude matching in that case
  "compact": "exact",          // default glob mode for all scopes
  "scopes": []
}
```

Each scope:

| field | meaning |
|---|---|
| `key` | last stroke, appended to `keyPrefix` |
| `label` | shown by `print` |
| `include` / `exclude` | static globs (string or array) |
| `source` | dynamic globs, see below |
| `compact` | `none` \| `exact` \| `generalize`, see below (default `exact`) |
| `query` | pre-fill the search box (e.g. `"TODO"`); omitted = keep current text |
| `regex`, `caseSensitive`, `wholeWord`, `includeIgnored` | forwarded to `DeploySearch` |

### Glob modes (`compact`)

Zed filters are globs (`globset`), **not regex**. Supported: `*`, `**`, `?`,
`[abc]`, `{a,b}` alternation. Rejected: **nested** alternates
(`a{b{c,d}}`), **empty** alternates (`sub-brand{,-cart}`) — an invalid filter
makes Zed fall back to "match everything", so the generator never emits those.
Path segments are escaped (`[partner]` -> `\[partner\]`, otherwise a dynamic
route would be parsed as a character class).

| mode | output for the external-stores scope | notes |
|---|---|---|
| `none` | 70 globs, 4.2 KB | exact, one glob per claimed dir |
| `exact` (default) | ~43 globs, 2.8 KB | lossless sibling folding: `app/libs/{a,b}/**` |
| `generalize` | 29 globs, 2.1 KB | `app/features/{delivery-*,...}/**`; survives new/removed folders |
| hand-written | e.g. `app/libs/sub-brand*/**` | put it in `include` directly; no grouping applied |

`generalize` trades exactness for stability and the tool tells you what it lets
in, e.g.:

```
! generalize also pulls in 5 foreign dir(s): app/features/delivery-check-in-feature (customer-orders), …
```

Switch a single scope with `"compact": "none"` / `"exact"`, or the whole repo
with a top-level `"compact"`.

### Sources

- `{ "type": "claims", "team": "<team-id>" }` — walks `.claim.json` files under
  `root`, resolves the nearest-ancestor team (same rule as `toolbox get-owners`),
  keeps the dirs owned by `team`, drops dirs nested inside another owned dir, and
  adds an `exclude` for any foreign claim nested inside the scope. Works in any
  repo that uses claim files.
- `{ "type": "command", "command": "…", "transform": "dir-globs" }` — runs a
  shell command in `root` and turns each output line into `dir/**` (deduped,
  nested dirs dropped). `"transform": "as-is"` uses the lines as literal globs.
  This is the generic escape hatch for repos without claim files.

Any scope that resolves to zero include globs aborts the whole install.

## Adding a repo

1. Copy `web.json` to `<repo>.json`, set `name`, `root`, and a `keyPrefix` that
   does not collide with another config (e.g. `", w"`).
2. Define scopes — static globs or a `source`.
3. `cd <repo> && node ~/.config/zed/scripts/search-scopes.ts install`.

Blocks for different repos coexist in the keymap, so you can keep several
repos scoped at once as long as prefixes differ.

## Notes / limits

- Zed has no bindable action for project search's "Only Search Open Files"
  toggle (click-only icon, v1.28.1), so it cannot be part of a scope.
- Scope text is not persisted by Zed across restarts; the bindings are the
  durable thing.
- Check real coverage with ripgrep, which resolves the same glob shapes:
  `node … rg | grep '^rg ' | while read -r l; do eval "$l --files" | wc -l; done`.
