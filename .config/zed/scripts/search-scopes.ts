#!/usr/bin/env node
/**
 * search-scopes — per-repo project-search scopes for Zed.
 *
 * Resolves the scopes declared in ~/.config/zed/search-scopes/<repo>.json and
 * writes them into ~/.config/zed/keymap.json as `pane::DeploySearch` bindings
 * inside a generated marker block. Zed hot-reloads the keymap, so no restart.
 *
 * Runs on plain Node >= 22.18 (native type stripping); no dependencies.
 *
 *   node ~/.config/zed/scripts/search-scopes.ts install   # rewrite keymap block
 *   node ~/.config/zed/scripts/search-scopes.ts print     # block + stats to stdout
 *   node ~/.config/zed/scripts/search-scopes.ts rg        # equivalent ripgrep args
 *   node ~/.config/zed/scripts/search-scopes.ts list      # configured repos
 */

import { execFileSync } from 'node:child_process';
import { copyFileSync, existsSync, readdirSync, readFileSync, statSync, writeFileSync } from 'node:fs';
import { homedir } from 'node:os';
import { basename, isAbsolute, join, relative, resolve, sep } from 'node:path';

// ---------------------------------------------------------------------------
// Types
// ---------------------------------------------------------------------------

type ClaimsSource = { type: 'claims'; team: string };
type CommandSource = {
  type: 'command';
  command: string;
  /** `dir-globs` (default) turns output lines into `<dir>/**` globs and drops nested dirs; `as-is` keeps lines verbatim. */
  transform?: 'dir-globs' | 'as-is';
};
type Source = ClaimsSource | CommandSource;

type Scope = {
  /** Final key stroke, appended to the repo's keyPrefix. */
  key: string;
  label?: string;
  /** Static include globs. */
  include?: string[] | string;
  /** Static exclude globs. */
  exclude?: string[] | string;
  /** Dynamic glob source; merged with `include`. */
  source?: Source;
  /** How generated dirs are written: `none`, `exact` (lossless fold) or `generalize` (prefix*). */
  compact?: GlobMode;
  query?: string;
  regex?: boolean;
  caseSensitive?: boolean;
  wholeWord?: boolean;
  includeIgnored?: boolean;
};

type RepoConfig = {
  name: string;
  root: string;
  /** e.g. "," → `, s`; ", w" → `, w s`. Defaults to ",". */
  keyPrefix?: string;
  context?: string;
  /** Prefix globs with the worktree folder name (needed when a window has >1 folder). */
  multiRoot?: boolean;
  /** Default glob mode for scopes: `none`, `exact` (default) or `generalize`. */
  compact?: GlobMode;
  scopes: Scope[];
};

type ResolvedScope = {
  binding: string;
  label: string;
  payload: Record<string, unknown>;
  includeCount: number;
  excludeCount: number;
  dirCount: number;
  mode: GlobMode;
};

// ---------------------------------------------------------------------------
// Constants
// ---------------------------------------------------------------------------

const CONFIG_DIR = join(homedir(), '.config', 'zed', 'search-scopes');
const KEYMAP_PATH = join(homedir(), '.config', 'zed', 'keymap.json');
const SELF = join(homedir(), '.config', 'zed', 'scripts', 'search-scopes.ts');
const DEFAULT_CONTEXT =
  'EmptyPane || SharedScreen || vim_operator == none && !VimWaiting && vim_mode != insert';
const CLAIM_FILE = '.claim.json';
const SKIP_DIRS = new Set([
  '.git',
  '.next',
  '.turbo',
  '.yarn',
  '.cache',
  'node_modules',
  'dist',
  'build',
  'coverage',
]);

// ---------------------------------------------------------------------------
// Small helpers
// ---------------------------------------------------------------------------

const expandHome = (p: string): string =>
  p === '~' || p.startsWith(`~${sep}`) ? join(homedir(), p.slice(1)) : p;

const toPosix = (p: string): string => p.split(sep).join('/');

const asList = (value: string[] | string | undefined): string[] => {
  if (!value) return [];
  return Array.isArray(value) ? value : [value];
};

const isAncestor = (parent: string, child: string): boolean => {
  const rel = relative(parent, child);
  return rel === '' || (!rel.startsWith('..') && !isAbsolute(rel));
};

function fail(message: string): never {
  process.stderr.write(`search-scopes: ${message}\n`);
  process.exit(1);
}

const log = (message: string): void => {
  process.stdout.write(`${message}\n`);
};

