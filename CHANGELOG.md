# Change Log

All notable changes to this project will be documented in this file.
See [Conventional Commits](Https://conventionalcommits.org) for commit guidelines.

<!-- changelog -->

## [v3.1.0](https://github.com/ghostshift-assembly/phoenix-assets/compare/v3.0.1...v3.1.0) (2026-12-29)




### Features:

* doctor: configure the SPA fallback filename by Tobias Bohwalli

### Bug Fixes:

* doc-shell: keep two-column table labels readable by Tobias Bohwalli

* svelte: scroll wide report tables instead of splitting words by Tobias Bohwalli

* doc-shell: keep producer search order across browser locales by Tobias Bohwalli

* manifest: resolve aliases before emitting CDN links by Tobias Bohwalli

* ci: refresh locked packages flagged by Hex by Tobias Bohwalli

* manifest: list every file once despite a leading slash by Tobias Bohwalli

* sync: update phoenix sync and verify decoded shape responses by futhr

* require patched Phoenix, LiveView and Ash releases by futhr

* doctor: share one plugin initialization across production checks by futhr

* gen: reject stray arguments and empty scoped checks by futhr

* deps: update audited dependency locks by Tobias Bohwalli

* deps: patch the Phoenix rendering dependencies by futhr

* svelte: keep portable reports readable at compact widths by Tobias Bohwalli

* deps: update vulnerable rendering dependencies by Tobias Bohwalli

* doc-shell: reject origin-changing control characters by Tobias Bohwalli

## [v3.0.1](https://github.com/ghostshift-assembly/phoenix-assets/compare/v3.0.0...v3.0.1) (2026-10-30)




### Bug Fixes:

* retain portable conformance evidence filenames by futhr

## [v3.0.0](https://github.com/ghostshift-assembly/phoenix-assets/compare/v2.0.1...v3.0.0) (2026-10-30)
### Breaking Changes:

* require the released DocShell 2.0 producer by futhr

* require Elixir 1.20 across supported OTP versions by futhr



### Features:

* doc-shell: render verified passive artifacts and diagnostic previews by futhr

* doc-shell: validate passive artifact media before display by futhr

* doc-shell: inherit host labels across reader controls by futhr

* doc-shell: render projected page decorations and metadata by futhr

* doc-shell: admit hosted publication pairs before rendering by futhr

* doc-shell: render shared site presentation settings by futhr

### Bug Fixes:

* doc-shell: reserve control ID families and correct dark contrast by futhr

* doc-shell: preserve document anchors and enforce receipt admission by futhr

* doc-shell: retain passive site restrictions on missing pages by futhr

* qualification: share the installed Svelte runtime during SSR by futhr

* doc-shell: preserve inline anchors and mixed code content by futhr

* doc-shell: preserve canonical bytes in fallback admission by futhr

* doc-shell: ignore non-text JSON attributes safely by futhr

* vite: load generated contracts from the backend default by futhr

* doc-shell: space reading links and style HEEx content controls by futhr

* doc-shell: preserve hosted canvas and theme link colors by futhr

* doc-shell: keep contents ahead of narrow-screen articles by futhr

* doc-shell: enforce capability admission before rendering by futhr

* doc-shell: complete renderer parity and connected qualification by futhr

* doc-shell: qualify multilingual Pagefind search in both renderers by futhr

* deps: update audited HTTP and development integrations by futhr

* deps: require patched Ash relationship loading by futhr

* vite: watch gettext catalogs outside the project root by futhr

## [v2.0.1](https://github.com/ghostshift-assembly/phoenix-assets/compare/v2.0.0...v2.0.1) (2026-10-25)




### Bug Fixes:

* ci: build DocShell assets before floor runtime tests by futhr

## [v2.0.0](https://github.com/ghostshift-assembly/phoenix-assets/compare/v1.2.1...v2.0.0) (2026-10-25)
### Breaking Changes:

* doc-shell: preserve API fallbacks and credential safety by futhr

* doc-shell: ship local enhancements and preserve reader fallbacks by futhr

* reporting: require an explicit qualified LayerChart peer by futhr

* deps: update qualified Hex and frontend dependencies by futhr

* deps: refresh frontend and backend dependencies by futhr



### Features:

* typespec: preserve declared JSON field names when selected by futhr

* runtime: support scoped sockets and host command transports by futhr

* Show highlighted documentation search excerpts by futhr

* Support inline documentation search by futhr

* runtime: isolate HTTP clients from optional integrations by futhr

### Bug Fixes:

* release: enforce story coverage and fix workflow lint by futhr

* doc-shell: retain reading width in nested API schemas by futhr

* doc-shell: keep search focus inside its modal by futhr

* doc-shell: complete modal navigation and reader fallbacks by futhr

* doc-shell: preserve regional direction and no-script home links by futhr

* tooling: support SvelteKit 3 configuration and pin pnpm runtime by futhr

* doctor: require a nonempty production SPA entrypoint by futhr

* doc-shell: preserve directive labels and diagram contrast by futhr

* doc-shell: emit executable import-map JSON in HEEx by futhr

* reporting: qualify and honor the public producer limits by futhr

* enums: reject ambiguous groups before generating JSON by futhr

* doc-shell: share search and complete reader controls by futhr

* typespec: render bounded integer types as numbers by futhr

* doc-shell: refresh live search DOM and report package version by futhr

* Restore article position after inline search by futhr

* deps: use patched bandit in http fixtures by futhr

## [v1.2.1](https://github.com/ghostshift-assembly/phoenix-assets/compare/v1.2.0...v1.2.1) (2026-10-10)




### Bug Fixes:

* release: lock the published DocShell dependency by futhr

## [v1.2.0](https://github.com/ghostshift-assembly/phoenix-assets/compare/v1.1.1...v1.2.0) (2026-10-10)




### Features:

* add portable documentation renderers by Tobias Bohwalli

### Bug Fixes:

* require DocShell 0.5 for the presentation renderers

* avoid recursive Svelte declaration name conflicts by futhr

* release: align package provenance and isolate Hex consumers by futhr

* deps: require patched Ash and refresh development locks by futhr

* doc-shell: preserve projected anchors and component lifecycle by futhr

* tooling: distinguish remote assets from documentation links by futhr

* release: skip registry preflight for untagged dry runs by Tobias Bohwalli

* ci: install Pagefind for floor tests by Tobias Bohwalli

* deps: update Ash and Mint past security advisories by Tobias Bohwalli

* ci: exclude candidate checkouts from Biome by Tobias Bohwalli

## [v1.1.1](https://github.com/futhr/phoenix-assets/compare/v1.1.0...v1.1.1) (2026-09-16)




## [v1.1.0](https://github.com/futhr/phoenix-assets/compare/v1.0.0...v1.1.0) (2026-09-08)




### Features:

* sync: qualify PostgreSQL 18 and current Electric clients by Tobias Bohwalli

### Bug Fixes:

* electric: decode PostgreSQL bigint columns as exact JavaScript numbers in generated streams, stores, and collections; reject values outside the safe integer range

* sync: pin the qualified Phoenix Sync transport revision

* release: keep generated artifacts outside source status

## [v1.0.0](https://github.com/futhr/phoenix-assets/compare/v0.2.0...v1.0.0) (2026-09-07)
### Breaking Changes:

* electric: refresh credentials for every stream request by Tobias Bohwalli

* doctor: report initialization and freshness failures by Tobias Bohwalli

* generated: preflight every destination before mutation by Tobias Bohwalli

* dsl: reject collisions after TypeScript normalization by Tobias Bohwalli

* deps: require the patched Ash string policy by Tobias Bohwalli



### Bug Fixes:

* docs: require warning-free ExDoc generation by Tobias Bohwalli

* package: verify an optional-dependency-free Hex consumer by Tobias Bohwalli

* doctor: recommend removing publicly served source maps by Tobias Bohwalli

* release: verify artifact identity and complete checksums by Tobias Bohwalli

* locales: reset PO continuation state for ignored directives by Tobias Bohwalli

* frontend: handle prototype-like dictionary keys by Tobias Bohwalli

* commands: reject malformed success responses by Tobias Bohwalli

* vite: complete virtual modules and HMR teardown by Tobias Bohwalli

* watcher: skip stale timers and failed code reloads by Tobias Bohwalli

* manifest: validate JSON structure before caching by Tobias Bohwalli

* graph: retain every built-in contract section by Tobias Bohwalli

* typespec: preserve literals and optional fields by Tobias Bohwalli

* package: ship the exported DSL formatter rules by Tobias Bohwalli

* ci: require both registry security audits by Tobias Bohwalli

### Performance Improvements:

* manifest: resolve entry assets in one traversal by Tobias Bohwalli

## [v0.2.0](https://github.com/futhr/phoenix-assets/compare/v0.1.0...v0.2.0) (2026-09-01)




### Features:

* share frontend lint tooling by futhr

### Bug Fixes:

* lint: resolve host stylesheet packages by futhr

* deps: update patched optional integrations by futhr

* lint: align generic SvelteKit conventions by futhr

* release: make Hex recovery resumable by futhr

* release: publish HexDocs by futhr

* release: recover Hex publishing failures by futhr

## [v0.1.0](https://github.com/futhr/phoenix-assets/compare/v0.1.0...v0.1.0) (2026-08-24)
### Breaking Changes:

* make the stack tunable without a preset by futhr

* gate the Tidewave surface behind :dev_intelligence by futhr

* dev: exec dev-server binaries directly and honor configured host/port by futhr

* plugin: consume vite_config into the graph; drop runtime_modules by futhr

* routes: controller-aware collision names and configurable prefixes by futhr

* dsl: validate declarations at compile time by futhr

* graph: move the default graph path out of the public static dir by futhr

* replace Jason with the stdlib JSON module by futhr

* deps: require elixir ~> 1.18 and the current phoenix stack by futhr



### Features:

* enums: discover enums from dependency applications by futhr

* upstream the five things every host rebuilt by futhr

* generate TypeScript from Elixir typespecs through the pipeline by futhr

* reporting: make the composed-panel door first-class by futhr

* describe wrapped command payloads by futhr

* add declarative event modifiers by futhr

* generate the session context contract by futhr

* generate typed command clients by futhr

* expose report table views by futhr

* page large report tables by futhr

* add governed report drills by futhr

* generate TypeScript from Elixir typespecs by futhr

* add shared DocShell renderer package by futhr

* reporting: add portable report renderer contract by futhr

* render portable heatmaps by futhr

* add shared portable report renderer by futhr

* lint: ship Tailwind linter as a CLI by futhr

* CDN asset_url, hot-file dev URLs, Early Hints, speculation rules by futhr

* telemetry: emit every documented event by futhr

* doctor: node_modules, vite-binary, bundle-budget, and source-map checks by futhr

* electric: type route placeholders as required shape params by futhr

* graph: canonical ordered JSON encoder by futhr

* make the gettext scan root configurable by futhr

* carry auth headers on generated Electric shape clients by futhr

* configurable shape auth and a TanStack-free barrel by futhr

* add :spa serve_mode with an SPA-aware manifest check by futhr

* render Ash.Type.Enum modules as string-literal unions by futhr

* add the shared lint package by futhr

* add the svelte runtime helpers by futhr

* add the vite plugin with $phoenix virtual modules by futhr

* add the doctor, clean, and graph tasks by futhr

* add the igniter installer by futhr

* add the gen task and its subgenerators by futhr

* expose dev tools to tidewave by futhr

* add the production doctor by futhr

* emit telemetry spans for long-running work by futhr

* serve assets through a plug by futhr

* emit hashed asset tags from components by futhr

* ship the default svelte preset by futhr

* integrate sveltekit by futhr

* integrate storybook off the shared vite config by futhr

* wire tailwind v4 through vite by futhr

* integrate gettext localization by futhr

* integrate phoenix pubsub topics by futhr

* integrate electricsql shapes by futhr

* supervise vite and storybook as otp children by futhr

* walk ash resources into typescript types by futhr

* generate typescript from the graph by futhr

* generate route and env contracts by futhr

* watch generated files for drift by futhr

* write generated files deterministically by futhr

* add a few mix helpers by futhr

* serve the manifest from a genserver by futhr

* read the vite manifest by futhr

* compile the graph to a zero-cost module by futhr

* build the asset graph by futhr

* add the top-level module and otp app by futhr

* assemble the engine by futhr

* add the preset behaviour by futhr

* resolve plugins through a small engine by futhr

* add the asset context by futhr

* add the config layer by futhr

### Bug Fixes:

* release: align package metadata and initial release flow by Tobias Bohwalli

* harden release identity boundaries by Tobias Bohwalli

* svelte: enforce kebab-case component filenames by Tobias Bohwalli

* harden security, concurrency, and releases by Tobias Bohwalli

* vite: load Gettext catalogs before module parsing by futhr

* stop clean from deleting files it did not generate by futhr

* doc-shell: type doc-shell/v1 the way its producers emit it by futhr

* resolve phx_new for the install task test by futhr

* expose report chart summaries by futhr

* reporting: improve portable report accessibility by futhr

* reporting: fall back safely for single-point trend charts by futhr

* make report relationships instance safe by futhr

* harden portable report decoding by futhr

* npm: remove stale locale paths and harden runtime helpers by futhr

* harden generation and production validation by futhr

* npm: harden Vite and Svelte runtime helpers by futhr

* harden asset pipeline validation and runtime checks by futhr

* surface silent pipeline failures; green the mix check gate by futhr

* dev: strict task options; the operator surface degrades instead of crashing by futhr

* watcher: reload code before regenerating; atomic writes; drop dead mode field by futhr

* manifest,localize: uniform missing-key behavior and honest default locale by futhr

* sveltekit: param segments contribute to graph page keys by futhr

* ts: sanitise reserved-word params, quote non-identifier keys, handle globs by futhr

* types: make the walker total and the policy safety net honest by futhr

* routes: make generated route-name dedup collision-aware by futhr

* vite: unescape tab sequences in the PO loader by futhr

* svelte: match cookie names literally in shape auth lookup by futhr

* run supervised Vite directly by default by futhr

* type-check the tailwind linter by futhr

### Performance Improvements:

* defer mobile report panels by futhr
