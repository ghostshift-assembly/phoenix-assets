# PHA.04: Language-neutral contract bundle

Specification version: 0.1.0. Contract: proposed. Implementation status: not
implemented. The TypeScript generators, the asset graph and `enums.json`
exist; the bundle generator, its schema subset and its drift gate are to be
created.

## Purpose

Phoenix Assets generates TypeScript from host declarations. A non-TypeScript
client (a Rust client core, a Swift or Kotlin consumer, a schema validator)
has no machine-readable source for the declared type shapes, commands, shapes
and topics. The asset graph carries names only, `enums.json` carries enum
values only, and the TypeScript output is a presentation format. This
specification adds one generated artifact, the contract bundle, that carries
the same declared contracts as JSON Schema 2020-12 plus a descriptor, so that
every consumer derives its types from the exposure selection the TypeScript
generators already use.

## Ownership, inputs and authority

Phoenix Assets owns the bundle format, the schema subset, the descriptor
schema, canonical bytes and the drift gate. Hosts own the declarations
(types, commands, Electric shapes, PubSub topics, session), their routes and
their authorization. A bundle describes wire shape only. It grants no actor
or tenant authority, validates no domain payload at runtime and does not
replace host admission.

Inputs are the host declaration modules already read by the TypeScript
generators: `__phoenix_assets_types__/0`, `__phoenix_assets_shapes__/0`,
`__phoenix_assets_topics__/0`, `__phoenix_assets_commands__/0` and the session
declaration. The generator reads no other source and executes no host code
beyond those reflection functions.

## Neutral field resolution

The resource walker resolves each declared type into a neutral field
description (name, scalar or reference, nullability, enum values, whether the
field is open) and the TypeScript renderer consumes that description. The
bundle renderer consumes the same description. One exposure selection (public
attributes, minus sensitive, minus `:omit`, plus `:expose`, plus whitelisted
calculations) therefore feeds both targets, so the bundle and the TypeScript
output cannot disagree on which fields exist, their names or their
nullability. A change to exposure selection changes both outputs or neither.

## Bundle contents

The generator is a plugin (`generated_files/2`) selected by the preset. It
writes two canonical-JSON files under the generated directory:

| File | Content |
|---|---|
| `contracts.schema.json` | One JSON Schema 2020-12 document. `$defs` holds one entry per declared type and per declared command parameter, body, result and error contract. Entries are keyed by the declared contract name. |
| `contracts.descriptor.json` | The descriptor: `commands` (name, route, method, parameter reference, body reference, result reference, error codes), `shapes` (name, route, parameters, row reference), `topics` (name, pattern, parameters, events with payload reference) and `session` (fields and reference). Every reference is a `$ref` into `contracts.schema.json`. |

Both files carry the bundle format version and the producing library version.
Enum value sets keep their `enums.json` identity: a schema enum lists the same
values in the same order as the enum group it names.

## Schema subset

The emitted schema is restricted to constructs every common generator
handles:

- closed objects (`additionalProperties: false`) for declared types;
  declared untyped maps are open objects with a typed value or an unconstrained
  value;
- `$ref` into `$defs` only; no remote references and no `$dynamicRef`;
- string enums;
- explicit nullability as `type: ["<type>", "null"]` or a two-branch `oneOf`,
  never an implicit omission;
- unions only as discriminated `oneOf` with a `const` discriminator property;
  no `anyOf`, no `allOf`;
- scalars follow the existing wire mapping: decimals, datetimes, dates, UUIDs
  and binaries are strings, with `format` where one applies.

A declaration outside the subset fails generation with the declaration name
and the construct. The generator never widens a field to an unconstrained
value silently. Positions the TypeScript output types as `unknown` appear as
unconstrained values in the schema; the bundle cannot be more precise than the
declarations.

## Canonical bytes and drift gate

Output is written with the canonical JSON writer, so identical declarations
produce identical bytes on every platform. Writes are content-gated like the
other generated files. `mix phoenix_assets.gen --check` fails when either file
differs from what the declarations would produce, and reports the first
differing definition. The bundle files are written only under the generated
directory; a host copies them elsewhere if it needs a tracked snapshot.

## Consumer responsibilities

A consumer generates its types from the bundle and records the bundle digest.
It does not parse the TypeScript output. A consumer of an unknown descriptor
member or format version refuses it. Hosts publish the bundle snapshot through
their own tasks; Phoenix Assets does not write outside its asset root.

## Fleet release set

The bundle generator lands in the Phoenix Assets release line that
`phoenix_assets`, `doc_shell` and `ash_oaskit` share. A host that adopts it
moves the three libraries together and updates any `override:` pin in the same
change. The generator needs nothing new from `ash_oaskit`; it reuses
`AshOaskit.TypeMapper` only if the neutral description delegates scalar
mapping to it, and records that dependency in the version it ships.

## Executable acceptance

| Check | Discriminating result |
|---|---|
| Field parity | For every declared type in a fixture host, the set of property names, nullability and enum values in `contracts.schema.json` equals the set in the generated TypeScript. Adding an `:omit` or `:expose` changes both or fails the test. |
| Subset refusal | A declaration that would need `anyOf` or `allOf` fails generation naming the declaration. |
| Reference closure | Every `$ref` in both files resolves inside `contracts.schema.json`; a dangling reference fails the check. |
| Descriptor coverage | Every declared command, shape, topic and session appears in the descriptor with a resolvable reference; a declared command missing from the descriptor fails. |
| Canonical bytes | Two generations from the same declarations are byte-identical; reordered declarations produce the same bytes. |
| Drift gate | Changing one declared field without regenerating makes `phoenix_assets.gen --check` fail; regenerating makes it pass. |
| Enum identity | Enum values in the schema equal the `enums.json` group they reference, in order. |
| Third-party consumption | A generic JSON Schema 2020-12 validator accepts the schema, and a code generator for a non-TypeScript language compiles its output for a fixture host. |
