# Phoenix Assets

> A supervised SvelteKit toolchain and typed frontend contracts for Phoenix.

[![Hex.pm](https://img.shields.io/hexpm/v/phoenix_assets.svg)](https://hex.pm/packages/phoenix_assets)
[![Docs](https://img.shields.io/badge/docs-hexdocs-blue.svg)](https://hexdocs.pm/phoenix_assets)
[![CI](https://github.com/ghostshift-assembly/phoenix-assets/actions/workflows/ci.yml/badge.svg)](https://github.com/ghostshift-assembly/phoenix-assets/actions/workflows/ci.yml)
[![License](https://img.shields.io/github/license/ghostshift-assembly/phoenix-assets.svg)](https://github.com/ghostshift-assembly/phoenix-assets/blob/main/LICENSE)

Phoenix applications with a JavaScript frontend have two build systems and one
shared contract. Without a clear owner, route types get copied by hand,
Storybook drifts from Vite, and frontend process failures disappear outside the
BEAM.

`phoenix_assets` gives that boundary one owner. It supervises Vite and Storybook
under OTP, generates TypeScript from Phoenix and Ash metadata, and records the
result in an asset graph that can be checked before deployment. The default
`PhoenixAssets.Presets.Svelte` covers Vite, SvelteKit, Tailwind v4, Storybook,
ElectricSQL, PubSub, localization, commands, sessions, and Ash types.

Phoenix owns application behavior and authorization; the frontend consumes
host-declared contracts. Generation validates declarations and their route wiring.
It does not prove that a controller actually returns the declared payload; hosts
need runtime contract tests for that. Queries, policies and the sync backend
remain host-owned.

Sharing code across applications is not enough to place a feature here. Asset
build/generation/supervision belongs here. The existing reporting and DocShell
renderers are bounded adapters for upstream contracts; their presence does not
make this a general UI or application-feature library. Runtime observation,
browser pairing, source-edit workflows, business measurement and product layout
belong to their host or dedicated contract/provider owners.

DocShell completion is coordinated with the upstream `doc_shell` package.
The [renderer tracker](https://github.com/ghostshift-assembly/phoenix-assets/blob/main/docs/plans/doc-shell-renderers.md#coordinated-completion)
records presentation controls, page metadata, publication-pair adoption,
portable-artifact rendering and qualification work. Inert settings now drive
locale/release links, brand/footer data, shell/search and nested control labels,
and SEO metadata. Passive artifact documents and diagnostic previews consume
verified receipts, original SVG/PNG bytes and complete fallback content; the
native path requires the current upstream receipt API.
DocShell owns the shared contracts and validation. The tracker maps them to
automated regressions, browser checks and extracted package consumers.
Producer algorithms, native applications and deployment policy stay with their
consumers. Phoenix Assets 3.0 consumes the DocShell 2.0 contracts.

## What it provides

- Routes, Ash resources, Electric shapes, commands, session data, PubSub topics,
  and gettext locales generate into `$phoenix/*` TypeScript modules.
  `mix phoenix_assets.gen --check` catches stale checked-in output.
- Shape contracts describe sync reads. HTTP command contracts describe request bodies,
  success values, and endpoint error codes. The session contract carries the
  authenticated context expected by the frontend.
- Routes, pages, stories, shapes, commands, topics, and locales share one
  validated graph. Applications can read it from `graph.json` or an embedded
  module.
- Vite and Storybook run as OTP children. MuonTrap stops the OS process when the
  BEAM exits; Linux cgroups stop the process tree, while macOS stops the immediate
  child. Their status, logs, and restart behavior remain visible to the host.
- Generators produce identical bytes for identical inputs. If nothing changed,
  regeneration writes nothing and triggers no HMR.
- `mix phoenix_assets.doctor --production` checks the manifest, package manager,
  generated contracts, and integration requirements.
- Long-running work emits `:telemetry` spans below `[:phoenix_assets, ...]`,
  including `:generated`, `:manifest`, `:dev_server`, and `:doctor`.

## How it fits together

`PhoenixAssets.child_specs/0` always adds the manifest server. In development it
also adds a supervisor for Vite, Storybook, and the generated-file watcher.
Storybook reads the same Vite configuration as the application.

Tailwind v4 runs inside Vite through the official `@tailwindcss/vite` plugin.
The host owns `src/app.css` and its `@theme`; no JavaScript config is required. The
installer scaffolds the Vite plugin import; the integration records its config
in the graph and contributes a doctor check for the CSS entry.
`@phoenix-assets/lint` flags arbitrary values such as
`w-[180px]` when the host design system provides a named equivalent such as
`w-45`. Its Svelte CLI accepts the standard module and instance script
composition. A host can opt into a single-script policy with glob exceptions.

The frontend imports generated contracts through `$phoenix/*` virtual modules.
When Elixir regenerates a contract, the Vite plugin invalidates the affected
modules and reloads them through HMR.

## Packages

One Elixir package ships the runtime, the (internal) plugin engine, and the
built-in Svelte stack. Four npm packages provide the Vite plugin, the Svelte
runtime helpers, the documentation shell, and shared frontend lint tooling.

| Package | Path | What it is |
|---------|------|------------|
| `phoenix_assets` | `lib/` | Runtime, contract generators, dev supervision, manifest, graph, doctor, and the built-in SvelteKit, Tailwind, Storybook, ElectricSQL, command, session, PubSub, localization, Ash type, and typespec integrations. |
| `@phoenix-assets/vite` | `npm/vite/` | Vite plugin, `$phoenix/*` virtual modules, dev/HMR bridge, graph emitter. |
| `@phoenix-assets/svelte` | `npm/svelte/` | Typed Electric / PubSub / localization helpers plus the closed portable-report decoder, accessible tables, and shared LayerChart 2 components. |
| `@phoenix-assets/doc-shell` | `npm/doc-shell/` | Svelte documentation UI for `doc-shell/v2`, legacy `doc-shell/v1`, and `doc-shell-site/v1`. |
| `@phoenix-assets/lint` | `npm/lint/` | Shared Biome base config, Svelte parser/policy linter, and Tailwind v4 arbitrary-value linter for host apps. |

## Requirements

- Elixir 1.20+, Phoenix 1.8.17+, and Plug 1.20.4+.
- The optional LiveView integration requires 1.1.34 or later in the 1.1 series,
  or 1.2.14 or later in the 1.x series. The optional Ash integration requires
  Ash 3.40.0 or later in the 3.x series.
- Development supervision uses MuonTrap and requires macOS, Linux, or WSL2.
  Linux cgroups stop the whole process tree; macOS stops the immediate child.
  Production
  manifest serving and contract generation are platform-independent.

## Usage

The Elixir package is published on Hex. Its four frontend packages are
published on npm and run in the author's Phoenix applications.

The full Svelte stack is the default, so no preset module is required.

### Install

```elixir
# mix.exs
{:phoenix_assets, "~> 3.0.1"}
```

```bash
cd assets && pnpm add -D --save-exact @phoenix-assets/vite@3.0.1 @phoenix-assets/svelte@3.0.1 @phoenix-assets/lint@3.0.1
```

### PostgreSQL 18 and Electric

The current frontend requires `@electric-sql/client` ^1.5.27,
`@tanstack/electric-db-collection` ^0.6.3 and `@tanstack/svelte-db` ^0.5.12.
Install the TanStack peers when using `/collection`. Workspace tests exercise
the locked clients with a controlled transport; hosts qualify their actual backend
separately.

Your application owns the sync backend. For the previously qualified PostgreSQL 18.6 /
Electric 1.8.1 embedded stack, declare these host dependencies:

```elixir
{:phoenix_sync,
 github: "futhr/phoenix_sync",
 ref: "330f0602009b7b8aca7e3140b492b5408ee276ec"},
{:electric, "~> 1.8.1", override: true}
```

Hosts using an external Electric server can omit the embedded Electric
dependency and connect to the qualified external server. The Phoenix Assets Hex package does not constrain either
backend dependency. Keep Phoenix.Sync's sandbox adapter in tests that use
embedded sync, and configure PostgreSQL logical replication for the server.

### Configure & supervise

```elixir
# config/config.exs
config :phoenix_assets,
  otp_app: :my_app,
  endpoint: MyAppWeb.Endpoint,
  router: MyAppWeb.Router

config :phoenix_assets, :stack,
  shapes: MyApp.Assets.ElectricShapes,
  commands: MyApp.Assets.Commands,
  session: MyApp.Assets.Session,
  topics: MyApp.Assets.PubSubTopics,
  types: MyApp.Assets.Types

# config/dev.exs: supervise Vite, Storybook, and the generated-file watcher
config :phoenix_assets, :dev, enabled: true
```

Add the runtime to your supervision tree. `child_specs/0` always returns the
manifest server and adds the dev supervisor in development:

```elixir
children = [...] ++ PhoenixAssets.child_specs()
```

`:otp_app` is the only required option; the full reference is `PhoenixAssets.Config`.
Sub-configs: `:dev`, `:build` (`vite_manifest`, `asset_graph`, `asset_url`,
`budgets`, `allow_source_maps`), `:env` (`expose:`), `:dev_intelligence`
(`tidewave:`), and `:stack`. `serve_mode` defaults to `:spa`, an adapter-static
SvelteKit build. Production diagnostics check the `spa_fallback` filename in
`static_root`. The default is `index.html`. Set `spa_fallback` to match your
adapter-static configuration when your build uses a different filename. Set `:ssr` to
render HTML from the Vite manifest through `PhoenixAssets.Components`.

The HTTP profile was introduced in 2.0.0. HTTP/Channels-only applications can
select the non-Electric preset:

```elixir
config :phoenix_assets, preset: PhoenixAssets.Presets.SvelteHttp, serve_mode: :spa
```

Use `@phoenix-assets/svelte/core` for commands/locales/events and `/socket` for
Phoenix sockets. Electric and TanStack peers are optional; the legacy root
runtime barrel still imports Electric helpers. The optional DocShell integration
requires the released `doc_shell ~> 2.0` package and LiveView. Neither profile
changes host authorization.

Tuning an integration uses configuration:

```elixir
config :phoenix_assets, :dev, storybook: [enabled: false]   # run Storybook on demand
config :phoenix_assets, :stack, locales: ["sv", "en"], default_locale: "sv"
```

Run Storybook on demand with `pnpm exec storybook dev -p 6006` from `assets/`.

Configure the generated-contract alias with SvelteKit so the separate type
check resolves the same modules as Vite. SvelteKit 3 reads Vite plugin options;
recent 2.x versions support them too:

```ts
// assets/vite.config.ts
sveltekit({ alias: { $phoenix: "src/lib/generated" } })
```

Legacy 2.x hosts may retain `kit.alias` in `svelte.config.js`. SvelteKit 3
requires its matching adapters, Node 22.17+, Svelte 5.57.1+, TypeScript 6 and
Vite 8.0.12+; follow the [upstream migration guide](https://svelte.dev/docs/kit/migrating-to-sveltekit-3).

### Declare & generate contracts

Declare the metadata the frontend needs. Ash queries, policies, tenancy, and
other application behavior stay in the host:

```elixir
defmodule MyApp.Assets.ElectricShapes do
  use PhoenixAssets.Electric.Shapes
  shape :articles, route: "/shapes/articles", type: "Article"
end

defmodule MyApp.Assets.PubSubTopics do
  use PhoenixAssets.PubSub.Topics
  topic :room, pattern: "room:{id}", events: [message: "Message"]
end

defmodule MyApp.Assets.Types do
  use PhoenixAssets.Types.Schema
  type "Article", resource: MyApp.Blog.Article, only: :public
end
```

```bash
mix phoenix_assets.gen          # write assets/src/lib/generated/*
mix phoenix_assets.gen --check  # CI drift gate; fails when the checked-in output is stale
```

Import the typed output through `$phoenix/*` virtual modules. Sensitive and
non-public Ash fields are excluded from generated types unless the host exposes
them explicitly. Page routes remain owned by SvelteKit:

```ts
import { routes } from "$phoenix/routes"
import type { Article } from "$phoenix/types"
import { shapes } from "$phoenix/electric"
```

Portable report consumers import only the shared reporting boundary. It accepts
the bounded renderer-neutral contract, rejects unknown or renderer-specific
configuration, validates kind-specific channels and every field reference, and
always preserves a semantic table representation. String and object callers are
held to the same finite, acyclic JSON-only byte and nesting limits:

```svelte
<script lang="ts">
  import { decodeReportEnvelope, PortableReport } from "@phoenix-assets/svelte/reporting"

  let { payload } = $props()
  const envelope = decodeReportEnvelope(payload)
</script>

<PortableReport {envelope} />
```

Current source declares `layerchart@2.9.1` as an optional peer. Reporting consumers
install it explicitly; `/core` does not import reporting. The extracted HTTP
consumer checks that unselected reporting and sync peers are absent. Installed
hosts still need the exact-artifact upgrade qualification in RELEASING.
Host applications pass the portable report contract across storage or network boundaries, not
LayerChart options. Hosts supply semantic CSS tokens, localized chrome, and
domain evidence around the shared components.

### Render assets

```heex
<PhoenixAssets.Components.vite_assets entry="src/app.ts" nonce={@csp_nonce} />
<PhoenixAssets.Components.svelte_page name="Dashboard" props={%{user: @user}} />
```

These components require the optional `phoenix_live_view` dependency. In
development they point at the Vite dev server. In production they emit the
hashed file with its stylesheet links and module preloads, adding Subresource
Integrity when the manifest supplies it. `Components.speculation_rules/1` emits
a Speculation Rules prefetch block for the page routes in the asset graph. Set
`config :phoenix_assets, :build, asset_url:` for a CDN, or add
`plug PhoenixAssets.EarlyHints, entry: "src/app.ts"` for HTTP 103 Early Hints.

### Ship

Wire the drift gate and the production doctor into your deploy alias:

```elixir
# mix.exs
"assets.deploy": ["phoenix_assets.gen --check", "phoenix_assets.doctor --production", ...]
```

`doctor --production` validates the manifest, contract freshness, bundle budgets,
source-map leakage, and that every plugin initialises. Every long-running
operation emits `:telemetry` under `[:phoenix_assets, ...]`; see
`PhoenixAssets.Telemetry`.

### A different stack

Write a module with `use PhoenixAssets.Preset`, list your `integration/2` calls,
and set it as `:preset` (copy `PhoenixAssets.Presets.Svelte` as a starting point).
Add an integration the stack doesn't ship by writing a `use PhoenixAssets.Plugin`
module.

---

## Specifications

- [DocShell renderers](https://github.com/ghostshift-assembly/phoenix-assets/blob/main/docs/specs/PHA.01-doc-shell-renderers.md)
- [Runtime imports and consumer qualification](https://github.com/ghostshift-assembly/phoenix-assets/blob/main/docs/specs/PHA.02-runtime-import-isolation.md)
- [Development build facts](https://github.com/ghostshift-assembly/phoenix-assets/blob/main/docs/specs/PHA.03-development-instrumentation.md)
  bounds a conditional build-only extension. Reuse native compiler/Vite facilities
  first; a custom transform needs a demonstrated reusable gap. Runtime inspection
  and source authority remain consumer-owned. Implementation, publication and
  qualification remain pending.

## Contributing

See [CONTRIBUTING.md](https://github.com/ghostshift-assembly/phoenix-assets/blob/main/CONTRIBUTING.md)
for setup, conventions, and quality gates.
The coordinated Hex/npm release process is documented in [RELEASING.md](RELEASING.md).

## Fleet library lockstep

Validate changes to `phoenix_assets`, `ash_oaskit`, or `doc_shell` across
the consuming fleet platforms. Coordinate consumer version bumps and update
any consumer `override:` pin in the same change. Library source and CI alone
do not establish that each host has adopted or qualified that version.

## License

Phoenix Assets is released under the MIT License. See [LICENSE](https://github.com/ghostshift-assembly/phoenix-assets/blob/main/LICENSE) for details.
