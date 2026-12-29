# Resolving Vite manifests

Run `mix run --no-start bench/manifest.exs` after `mix deps.get`.
The script builds one cyclic graph per size. Each chunk has one unique
stylesheet, one shared stylesheet, integrity metadata and three outgoing
edges. Setup checks the number of imports, styles and integrity entries
before measuring the resolver. The CDN case includes prefixing the paths.

## Local measurements

This run compared the implementation at `b0019b7` with the new resolver
in one BEAM. The previous CDN case applied the base after resolution, as
`PhoenixAssets.entry!/1` did there. Both returned identical results for
these inputs. They contain no ambiguous integrity values or aliases
between absolute and relative paths.

| Chunks | Mode | Previous median | Median | Previous allocated | Allocated |
| ---: | --- | ---: | ---: | ---: | ---: |
| 8 | Local | 6.46 µs | 5.13 µs | 9.73 KB | 8.74 KB |
| 8 | CDN | 7.46 µs | 5.67 µs | 14.63 KB | 11.23 KB |
| 128 | Local | 110.50 µs | 93.71 µs | 197.91 KB | 183.97 KB |
| 128 | CDN | 150.04 µs | 133.92 µs | 268.09 KB | 211.95 KB |
| 1,024 | Local | 1.05 ms | 1.08 ms | 1.77 MB | 1.67 MB |
| 1,024 | CDN | 1.70 ms | 1.25 ms | 2.31 MB | 1.89 MB |

Benchee 1.5.1 ran on an M5 Pro with four schedulers, Elixir 1.20.4 and
OTP 29.0.4. Each case used a one-second warmup, three seconds of timing
and one second of memory sampling. The table shows allocations per
resolution. Timing varied across runs, particularly for large manifests.
The largest local case was slightly slower in this sample. File reads,
JSON decoding and HTML rendering are outside the measurement.

## Correctness checks

Run `mix test test/phoenix_assets/manifest_reachability_test.exs`.
[ExTLA](https://hex.pm/packages/extla) adds one static import per step.
The test explores all 512 subsets of the nine directed edges between
three keys, including self-imports. For each graph it calls the actual
resolver from each root with two import orders and two URL layouts.
The independent check enumerates paths of length zero, one or two.
That suffices for reachability on three vertices. The tests for
[cycles](../test/phoenix_assets/manifest_graph_test.exs) and
[diamonds](../test/phoenix_assets/manifest_test.exs) also check exact
order. See the [resolution rules](../docs/specs/PHA.05-manifest-resolution.md).
