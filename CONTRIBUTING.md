# Contributing

This repository contains one Elixir package and four npm packages
(`npm/vite`, `npm/svelte`, `npm/doc-shell`, `npm/lint`) in a pnpm workspace.

## Setup

```bash
mix deps.get
pnpm install
pnpm exec playwright install --only-shell chromium
```

Use the Elixir, Erlang and Node versions in `.tool-versions` and the pnpm
version in `package.json`. The Hex package requires Elixir `~> 1.20`.

## The quality gate

One command runs the Elixir and frontend gates. Run it for code changes before
merging:

```bash
mix check
```

The gate compiles with warnings as errors, checks formatting, runs Credo,
Doctor, ExDoc, Dialyzer and dependency audits, and enforces 85% Elixir coverage.
Audit findings in third-party packages are printed as warnings and do not fail
the gate. Set `STRICT_AUDIT=1` to make them fail.

Keep Node and pnpm on `PATH`. The frontend checks cover Biome, TypeScript,
Vitest with 80% coverage, knip, package exports and the production dependency
audit. Chromium checks the report renderer's layout and text contrast at 320 and
1280 CSS pixels. The gate also exercises packaged Hex and HTTP consumers, release
scripts, scope and filename rules, and DocShell offline and story checks.

Run `mix format` for Elixir changes. Review the diff after `pnpm format`,
which enables Biome's unsafe fixes.

Coverage reports for local inspection: `MIX_ENV=test mix coveralls.html` (Elixir)
and `pnpm -r test` (frontend lcov under `npm/*/coverage/`).

## Conventions

Follow [`AGENTS.md`](AGENTS.md) for module documentation, deterministic
generation, optional dependency isolation, code conventions, and package scope.

## Commits & releases

Follow [`RELEASING.md`](RELEASING.md) for commit conventions and the coordinated
Hex/npm workflow, credentials, dry run, and partial-failure recovery. Agents keep
commits local; maintainers perform Git pushes manually.

## Pull requests

1. Branch from `main`.
2. Make the change and validate it as described in `AGENTS.md`.
3. Open a PR that explains why the change is needed and references any issue
   (`Closes #123`).
4. Ordinary PR CI runs the current-runtime lane on Elixir 1.20/OTP 29, omitting
   Dialyzer, the Hex consumer, and package-export checks. The HTTP consumer also
   skips because it depends on package-export checks. Manual or full-matrix
   CI adds compilation and tests on Elixir 1.20/OTP 28 and the complete gate.
   Run the full local gate before merging code changes.