// ---------------------------------------------------------------------------
// Config discovery
// ---------------------------------------------------------------------------

const configPaths = (): string[] => {
  if (!existsSync(CONFIG_DIR)) return [];
  return readdirSync(CONFIG_DIR)
    .filter((f) => f.endsWith('.json') && !f.startsWith('_'))
    .map((f) => join(CONFIG_DIR, f))
    .filter((p) => statSync(p).isFile());
};

const readJson = <T>(path: string): T => {
  try {
    return JSON.parse(readFileSync(path, 'utf8')) as T;
  } catch (error) {
    return fail(`cannot read ${path}: ${(error as Error).message}`);
  }
};

const readConfig = (path: string): RepoConfig => {
  const parsed = readJson<RepoConfig>(path);
  if (!parsed.name) fail(`${path} is missing "name"`);
  if (!parsed.root) fail(`${path} is missing "root"`);
  if (!Array.isArray(parsed.scopes) || parsed.scopes.length === 0) {
    fail(`${path} has no scopes`);
  }
  return { ...parsed, root: expandHome(parsed.root) };
};

const findConfig = (cwd: string, explicit?: string): { config: RepoConfig; path: string } => {
  if (explicit) {
    const candidates = [
      join(CONFIG_DIR, `${explicit}.json`),
      join(CONFIG_DIR, explicit),
      expandHome(explicit),
    ];
    const hit = candidates.find((p) => existsSync(p));
    if (!hit) fail(`no config found for "${explicit}" in ${CONFIG_DIR}`);
    return { config: readConfig(hit), path: hit };
  }

  const matches = configPaths()
    .map((path) => ({ path, config: readConfig(path) }))
    .filter(({ config }) => isAncestor(config.root, cwd))
    .sort((a, b) => b.config.root.length - a.config.root.length);

  if (matches.length === 0) {
    fail(
      `no config in ${CONFIG_DIR} matches ${cwd}\n` +
        `hint: create one, see ${join(CONFIG_DIR, 'README.md')}`
    );
  }
  return matches[0];
};

// ---------------------------------------------------------------------------
// Claim walking (nearest .claim.json wins, same rule as toolbox get-owners)
// ---------------------------------------------------------------------------

type ClaimDir = { dir: string; rel: string; team: string };

const walkClaims = (root: string): ClaimDir[] => {
  const claims: ClaimDir[] = [];

  const visit = (dir: string): void => {
    let entries;
    try {
      entries = readdirSync(dir, { withFileTypes: true });
    } catch {
      return;
    }

    const claim = entries.find((e) => e.isFile() && e.name === CLAIM_FILE);
    if (claim) {
      try {
        const { team } = JSON.parse(readFileSync(join(dir, CLAIM_FILE), 'utf8')) as {
          team?: string;
        };
        if (team) claims.push({ dir, rel: toPosix(relative(root, dir)) || '.', team });
      } catch {
        process.stderr.write(`search-scopes: skipping unreadable ${join(dir, CLAIM_FILE)}\n`);
      }
    }

    for (const entry of entries) {
      if (!entry.isDirectory() || SKIP_DIRS.has(entry.name)) continue;
      visit(join(dir, entry.name));
    }
  };

  visit(root);
  return claims;
};

const dropNested = (dirs: string[]): string[] => {
  const sorted = [...dirs].sort();
  return sorted.filter((dir) => !sorted.some((other) => other !== dir && dir.startsWith(other + sep)));
};

/**
 * Path segments are glob literals, so `[partner]`, `{id}` or `a,b` would be read as
 * pattern syntax by globset. Escape them; Zed's filter splitter honours `\` too.
 */
const escapeSegment = (segment: string): string => segment.replace(/[\\*?[\]{},]/g, '\\$&');

const relativeSegments = (root: string, dir: string): string[] =>
  toPosix(relative(root, dir)).split('/').filter(Boolean);

type GlobMode = 'none' | 'exact' | 'generalize';

/** Group dirs by parent, returns [escaped parent, [escaped-name-without-escaping ...]] */
const groupByParent = (root: string, dirs: string[]): Map<string, string[]> => {
  const groups = new Map<string, string[]>();
  for (const dir of dropNested(dirs)) {
    const segments = relativeSegments(root, dir);
    if (segments.length === 0) continue;
    const name = segments[segments.length - 1];
    const parent = segments.slice(0, -1).map(escapeSegment).join('/');
    const bucket = groups.get(parent) ?? [];
    bucket.push(name);
    groups.set(parent, bucket);
  }
  return groups;
};

