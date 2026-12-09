<!-- SPDX-FileCopyrightText: 2024 - 2026 metadata-gen contributors -->
<!-- SPDX-License-Identifier: Apache-2.0 OR MIT -->

# Benchmarks

Every number on this page comes from one `cargo bench` run. Nothing is
estimated, and no other crate was measured, so there is no cross-crate
speed claim anywhere in this repository
([`COMPARISON.md`](COMPARISON.md) compares API surface only).

## Method

```bash
cargo bench --all-features --bench metadata_benchmark --bench stress_tps
```

- **Harnesses**: [`benches/metadata_benchmark.rs`](../benches/metadata_benchmark.rs)
  and [`benches/stress_tps.rs`](../benches/stress_tps.rs), Criterion 0.8
  with its default settings (3 s warm-up, 100 samples; 10 samples for the
  1 MiB and 10 MiB inputs).
- **Build**: the `bench` profile in `Cargo.toml` (`opt-level = 3`, fat
  LTO, one codegen unit), all features.
- **Reported value**: Criterion's point estimate of the mean time per
  call, the middle of its `time: [low mean high]` line, and the
  matching `thrpt` figure where the group sets a throughput.
- **Single thread.** Nothing in the crate spawns threads.

## Environment

| | |
| :--- | :--- |
| Date | 2026-12-09 |
| Commit | `0bd867b` (`main`, source identical to the 0.0.11 release) |
| CPU | AMD Ryzen AI 9 HX 370 (12 cores, 24 threads), `performance` governor |
| Memory | 16 GB |
| OS | CachyOS Linux, kernel 7.3.6, x86_64 |
| Toolchain | rustc 1.99.1 (LLVM 23.1.1) |

A laptop, not an isolated benchmark host: other light work ran during
the run, so treat differences under about 5 % as noise and re-run
`cargo bench` on your own hardware before relying on a figure.

## Results

### Fixed inputs

| Benchmark | Input | Mean |
| :--- | :--- | ---: |
| `extract_and_prepare_metadata` | 292 B post, six YAML keys | 4.17 µs |
| `extract_metadata` | 158 B post, three YAML keys | 2.04 µs |
| `process_metadata` | three-key map | 362 ns |
| `generate_metatags` | four-key map | 919 ns |
| `escape_html` | 57 B string, 12 characters to escape | 84.0 ns |
| `unescape_html` | the escaped form of that string | 90.6 ns |
| `tps/extract_metadata_1KiB` | 1 KiB post | 32.5 µs, 30,787 calls per second |

### Throughput by input size

For the document benchmarks the input is a 1 KiB YAML header followed
by a Markdown body that grows to the stated size, as a static-site
generator sees a page. Extraction reads the header and not the body, so
its time stays flat and its bytes-per-second figure grows with the body;
read the time column for those rows.

| Benchmark | 1 KiB | 10 KiB | 1 MiB | 10 MiB |
| :--- | ---: | ---: | ---: | ---: |
| `extract_metadata` | 23.7 µs | 24.7 µs | 24.5 µs | 24.9 µs |
| `extract_and_prepare_metadata` | 25.5 µs | 25.3 µs | 25.0 µs | 17.0 µs |
| `extract_meta_tags` | 25.4 µs (36.5 MiB/s) | 301 µs (32.3 MiB/s) | 27.1 ms (36.9 MiB/s) | 189 ms (52.8 MiB/s) |
| `process_metadata` (map of that size) | 4.10 µs (231 MiB/s) | 26.0 µs (375 MiB/s) | 4.53 ms (221 MiB/s) | 64.7 ms (154 MiB/s) |
| `generate_metatags` (map of that size) | 3.70 µs (291 MiB/s) | 11.8 µs (809 MiB/s) | 1.44 ms (670 MiB/s) | 16.3 ms (591 MiB/s) |
| `escape_html` | 910 ns (1.02 GiB/s) | 12.4 µs (761 MiB/s) | 1.21 ms (796 MiB/s) | 12.1 ms (796 MiB/s) |
| `unescape_html` | 1.95 µs (1.01 GiB/s) | 18.1 µs (1.07 GiB/s) | 1.86 ms (1.07 GiB/s) | 18.7 ms (1.06 GiB/s) |

The 10 MiB `extract_and_prepare_metadata` figure (17.0 µs) is below the
smaller sizes and its 10-sample interval is wide (16.6 to 18.2 µs); it
is reported as measured, not explained.

YAML block parsing, where the front matter itself grows (the default
`ParseLimits` cap a block at 1 MiB and a mapping at 1,024 keys):

| Block | Mean | Throughput |
| :--- | ---: | ---: |
| 1 KiB | 24.8 µs | 38.7 MiB/s |
| 10 KiB | 163 µs | 59.9 MiB/s |
| 32 KiB | 697 µs | 44.8 MiB/s |

## CI

CI does not time anything: shared runners are too noisy for a timing
gate. The `bench` workflow counts instructions for fixed workloads under
Valgrind's callgrind (`make bench-instructions`) and fails a pull
request that adds more than 1 %; its Criterion timings are reported as
advisory only. Locally, `make bench-gate` compares a local
run against a saved Criterion baseline with a 5 % threshold.