const longestCommonPrefix = (a: string, b: string): string => {
  let i = 0;
  while (i < a.length && i < b.length && a[i] === b[i]) i += 1;
  return a.slice(0, i);
};

/** globset rejects nested alternates and empty ones, so fold a sibling list once only. */
const braceGroup = (head: string, names: string[]): string[] => {
  if (names.length === 1) return [`${head}${escapeSegment(names[0])}/**`];

  const prefix = names.reduce(longestCommonPrefix);
  const identical = names.filter((name) => name === prefix);
  const rest = names.filter((name) => name !== prefix);
  const patterns: string[] = [];

  if (identical.length > 0) patterns.push(`${head}${escapeSegment(prefix)}/**`);
  if (rest.length === 1) {
    patterns.push(`${head}${escapeSegment(rest[0])}/**`);
  } else if (rest.length > 1) {
    const inner = rest.reduce(longestCommonPrefix);
    const alternates = rest.map((name) => escapeSegment(name.slice(inner.length)));
    patterns.push(`${head}${escapeSegment(inner)}{${alternates.join(',')}}/**`);
  }
  return patterns;
};

const dirGlobsPlain = (root: string, dirs: string[]): string[] =>
  dropNested(dirs).map((dir) => {
    const segments = relativeSegments(root, dir);
    return segments.length === 0 ? '**' : `${segments.map(escapeSegment).join('/')}/**`;
  });

/** Lossless: `<parent>/{sibling-a,sibling-b}/**` — same coverage, far fewer characters. */
const dirGlobsExact = (root: string, dirs: string[]): string[] => {
  const patterns: string[] = [];
  for (const [parent, names] of groupByParent(root, dirs)) {
    const head = parent ? `${parent}/` : '';
    const buckets: string[][] = [];
    for (const name of [...names].sort()) {
      const bucket = buckets.find((b) => longestCommonPrefix(b[0], name).length >= 3);
      if (bucket) bucket.push(name);
      else buckets.push([name]);
    }
    for (const bucket of buckets) patterns.push(...braceGroup(head, bucket));
  }
  return patterns;
};

/** Generalising: `sub-brand-*` instead of 15 exact siblings. Survives folder churn. */
const dirGlobsGeneralize = (root: string, dirs: string[]): string[] => {
  const patterns: string[] = [];
  for (const [parent, names] of groupByParent(root, dirs)) {
    const head = parent ? `${parent}/` : '';
    const remaining = [...names].sort();
    const parts: string[] = [];

    while (remaining.length > 0) {
      const name = remaining.shift() as string;
      const siblings = remaining.filter((other) => longestCommonPrefix(name, other).length >= 3);
      if (siblings.length === 0) {
        parts.push(escapeSegment(name));
        continue;
      }
      const prefix = [name, ...siblings].reduce(longestCommonPrefix);
      if (prefix.length < 3) {
        parts.push(escapeSegment(name));
        continue;
      }
      parts.push(`${escapeSegment(prefix)}*`);
      for (const sibling of siblings) remaining.splice(remaining.indexOf(sibling), 1);
    }

    patterns.push(parts.length === 1 ? `${head}${parts[0]}/**` : `${head}{${parts.join(',')}}/**`);
  }
  return patterns;
};

const dirGlobs = (root: string, dirs: string[], mode: GlobMode): string[] => {
  if (mode === 'none') return dirGlobsPlain(root, dirs);
  if (mode === 'generalize') return dirGlobsGeneralize(root, dirs);
  return dirGlobsExact(root, dirs);
};

/** Matches our own generated subset (`{a,b}`, `*`, `**`, escaped literals) against a path. */
const globToRegExp = (glob: string): RegExp => {
  const convert = (input: string): string => {
    let source = '';
    for (let i = 0; i < input.length; i += 1) {
      const char = input[i];
      if (char === '\\') {
        i += 1;
        source += (input[i] ?? '').replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
      } else if (char === '*') {
        source += '.*';
        if (input[i + 1] === '*') i += 1;
      } else if (char === '{') {
        let depth = 1;
        let end = i + 1;
        while (end < input.length && depth > 0) {
          if (input[end] === '{') depth += 1;
          else if (input[end] === '}') depth -= 1;
          end += 1;
        }
        const body = input.slice(i + 1, end - 1);
        const options: string[] = [];
        let current = '';
        let nested = 0;
        for (let k = 0; k < body.length; k += 1) {
          const c = body[k];
          if (c === '\\') {
            current += c + (body[k + 1] ?? '');
            k += 1;
          } else if (c === '{') {
            nested += 1;
            current += c;
          } else if (c === '}') {
            nested -= 1;
            current += c;
          } else if (c === ',' && nested === 0) {
            options.push(current);
            current = '';
          } else {
            current += c;
          }
        }
        options.push(current);
        source += `(?:${options.map(convert).join('|')})`;
        i = end - 1;
      } else if ('.+?^$()|[]'.includes(char)) {
        source += `\\${char}`;
      } else {
        source += char;
      }
    }
    return source;
  };
  return new RegExp(`^${convert(glob)}$`);
};

// ---------------------------------------------------------------------------
// Source resolution
// ---------------------------------------------------------------------------

const resolveClaims = (
  root: string,
  team: string,
  claims: ClaimDir[]
): { dirs: string[]; excludeDirs: string[]; warnings: string[] } => {
  const owned = claims.filter((c) => c.team === team);
  if (owned.length === 0) fail(`no .claim.json in ${root} is owned by "${team}"`);

  const ownedDirs = owned.map((c) => c.dir);

  // Anything claimed by another team inside our scope has to be excluded again.
  const foreign = claims.filter(
    (c) => c.team !== team && ownedDirs.some((dir) => c.dir.startsWith(dir + sep))
  );

  const warnings: string[] = [];
  const excludeDirs: string[] = [];
  for (const dir of dropNested(foreign.map((c) => c.dir))) {
    const containsOwned = ownedDirs.some((d) => d.startsWith(dir + sep));
    if (containsOwned) {
      warnings.push(
        `cannot honour nested claim ${toPosix(relative(root, dir))}: it contains squad-owned files and Zed's exclude matcher would win`
      );
    } else {
      excludeDirs.push(dir);
    }
  }

  return { dirs: ownedDirs, excludeDirs, warnings };
};

const resolveCommand = (
  root: string,
  source: CommandSource
): { dirs: string[]; literals: string[]; warnings: string[] } => {
  const output = (() => {
    try {
      return execFileSync('/bin/sh', ['-c', source.command], { cwd: root, encoding: 'utf8' });
    } catch (error) {
      return fail(`source command failed: ${(error as Error).message}`);
    }
  })();

  const lines = output
    .split('\n')
    .map((line) => line.trim())
    .filter(Boolean);

  if (lines.length === 0) fail(`source command produced no output: ${source.command}`);

  if ((source.transform ?? 'dir-globs') === 'as-is') {
    return { dirs: [], literals: lines, warnings: [] };
  }

  return { dirs: lines.map((line) => resolve(root, line)), literals: [], warnings: [] };
};

// ---------------------------------------------------------------------------
// Scope -> DeploySearch payload
// ---------------------------------------------------------------------------

const resolveScopes = (config: RepoConfig, claims?: ClaimDir[]): ResolvedScope[] => {
  const prefixStrokes = (config.keyPrefix ?? ',').trim().split(/\s+/).filter(Boolean);
  const multiRootPrefix = config.multiRoot ? `${basename(config.root)}/` : '';
  const withRoot = (glob: string): string => (multiRootPrefix ? `${multiRootPrefix}${glob}` : glob);

  return config.scopes.map((scope) => {
    if (!scope.key) fail(`scope without "key" in ${config.name}`);

    const literalInclude: string[] = asList(scope.include);
    const literalExclude: string[] = asList(scope.exclude);
    const includeDirs: string[] = [];
    const excludeDirs: string[] = [];
    const warnings: string[] = [];
    const mode: GlobMode = scope.compact ?? config.compact ?? 'exact';

    let allClaims: ClaimDir[] = claims ?? [];
    if (scope.source?.type === 'claims') {
      allClaims = claims ?? walkClaims(config.root);
      const resolved = resolveClaims(config.root, scope.source.team, allClaims);
      includeDirs.push(...resolved.dirs);
      excludeDirs.push(...resolved.excludeDirs);
      warnings.push(...resolved.warnings);
    } else if (scope.source?.type === 'command') {
      const resolved = resolveCommand(config.root, scope.source);
      includeDirs.push(...resolved.dirs);
      literalInclude.push(...resolved.literals);
      warnings.push(...resolved.warnings);
    }

    const include = [...literalInclude, ...dirGlobs(config.root, includeDirs, mode)];
    const exclude = [...literalExclude, ...dirGlobs(config.root, excludeDirs, mode)];

    if (include.length === 0) fail(`scope "${config.name}/${scope.key}" resolved to no include globs`);

    // Generalising trades exactness for stability; say what it lets in.
    if (mode === 'generalize' && scope.source?.type === 'claims') {
      const team = scope.source.team;
      const matchers = include.map(globToRegExp);
      const excludeMatchers = exclude.map(globToRegExp);
      const foreign = allClaims
        .filter((claim) => claim.team !== team && claim.rel !== '.')
        .filter((claim) => matchers.some((matcher) => matcher.test(`${claim.rel}/probe`)))
        .filter((claim) => !excludeMatchers.some((matcher) => matcher.test(`${claim.rel}/probe`)))
        .map((claim) => `${claim.rel} (${claim.team})`);
      if (foreign.length > 0) {
        const shown = foreign.slice(0, 4).join(', ');
        const more = foreign.length > 4 ? ` +${foreign.length - 4} more` : '';
        warnings.push(`generalize also pulls in ${foreign.length} foreign dir(s): ${shown}${more}`);
      }
    }

    for (const warning of warnings) log(`  ! ${warning}`);

    const payload: Record<string, unknown> = {};
    if (include.length > 0) payload.included_files = include.map(withRoot).join(', ');
    if (exclude.length > 0) payload.excluded_files = exclude.map(withRoot).join(', ');
    if (scope.query !== undefined) payload.query = scope.query;
    if (scope.regex !== undefined) payload.regex = scope.regex;
    if (scope.caseSensitive !== undefined) payload.case_sensitive = scope.caseSensitive;
    if (scope.wholeWord !== undefined) payload.whole_word = scope.wholeWord;
    if (scope.includeIgnored !== undefined) payload.include_ignored = scope.includeIgnored;

    return {
      binding: [...prefixStrokes, scope.key].join(' '),
      label: scope.label ?? scope.key,
      payload,
      includeCount: include.length,
      excludeCount: exclude.length,
      dirCount: includeDirs.length,
      mode,
    };
  });
};

// ---------------------------------------------------------------------------
// Keymap block
// ---------------------------------------------------------------------------

const startMarker = (name: string): string => `// >>> search-scopes: ${name}`;
const endMarker = (name: string): string => `// <<< search-scopes: ${name}`;

const buildBlock = (config: RepoConfig, scopes: ResolvedScope[]): string => {
  const bindings = scopes
    .map((scope) => `      ${JSON.stringify(scope.binding)}: ["pane::DeploySearch", ${JSON.stringify(scope.payload)}],`)
    .join('\n');

  return [
    `  ${startMarker(config.name)} (generated by ${SELF} — do not edit by hand)`,
    '  {',
    `    "context": ${JSON.stringify(config.context ?? DEFAULT_CONTEXT)},`,
    '    "bindings": {',
    bindings,
    '    }',
    '  },',
    `  ${endMarker(config.name)}`,
  ].join('\n');
};

/** Minimal JSONC -> JSON so we never leave the keymap unparseable. */
const jsoncToJson = (text: string): string => {
  let out = '';
  let inString = false;
  let inLineComment = false;
  let inBlockComment = false;

  for (let i = 0; i < text.length; i += 1) {
    const char = text[i];
    const next = text[i + 1];

    if (inLineComment) {
      if (char === '\n') {
        inLineComment = false;
        out += char;
      }
      continue;
    }
    if (inBlockComment) {
      if (char === '*' && next === '/') {
        inBlockComment = false;
        i += 1;
      }
      continue;
    }
    if (inString) {
      out += char;
      if (char === '\\') {
        out += next;
        i += 1;
      } else if (char === '"') {
        inString = false;
      }
      continue;
    }
    if (char === '"') {
      inString = true;
      out += char;
      continue;
    }
    if (char === '/' && next === '/') {
      inLineComment = true;
      i += 1;
      continue;
    }
    if (char === '/' && next === '*') {
      inBlockComment = true;
      i += 1;
      continue;
    }
    out += char;
  }

  return out.replace(/,(\s*[}\]])/g, '$1');
};

const install = (config: RepoConfig, scopes: ResolvedScope[]): void => {
  if (!existsSync(KEYMAP_PATH)) fail(`no keymap at ${KEYMAP_PATH}`);

  const original = readFileSync(KEYMAP_PATH, 'utf8');
  const block = buildBlock(config, scopes);

  let updated: string;
  const startIdx = original.indexOf(startMarker(config.name));
  if (startIdx !== -1) {
    const endIdx = original.indexOf(endMarker(config.name), startIdx);
    if (endIdx === -1) fail(`found "${startMarker(config.name)}" without its end marker in ${KEYMAP_PATH}`);
    const lineStart = original.lastIndexOf('\n', startIdx) + 1;
    const endOfLine = original.indexOf('\n', endIdx);
    updated =
      original.slice(0, lineStart) + block + original.slice(endOfLine === -1 ? original.length : endOfLine);
  } else {
    const tail = /\n\]\s*$/.exec(original);
    if (!tail) fail(`cannot find the closing "]" of ${KEYMAP_PATH}`);
    const head = original.slice(0, tail.index).trimEnd();
    const needsComma = !/[,{[]$/.test(head);
    updated = `${head}${needsComma ? ',' : ''}\n\n${block}\n${original.slice(tail.index)}`;
  }

  try {
    JSON.parse(jsoncToJson(updated));
  } catch (error) {
    fail(`refusing to write: result would not parse (${(error as Error).message})`);
  }

  const backupPath = `${KEYMAP_PATH}.bak`;
  copyFileSync(KEYMAP_PATH, backupPath);
  writeFileSync(KEYMAP_PATH, updated);

  const bytes = Buffer.byteLength(block, 'utf8');
  log(
    `installed ${scopes.length} scope(s) for "${config.name}" into ${KEYMAP_PATH} ` +
      `(${(bytes / 1024).toFixed(1)} KB block, backup: ${backupPath})`
  );
};

// ---------------------------------------------------------------------------
// Commands
// ---------------------------------------------------------------------------

const print = (config: RepoConfig, scopes: ResolvedScope[]): void => {
  const block = buildBlock(config, scopes);
  log(block);
  log('');
  log(`repo:     ${config.name} (${config.root})`);
  for (const scope of scopes) {
    const kb = (Buffer.byteLength(JSON.stringify(scope.payload), 'utf8') / 1024).toFixed(1);
    log(
      `  ${scope.binding.padEnd(8)} ${scope.label.padEnd(40)} ${scope.mode.padEnd(11)} ` +
        `${String(scope.dirCount).padStart(3)} dirs -> ` +
        `${String(scope.includeCount).padStart(3)} include, ${String(scope.excludeCount).padStart(2)} exclude, ${kb} KB`
    );
  }
};

const rg = (config: RepoConfig, scopes: ResolvedScope[]): void => {
  for (const scope of scopes) {
    const include = String(scope.payload.included_files ?? '')
      .split(', ')
      .map((glob) => `-g '${glob}'`);
    const exclude = String(scope.payload.excluded_files ?? '')
      .split(', ')
      .filter(Boolean)
      .map((glob) => `-g '!${glob}'`);
    log(`# ${config.name}/${scope.binding} — ${scope.label}`);
    log(['rg', ...include, ...exclude].join(' '));
    log('');
  }
};

const list = (): void => {
  const all = configPaths().map((path) => readConfig(path));
  if (all.length === 0) {
    log(`no configs in ${CONFIG_DIR}`);
    return;
  }
  for (const config of all) {
    log(
      `${config.name.padEnd(16)} ${config.root.padEnd(48)} ` +
        `prefix ${JSON.stringify(config.keyPrefix ?? ',')}  ${config.scopes.length} scope(s)`
    );
  }
};

const usage = (): void => {
  log(`usage: node ${SELF} <install|print|rg|list> [--config <name|path>] [--root <dir>]`);
  log('');
  log('  install   rewrite this repo\'s marker block inside ~/.config/zed/keymap.json');
  log('  print     print the generated block plus per-scope stats');
  log("  rg        print the equivalent ripgrep args (terminal search parity)");
  log('  list      list configured repos');
  log('');
  log(`configs live in ${CONFIG_DIR}`);
};

const main = (): void => {
  const argv = process.argv.slice(2);
  const command = argv.find((arg) => !arg.startsWith('--')) ?? 'help';
  const flag = (name: string): string | undefined => {
    const index = argv.indexOf(`--${name}`);
    return index === -1 ? undefined : argv[index + 1];
  };

  if (command === 'help' || command === '--help') {
    usage();
    return;
  }
  if (command === 'list') {
    list();
    return;
  }

  const cwd = resolve(flag('root') ?? process.cwd());
  const { config } = findConfig(cwd, flag('config'));
  const scopes = resolveScopes(config, walkClaims(config.root));

  if (command === 'install') install(config, scopes);
  else if (command === 'print') print(config, scopes);
  else if (command === 'rg') rg(config, scopes);
  else fail(`unknown command "${command}" (try: install, print, rg, list, help)`);
};

main();
