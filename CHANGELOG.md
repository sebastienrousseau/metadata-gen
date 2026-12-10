# Changelog

All notable changes to `metadata-gen` are documented here.

The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/)
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.0.12] - 2026-12-10

### Changed

- **The API docs move to docs.metadata-gen.com**, on Cloudflare Workers
  instead of GitHub Pages, through the shared `docs.yml` with `host:
  cloudflare`. `/` and `/metadata_gen` answer with a 301 to
  `/metadata_gen/index.html`, every page gets security headers, a
  missing page gets a 404 status, and doc.metadata-gen.com answers with
  a 301 to the same path on docs.metadata-gen.com.
- **futures-lite 2.7.0** for the async-reader tests (a dev-dependency),
  trusted in `cargo vet` by publisher, as `blocking` already is.

### CI

- **crates.io publishing through Trusted Publishing.** `release.yml`
  gains a `publish` job that uploads the crate with a short-lived token
  from `rust-lang/crates-io-auth-action`, so no registry token is
  stored or used from a laptop. A version already on crates.io is
  skipped.
- **The release page follows the family's reference release.** The
  GitHub release is now built after the crates.io publish, by a
  `release-page` job modelled on oxml's: it attaches the `.crate`
  crates.io serves, refused unless its SHA-256 equals the registry's
  checksum and its `.cargo_vcs_info.json` names the tagged commit; the
  CycloneDX SBOMs and the WASI component as before; a new
  `metadata-gen-X.Y.Z.sha256`; and the build-provenance attestation as
  a Sigstore bundle (`.sigstore.json`) and in-toto envelope
  (`.intoto.jsonl`). The page keeps Highlights, What's Changed,
  Checksums (now of every asset) and Full Changelog, and only the
  Highlights section of `docs/releases/vX.Y.Z.md` reaches it.
  `scripts/test-release-page.py` (`make release-page`) runs those steps
  against stubs in the `versions, examples, benches` CI job.
- **The shared `docs.yml` is pinned to a commit.** It was called at
  `@main`, which OpenSSF Scorecard flags as an unpinned dependency
  (code-scanning alert 7). It now names the commit, like `ci.yml`.

### Documentation

- **README in the family template's order.** Badges at the template's
  height, the terminal demo served from cloudcdn.pro as WebP and
  re-rendered from the crate's own examples (`.github/demo.tape`,
  `make demo`), the Async section folded into Features and the Cargo
  feature table into Configuration, the four standard documentation
  links, the OSS-Fuzz status, and the MSRV raise policy. The ecosystem
  table now describes each companion crate as its repository does.
- **Benchmarks re-measured** with `cargo bench` on a stated machine;
  the full table and method are in the new `docs/BENCHMARKS.md`.
- **`docs/COMPARISON.md` re-checked** against the same crate versions
  on 2026-12-09, and notes which `gray_matter` formats are behind a
  feature.

### Security

- **oxml 0.0.22.** The `html` feature's pin moves from `=0.0.13` to
  `=0.0.22`, past GHSA-ccjf-58vf-f66c (entity references in
  `<!ATTLIST>` defaults could take time out of proportion to the
  input, fixed in 0.0.21) and GHSA-jxm2-mmgm-ggm5 (the streaming
  reader's name table grew with the input, fixed in 0.0.22).
  `extract_meta_tags` parses only a single `<meta …/>` element built
  from the tag's attributes, with no DTD and without the streaming
  reader, so neither path was reachable through it; the bump keeps
  both advisories out of every lockfile (root, `fuzz` and `wasi`).
  No code change was needed, and the meta tags extracted are the same.
- **Off yanked serde and pin-project-lite.** serde, serde_core and
  serde_derive 1.0.229 were yanked, so `cargo audit --deny warnings`
  failed; every lockfile now resolves 1.0.230. The `fuzz` lockfile
  also moves from the yanked pin-project-lite 0.2.18 to 0.2.19, as the
  root one already had.
- **serde_json advisories.** `serde_json` 1.0.157 is now the minimum, so
  RUSTSEC-2026-0649 (unvalidated `RawValue` from a `Map`) and
  RUSTSEC-2026-0650 (stack overflow on deeply nested input) cannot
  resolve. Every lockfile (root, `fuzz`, `wasi` and the HTTP handler
  sample) moves from 1.0.151 or 1.0.154 to 1.0.157.
- **Cloudflare Workers sample: patched minimatch, tar and ws.** The
  sample's `npm audit` turned red on `main` after 0.0.11 as new
  advisories landed: minimatch 11.0.6 (GHSA-cf2h-pxjq-68xw), tar
  7.5.23 through jco's weval (GHSA-7c32-79xj-j3jp and seventeen other
  node-tar advisories, fixed only in 8.0.2) and ws 8.21.0 through
  wrangler's miniflare (GHSA-37g9-w4hg-h9qr). `package.json` now
  overrides them to 11.0.10, 8.0.2 and 8.23.0; minimatch 11.0.9, the
  first override, was itself caught by GHSA-3924-r96c-gp9w (11.0.6 to
  11.0.9) before the release. tar 8 needs none of
  minipass, minizlib, chownr, yallist or `@isaacs/fs-minipass`, so the
  lockfile loses those five packages. The sample's crate and the
  published library are unaffected.

## [0.0.11] - 2026-12-01

### CI

- **Fuzzing runs on ClusterFuzzLite** (#52). OSS-Fuzz declined the
  project (google/oss-fuzz#16656), since it takes projects that
  already have a wide user base, and pointed to ClusterFuzzLite, which
  runs in this repository's own Actions. `.clusterfuzzlite/` holds the
  build (the former `fuzz/oss-fuzz/` Dockerfile and `build.sh`, the
  seed zip now also carrying each target's regressions and the test
  suite's regression and escape fixtures). `cflite_pr.yml` fuzzes
  every target for ten minutes in total on each pull request,
  `cflite_build.yml` uploads `main`'s build so a crash already on
  `main` is not blamed on a pull request, `cflite_batch.yml` fuzzes
  `main` nightly for ten minutes per target, and `cflite_cron.yml`
  prunes the corpus. A crash fails the run and its input is attached
  as an artifact.
- The OSS-Fuzz build check and the nightly `fuzz-long` job in
  `assurance.yml` are removed: the ClusterFuzzLite build runs the same
  bad-build check, and batch fuzzing replaces `fuzz-long` with the
  same ten minutes per target. Dependabot watches the base image in
  `.clusterfuzzlite/`.

### Changed

- The version is 0.0.11 in every version-bearing file, the WIT package
  (`metadata-gen:lib@0.0.11`) and the deploy samples included.
- `toml` 1.2.3 (with `toml_parser` 1.1.7), and the GitHub Actions
  updates for `taiki-e/install-action` 2.90.11,
  `EmbarkStudios/cargo-deny-action` 2.1.4 and
  `github/codeql-action/upload-sarif` 4.39.5, from Dependabot (#166,
  #167). cargo-vet covers both `toml` crates through their already
  trusted publisher; only `supply-chain/imports.lock` changes.
- The ClusterFuzzLite base image `base-builder-rust:v1` moves to the
  digest the tag now points at (`99ce521`), from Dependabot (#169).

## [0.0.10] - 2026-11-29

### Security

- **rustix 1.1.6** in `Cargo.lock` for RUSTSEC-2026-0486 (unsound xattr
  functions). It is reached only through the `tempfile` dev-dependency.
- **`ci.yml` declares read-only token permissions.** The workflow had
  no top-level `permissions`, so every job got the repository default.
  It now defaults to `contents: read`, and the `security` job adds
  `security-events: write` for its CodeQL upload.

### Changed

- **noyalib `=0.0.64`**, which screens printable-ASCII scalars before
  the byte-level printable checks noyalib 0.0.62 added. Those checks
  made the YAML benchmarks about 10% slower on x86_64 after the bump
  from 0.0.58 and failed the 5% bench gate.
- `toml` 1.2.0 and `loom` 0.7.3, and the GitHub Actions updates for
  `Swatinem/rust-cache`, `taiki-e/install-action` 2.90.3,
  `pipelines` `security.yml` 0.0.4, `ossf/scorecard-action` 2.5.0 and
  `github/codeql-action/upload-sarif` 4.39.3, from Dependabot.
- cargo-vet covers `loom` and `rustix` through their publishers
  (Alice Ryhl, Dan Gohman), which replaces the `rustix` exemption.
- `toml` 1.2.2 (`toml_parser` 1.1.6), and `codecov/codecov-action`
  7.1.1, `CodSpeedHQ/action` 5.8.0, `taiki-e/install-action` 2.90.8,
  `ossf/scorecard-action` 2.6.0 and `upload-sarif` 4.39.4, from
  Dependabot (#156, #157 via #158).
- **crates.io metadata** (#33): the description is now one 106-character
  sentence instead of 137 characters starting "A powerful", and the
  `data-structures` category gives way to `no-std`.
- **First-party pins are enforced** (#37):
  `scripts/verify-release-versions.sh` fails when `noyalib` or `oxml`
  is required without `=`, not only when the lock disagrees.
- **cargo-vet imports** (#29): `imports.mozilla` now points at the
  `mozilla/supply-chain` set the cargo-vet registry publishes (it
  pointed at Firefox's in-tree audits, kept as `firefox`), and the
  fermyon and ariel-os sets are imported. All 86 audits that AI agents
  had recorded under the maintainer's name are removed (three were
  already covered by published audits); the maintainer never reviewed
  them. The crates they covered are now unvetted until each is
  imported or reviewed by a person. The exemption baseline moves from
  81 to the 3 exemptions that exist.

### Added

- **Streaming events** (#50): `for_each_event` walks the front matter as
  `Event`s (`MapStart`, `Key`, `Scalar`, `SeqStart`, `SeqEnd`, `MapEnd`)
  through the format's own serde deserialiser without building a map;
  returning `ControlFlow::Break` stops the walk and nothing after it is
  parsed. `for_each_event_with_limits` takes explicit `ParseLimits`,
  `events_into` appends to a caller-owned buffer and `events`
  collects. YAML and JSON are parsed incrementally; TOML is parsed
  whole by the `toml` crate, then walked.
- **Zero-copy flat map** (#46): `extract_metadata_cow` returns
  `CowMetadata`, the dotted-key map with values borrowed from the
  document where no unescaping was needed, and `into_owned()` for a
  `'static` `Metadata`. 100 plain YAML scalars give 100 borrowed values
  (`tests/test_events.rs`).
- **`Metadata::builder()`** (#41): a typestate builder whose `build()`
  only compiles once `title` and `date` are set, with the error
  "missing required field: date". `Metadata::keywords()` and
  `Metadata::keys()`.
- **Configurable required fields** (#45): `ProcessOptions::new`,
  `require`, `optional`, `unknown_fields` and `process`, the
  `optional_fields` option, the `MetadataProcessor` alias and
  `examples/required_fields_example.rs`.
- **Schema.org JSON-LD** (#10): `schema_org::json_ld` for `Article`,
  `Product` (with `Brand` and `Offer`) and `Organization`,
  `schema_org::breadcrumb_list`, and `schema_org::json_ld_script`.
  No JSON dependency; available without `std`.
- **Runtime-agnostic async readers** (#59, #60): feature `futures-io`
  adds `metadata_gen::futures_io::extract_from_reader` for any
  `futures_io::AsyncRead` (smol, async-std); feature
  `embedded-io-async` adds `metadata_gen::embedded_io::extract_from_reader`
  for Embassy and other `no_std` executors, reading into a
  caller-supplied buffer. Both off by default.
- `examples/schema_org_example.rs` and `examples/streaming_example.rs`.
- **WASI 0.2 component** (#62): `wasi/` builds the crate for
  `wasm32-wasip2` with the WIT interface `wit/metadata-gen.wit`
  (`extract`, `extract-meta-tags`, `escape-html`). `wasi/check.py`
  validates it, holds it under 1 MiB (634,763 bytes today) and checks
  every export returns byte for byte what the native crate returns;
  the release attaches it as `metadata-gen-<version>.wasm`. ADR-0009.
- **MCP server example** (#65): `examples/mcp_server.rs` exposes
  `extract_metadata`, `extract_meta_tags` and `escape_html` as Model
  Context Protocol tools over stdio, with structured tool errors;
  `tests/test_mcp.rs` drives it in process and `docs/MCP.md` shows
  how to register it.
- **Deploy guides** (#63): `docs/deploy/` for Cloudflare Workers
  (sample in `examples/deploy/cloudflare-workers/`, checked locally
  with `wrangler dev` and deployed to Cloudflare, where `smoke.sh`
  passed against the live URL), Spin and wasmCloud. Spin and
  wasmCloud share one `wasi:http` handler
  (`examples/deploy/http-handler/`) that imports the component's
  `metadata` interface: Spin plugs the component in as a component
  dependency (`examples/deploy/spin/`), and the wasmCloud sample
  composes the two with `wac` (`examples/deploy/wasmcloud/`). Both
  were run locally (`spin up`, `wash dev`) and answer the same JSON
  contract as the Worker; neither is deployed to a hosted platform.

### Performance

- **`escape_html` is benchmarked against `v_htmlescape`** (#47):
  `perf/escape-compare` reports both on every pull request, and the
  output is checked against the five-`replace` chain by a property
  test and `tests/escape_corpus/`. Copying unescaped runs as slices
  was tried and reverted: on the CI runner it was 10-16% slower than
  the per-char loop on markup-dense input, which the bench gate
  rejects.
- **The `no_std` `yaml` object is 48,240 B, down from 75,389 B**
  (#61; `scripts/embedded_size.sh thumbv7em-none-eabihf yaml`,
  rustc 1.100.0), under the 50,000 B budget CI now enforces. No
  feature, API or default changed: the event walk runs behind a
  trait object instead of once per callback type; map conversions
  use `extend` instead of `collect`, which sorted a Vec for a
  `BTreeMap`; the `no_std` value path uses noyalib's non-generic
  document loader (same answers as `from_str::<Value>`, held by a
  test in both builds); ISO 8601 dates without a time are parsed by
  `src/metadata/iso_date.rs` instead of `time`'s generic parser,
  differential-tested against `time` on every calendar, ordinal and
  week form; and the two HTML escapers share one body. A linked
  firmware image barely changes (164,041 B), since a linker had
  already dropped most of that code.

### Fixed

- **The bench gate never compiled the change** (since bbaecc6): the
  base build shared the change's target directory, and cargo reused
  it for the change, so every comparison measured the base against
  itself and a slowdown in the crate's own code passed. The base now
  builds into its own directory. Checked with a planted extra pass in
  `escape_html`: +87% on `escape_html_64k`, and the gate fails; with
  no library change every workload stays within 0.17%.
- **Nightly Miri failed on main**: `test_body` and `test_json_nested`
  let proptest look up its failure file, which calls `getcwd`, and
  Miri's isolation forbids it. Both now turn persistence off under
  Miri, as `test_proptest` already did.
- **A YAML block exactly `ParseLimits::max_block_bytes` long is
  accepted.** The limit is inclusive, but the text handed to noyalib
  gained a trailing newline, so a block at the limit failed with
  "document exceeds maximum length". Found by mutation testing.
- **The 1 MiB `extract_metadata` benchmark timed an error.** Its block
  held over 1 024 keys, past the default YAML budget, so it measured
  the budget failure, and the README's 1 MB figure came from it. The
  size matrix now times a 1 KiB header followed by a body of the stated
  size, a separate group grows the block to 32 KiB inside the budget,
  and every bench unwraps its result. The 1 MB row is gone from the
  README.
- **`extract_typed_borrowed` leaked an internal noyalib signal.** YAML
  with a tag (`t: !x 5`) failed with the text
  `$__noyalib_streaming_fallback`; it now says the block cannot be
  borrowed and names `extract_typed`, and malformed YAML still reports
  the parser's error.
- `extract_metadata_with_body` scans the document once instead of twice.
- Locating JSON front matter skips over the object with serde's
  `IgnoredAny` instead of building a `serde_json::Map` that was thrown
  away; the block found is unchanged.

### Tests

- `futures_io::extract_from_reader` reads a `tokio::fs::File`
  through `tokio-util`'s compat layer and an `async-fs` (smol) file
  directly, each equal to the synchronous result (#59, #60).
- `tests/test_json_nested.rs` (#26): nested objects, arrays of objects,
  a body holding `{` and `}`, an unmatched brace, and a property test
  over random nested objects. The same nested document read with
  0.0.4's regex detector gave "No valid front matter found."
- `tests/test_body.rs` (#39): the body is the exact suffix of the input
  for YAML, TOML and JSON.
- The property suite (#51) checks round trips with quotes, backslashes
  and any printable Unicode, compares the whole extracted map, and
  scales with `PROPTEST_CASES`: CI runs 10 000 cases per round trip and
  100 000 for the ASCII escape involution and prints the seed.
- Kani proofs (#55) run in CI: `escape_html` never panics on any
  one-char string, and `unescape_html(escape_html(s)) == s` for every
  one-char ASCII string (four harnesses, one per class of escape
  length, run by `scripts/kani-round-trip.sh`). Two chars ran CBMC out
  of memory, so `tests/test_escape_exhaustive.rs` checks the round
  trip and the absence of raw markup by enumeration beyond that, over
  every Unicode char and every ASCII string of up to three chars. A
  new escaping path must pass the same harnesses before it merges.
- `tests/test_edge_cases.rs`: boundaries mutation testing showed were
  untested (#54).
- Every test target runs under Miri (#53); filesystem tests are
  ignored there with the reason.

### CI

- `bench.yml` (#49, #36): a 5 % benchmark regression gate on every
  pull request against the base commit, with Criterion reports as an
  artifact; and the `escape_html` comparison. Benches cover 1 KiB,
  10 KiB, 1 MiB and 10 MiB, and `benches/stress_tps.rs` reports
  `extract_metadata` transactions per second on a 1 KiB post.
- The bench gate compares like with like: the baseline run builds the
  pull request's `benches/` against the base commit's library
  (`scripts/bench_overlay.py`), so a rewritten benchmark is no longer
  reported as a library regression, and a bench target the base cannot
  build is listed as new, with no baseline. The README benchmark table
  is re-measured on the CI runner, with the run linked.
- `assurance.yml`: the Kani proof and an OSS-Fuzz build check
  (`fuzz/oss-fuzz/`) on every push; mutation testing of a pull
  request's changed lines; and nightly Miri over every test target
  with strict provenance, ten minutes of fuzzing per target with the
  corpus carried between runs, and mutation testing of the whole crate
  against an 85 % kill-rate floor (#52, #53, #54).
- An embedded matrix (#61): `thumbv7em-none-eabihf` and
  `riscv32imac-unknown-none-elf` with every format, and
  `riscv32imc-unknown-none-elf` with JSON, since `noyalib` and `toml`
  use `Arc` and that target has no atomics. Each row reports the
  crate's object size.
- `codecov.yml` holds project and patch coverage to 98 %, the number
  the coverage job enforces (#56).
- The bench gate counts instructions instead of timing (#49):
  `benches/instructions.rs` runs fixed workloads and
  `scripts/instruction_compare.py` runs each under Valgrind's
  callgrind on the base commit and on the change, failing above +1 %.
  No account or token is needed. Criterion still runs and its table
  is posted, as warnings (`bench_compare.py --advisory`): wall-clock
  timings moved 6-15 % between builds of identical library code on
  workflow-only pull requests.
  The CodSpeed job, which never had a token, is removed.
- The embedded matrix builds `yaml,embedded-io-async` on
  `thumbv7em-none-eabihf` (#59), gates the `yaml` object at
  50,000 B, and reports what a `yaml` build adds to a linked firmware
  image (`scripts/embedded_firmware_size.sh`, `embedded/size-probe`)
  (#61).
- Benches cover `process_metadata`, `generate_metatags` and
  `extract_and_prepare_metadata` at 1 KiB to 10 MiB; a manual
  `flamegraph.yml` workflow uploads SVGs; the bench comparison is
  posted as one sticky pull request comment by `bench-comment.yml`
  (`workflow_run`, so it starts once merged) (#49).
- A `deploy sample (Cloudflare Workers)` job builds the Workers
  sample with `npm ci`, `npm audit` and `wrangler deploy --dry-run`;
  the sample now has a lockfile and overrides `minimatch` to 11.0.6
  for GHSA-g3hv-75wg-m249 (#63).
- `deploy sample (Spin)` and `deploy sample (wasmCloud)` jobs build
  each sample, validate the result with `wasm-tools`, serve it
  (`spin up`, `wash dev`) and run `examples/deploy/smoke.sh` against
  it: a `200` with the front matter, a `422` without, a `405` for
  `GET`. Spin and wash are downloaded at pinned checksums; wac is
  built from crates.io with `--locked` (#63).
- The cargo-vet exemption ratchet reads the count from the JSON
  report and its baseline is 0: the text summary drops "N exempted"
  at zero, which failed the job while vetting passed.
- `fuzz/oss-fuzz/Dockerfile` pins `base-builder-rust` by digest, and
  Dependabot updates it weekly (Scorecard PinnedDependencies, #154).
- `dependabot.yml` uses `versioning-strategy: auto` for cargo, which
  accepts only `auto` or `lockfile-only`; Dependabot had rejected the
  file since 0.0.5 (#155).
- `make mutants` runs the mutants instead of only building them.
- **SBOM check** (#28): a `CycloneDX SBOM` job fails unless the SBOM
  lists every crate of the default build with its purl. Releases now
  attach CycloneDX 1.5 JSON and XML for the default feature set (was
  1.3 JSON of `--all-features`), with build provenance.
- A `WASI 0.2 component` job runs `wasi/check.py`.
- `make examples` runs each example with stdin from `/dev/null`.

### Documentation

- README: an Async section (Tokio and smol examples), embedded
  sizes per target, and how to run the fuzzers locally; examples for
  Tokio, futures-io and embedded-io-async (#52, #59, #60, #61).
- The Cloudflare Workers guide records a measured run: 2 min (123 s)
  from a fresh clone to the first response under `wrangler dev`
  (#63).
- `extract_typed` documents `MetadataError::Parse` instead of the
  `YamlError`, `TomlError` and `JsonError` variants it stopped
  returning in 0.0.8, and its examples cover all three formats,
  `#[serde(default)]` and `#[serde(rename)]`.
- `docs/MIGRATION.md` shows the 0.0.8 `#[non_exhaustive]` migration in
  code: a wildcard arm for `MetadataError`, and `MetaTag::new` and
  `MetaTagGroups::default()` in place of struct literals.
- **Every public function has a runnable example** (#34); 61 were
  added. The outer docs on four `pub mod` lines are gone, which made
  intra-doc links fail one of the stable or nightly doc builds.
- **README** (#32): the demo GIF rendered from `.github/demo.tape`
  (`make demo`), TOML and JSON in the Quick Start, the new features,
  a corrected comparison backed by `docs/COMPARISON.md`, the
  first-party disclosure, and links to `docs/FAQ.md` (13 questions)
  and the milestones.
- **ADRs** (#66): 0006 (`oxml` for `<meta>` extraction, superseding
  0003, which still described quick-xml), 0007 (detection order), 0008
  (noyalib), 0009 (WASI component), 0010 (PQC encoding, rejected), 0011
  (borrowed values); the index has dates.
- `docs/SUPPLY-CHAIN.md` (#29, #37): dependencies, the shared
  maintainer of noyalib and oxml, the cargo-vet policy, and how to
  verify release assets with `gh attestation verify`.
- `docs/whitepapers/` (#67): three engineering write-ups from
  repository evidence. Not published elsewhere.

## [0.0.9] - 2026-11-01

### Changed

- **Breaking: the MSRV is now Rust 1.89.0** (was 1.88.0), one floor
  shared with the maintainer's other Rust crates. `rust-version`,
  the `msrv` CI job, `make msrv`, the README, CONTRIBUTING,
  DEVELOPMENT and `docs/POLICIES.md` all state 1.89.0.
- **`extract_meta_tags` and `extract_meta_tags_lenient` now run on `oxml` (`=0.0.13`)**
  instead of `quick-xml`, eliminating the last third-party XML parser
  dependency in favour of the first-party zero-unsafe `oxml` crate.
- **The `msrv` CI job checks the toolchain it claims to.**
  `rust-toolchain.toml` pins `stable`, and rustup prefers that file
  over the toolchain the job installs, so the job had been building on
  stable. It now sets `RUSTUP_TOOLCHAIN` and asserts `rustc --version`
  before building.
- **`scripts/verify-release-versions.sh` checks the MSRV and `oxml` pin.**
  Every statement of the floor must match `rust-version` in `Cargo.toml`.

### Dependencies

- `oxml = "=0.0.13"` replaces `quick-xml 0.42` under the `html` feature.
- `noyalib` `0.0.56` to `0.0.58`, `tokio` `1.53.1` to `1.53.3`
  (RUSTSEC-2026-0386), `toml` `1.1.8`, and the GitHub Actions updates
  for `cargo-deny-action`, `setup-uv`, `install-action`,
  `upload-artifact`, `scorecard-action`, `codeql-action`, `pipelines`,
  and `rust-toolchain`, from Dependabot.

## [0.0.8] - 2026-10-09

The release that clears RUSTSEC-2026-0333 and makes every format a Cargo
feature. It has breaking changes; [`docs/MIGRATION.md`](docs/MIGRATION.md)
lists each one and what to do about it.

### Security

- **RUSTSEC-2026-0333**: `noyalib` before 0.0.53 did not enforce
  `ParserConfig` budgets on the typed deserialization path. The pin moves
  from `=0.0.43` to `=0.0.56`, and every front-matter parse now runs
  under `ParseLimits` (block size checked before any parser runs, YAML
  nesting depth) with noyalib's strict budget preset, on the flat
  (`extract_metadata`) and typed (`extract_typed`,
  `extract_typed_borrowed`) paths alike. `cargo deny check` fails on the
  previous pin and passes on this one.

### Fixed

- **Empty front matter is empty metadata.** `---\n---` was not found at
  all, and `---\n\n---` gave one entry under the empty key
  (`{"": "null"}`); both now give an empty map, as `+++\n+++` and `{}`
  did.
- **The fence scanner no longer reads past an empty block.** The old
  lazy regex matched `---\n\n---\n\nbody\n---` up to the second fence
  and treated `body` as front matter.
- **Front matter after a UTF-8 BOM is found**; it used to be missed.
- **Malformed JSON front matter reports the parser's own error and
  position.** The block handed to the parser was empty, so the message
  read "EOF while parsing a value" whatever the fault.
- **Five pure string tests ran without Miri.** They carried a "touches
  the filesystem" ignore they did not need; Miri now runs them.
- **`make kani` found no harness.** The proofs in `tests/kani/` were not
  a Cargo target; they are now `kani_escape_html`, and `make kani` runs
  `cargo kani --tests`.
- `fuzz/Cargo.lock` still resolved `metadata-gen` 0.0.7 and `noyalib`
  0.0.37; it now matches the crate.
- **TOML front matter in `extract_and_prepare_metadata`**: allow key-value
  pairs separated by `=` without requiring colons (`:`). Valid TOML front
  matter without colons is now accepted and correctly extracted.
- README linked `docs/COMPARISON.md` and `docs/BENCHMARKS.md`, which did
  not exist, and the MSRV badge pointed at the `main` copy of
  `docs/POLICIES.md`. The links now resolve.
- `examples/example.md` used a `cdn:` fixture URL that does not resolve;
  it now uses `cdn.example.com`.

### Added

- **Cargo features** `std`, `yaml`, `toml`, `json`, `html` and `tokio`,
  all on by default. With `default-features = false` the crate is
  `no_std + alloc` (`MetadataMap` is then a `BTreeMap`); a fence whose
  format is compiled out is `UnsupportedFormatError`. ADR-0005.
- `ParseLimits` and `extract_metadata_with_limits`.
- `extract_typed_borrowed`: typed extraction whose `&str` fields point
  into the document.
- `MetadataError::Parse { format, span, source }`, `MetadataError::other`
  and the `BoxedError` alias.
- `DateOrder` and `ProcessOptions::date_order` for `MM/DD/YYYY` dates.
- `MetaTag::new`, `MetaTag::render`, `MetaTag::attribute`,
  `MetaAttribute`, `MetaTagGroups::iter`, `extract_meta_tags_lenient`
  (reports where a malformed page stopped the scan), `escape_attribute`
  and `escape_html_cow`.
- `metadata_gen::io` (`std` readers and files) and `metadata_gen::tokio`
  (Tokio readers and files).
- **Property-based testing**: Proptest harness for front-matter round-trip
  (YAML, TOML, JSON) and HTML escape involution with regression replay (#51).
- **Concurrency verification scaffold**: Loom smoke test harness with
  documented preemption bound for concurrent primitives exploration (#57).
- **Formal verification harness**: Kani proof asserting escape_html
  totality and ASCII round-trip involution (#55).
- **Mutation testing configuration**: `.cargo/mutants.toml` configuration
  for cargo-mutants targeting >= 85% mutation kill rate (#54).
- **Release workflow** (`release.yml`): a signed `vX.Y.Z` tag produces
  the GitHub release with the packaged crate, a CycloneDX SBOM, build
  provenance attestations for both, and notes composed from
  `docs/releases/vX.Y.Z.md`. `scripts/release-preflight.sh` is the
  blocking local check before the tag is pushed.
- **OpenSSF Scorecard** (`scorecard.yml`), published weekly and on every
  push to `main`.
- **New CI gates** in `quality.yml`: MSRV build on 1.88.0,
  `cargo-semver-checks` against the last crates.io release, the
  `cargo-hack` feature powerset, a per-function complexity gate
  (`scripts/complexity_check.py` with an empty `complexity-baseline.txt`
  that may only shrink), a lychee link check over every Markdown file,
  and a `no_std + alloc` build on `thumbv7em-none-eabihf` with a
  YAML-only test run (`make no-std`).
- `GNUmakefile` targets for each new gate plus `dist`, `distcheck`,
  `sbom` (CycloneDX) and `tools`.
- `docs/MIGRATION.md`: what changes for consumers between releases.
- `.compliance.yml` declaring the L3 target.

### Changed

- **Breaking: parser rejections are `MetadataError::Parse`** instead of
  `YamlError`, `TomlError`, `JsonError` or a JSON `ExtractionError`, and
  an unclosed fence is an `ExtractionError` with its byte offset instead
  of "No valid front matter found."
- **Breaking: Open Graph tags render with `property=`** (`og:`,
  `article:`, `fb:`, `profile:`, `book:`, `music:`, `video:`), and
  attribute values escape `&`, `<` and `>` as well as `"`.
- **Breaking: slugs keep letters and digits only**, joined by single
  `-` (`Hello, World!` gives `hello-world`, was `hello,-world!`).
- **Breaking: a TOML fence must sit on its own line**; `+++ a = 1 +++`
  is no longer front matter.
- **Breaking: `MetadataError`, `MetaTag` and `MetaTagGroups` are
  `#[non_exhaustive]`**, and `From<Box<dyn Error + Send + Sync>>` for
  `MetadataError` is removed; use `MetadataError::other`.
- `MetadataError::Utf8Error` is deprecated: nothing produces it.
- Fence detection is a `memchr` scanner instead of two regexes; `regex`
  is now a dev-dependency only.
- Dates are parsed with `time` instead of `dtt`; across 1,011 date
  strings compared against 0.0.7's parser, every input that parsed
  still gives the same date and every rejected input is still rejected.
- `tokio` is trimmed to `fs` and `io-util`.
- `async_extract_metadata_from_file` delegates to
  `metadata_gen::tokio::extract_from_file`.
- `noyalib` pinned at `=0.0.56` (from `=0.0.43`, #102), with its
  cargo-vet trusted-publisher import recorded.
- Bumped `thiserror` to 2.0.21 and `toml` to 1.1.6 (#107).
- Updated GitHub Actions workflow dependencies (`dtolnay/rust-toolchain` #109, `taiki-e/install-action` #108, `astral-sh/setup-uv` #105).
- Ratcheted the cargo-vet exemption baseline down from 103 to 87: the
  last two from `cargo vet prune` once `regex` became dev-only and `dtt`
  left the tree.
- Every GitHub Action in `ci.yml` and `docs.yml` is pinned by commit SHA.
- Source layout: inline test modules moved to child files
  (`src/<module>/tests.rs`), and `metadata.rs` split into
  `metadata/front_matter.rs` and `metadata/date.rs` (later also
  `metadata/scan.rs` and `metadata/process.rs`, and `<meta>`
  extraction moved to `metatags/html.rs`). Six functions were
  refactored under the complexity ceilings. No public API or behaviour
  change; the test suite is unchanged.
- `Makefile` renamed `GNUmakefile`; `make sbom` now writes CycloneDX JSON
  instead of a `cargo tree` listing.
- The devcontainer installs only `rustfmt` and `clippy` on create;
  `make tools` installs the rest.

## [0.0.7] — 2026-09-06

The repository-standard release: the layout, gates and documents every
crate in the family shares, plus the dependency moves that let ssg carry
one copy of `noyalib`.

### Changed

- **`noyalib` pinned at `=0.0.37`** (from `=0.0.28`). The pin stays exact;
  the version is the one the whole family converges on.
- **`quick-xml` 0.42.** Attribute names and values now arrive as `str`;
  the `<meta>` collector matches them with `eq_ignore_ascii_case` and the
  byte-comparison helper is gone. Behaviour is unchanged.
- **`build.rs` removed.** It enforced a Rust floor of 1.56 with a
  copy-pasted error message while `Cargo.toml` says 1.88; `rust-version`
  is the MSRV gate and Cargo enforces it without a build script.
- **`Cargo.lock` is committed** and CI builds `--locked`, per the
  repository standard.

### Added

- **Typed extraction**: `extract_typed::<T: Deserialize>(content)` hands
  the front-matter block to the format's own serde deserialiser, so
  integers stay integers, sequences stay sequences and nested tables
  become nested structs (#40).
- **The body comes back**: `extract_metadata_with_body` returns
  `(Metadata, &str)` with the text after the closing delimiter;
  `detect_front_matter` exposes the format, raw block and body offset
  without parsing (#39). `extract_metadata` is unchanged.
- **Configurable processing**: `ProcessOptions` (required fields, slug
  derivation) and `process_metadata_with`; `process_metadata` keeps the
  `title` + `date` default (#45). The new types are `#[non_exhaustive]`
  so fields can be added without a breaking release (#43, partially:
  the existing `MetadataError` enum is left as is until the consumers in
  the family have moved to this release).
- **Fuzz harness** (`fuzz/`): `fuzz_extract_metadata`,
  `fuzz_extract_meta_tags` and `fuzz_html_escape`, a committed seed
  corpus and a `regressions/` directory replayed on every run. Two
  minutes per target found nothing further after the unescape fix (#52).
- **Miri** runs the lib test suite (`make miri`); the eight tests that
  touch the filesystem are skipped under isolation (#53).
- `#![deny(missing_docs)]`: a public item without documentation is now a
  compile error, and `cargo doc` runs with warnings denied (#34).
- Crates.io metadata: categories are `parsing`, `text-processing`,
  `web-programming`, `data-structures`; `command-line-utilities` is
  gone, the crate ships no binary (#33).
- **`quality.yml`**, a second CI workflow holding the gates the shared
  pipeline does not cover: the 98 % coverage threshold, Miri, the fuzz
  build and corpus replay, the docs lint (markdownlint, codespell,
  REUSE), cargo-vet with an exemption ratchet, and release hygiene
  (version consistency, examples, bench smoke, rustdoc with warnings
  denied). Nothing in this release is enforced only by a local `make`
  target (#56, #52, #53).
- **README rewritten** to the family's structural template (the same
  section order, tone and honesty sections noyalib uses): install,
  requirements, quick start, the two APIs, usage, configuration,
  comparison, measured benchmarks with the host stated, examples, when
  *not* to use it, development, security, documentation, stability
  guarantees and a minimum-toolchain policy rather than a bare number
  (#32, #98 in the family tracker). Every code block in it is a doctest
  that runs in CI; the roadmap tables and unshipped-feature claims are
  gone.
- Repository standard layout: `DEVELOPMENT.md`, `docs/ARCHITECTURE.md`,
  `docs/adr/` with the four decisions the 0.0.5 notes already cited,
  `CODE_OF_CONDUCT.md`, `GOVERNANCE.md`, `SECURITY.md`, `SUPPORT.md`,
  `AGENTS.md`, `CITATION.cff`, `KEYS.asc`, `REUSE.toml` (REUSE 3.3
  compliant, linted), `rust-toolchain.toml`, `.devcontainer/`,
  `.pre-commit-config.yaml`, `.codespellrc`, `.markdownlint.yaml`.
- `scripts/verify-release-versions.sh`: every version-bearing file is
  checked against `Cargo.toml` before a tag exists.
- `supply-chain/`: cargo-vet with trust entries for the same-author
  crates and an exemption baseline the CI ratchet cannot exceed.
- Tests for every `MetadataError::context` arm, the unclosed multi-line
  quote path, non-string leaves in the YAML, TOML and JSON flatteners,
  the DD/MM/YYYY shape checks and slug derivation. Line coverage 94.1% →
  99.2%; what remains uncovered is unreachable by construction.

### Changed (performance)

- **Throughput benchmarks** at 1 KB, 10 KB and 1 MB for
  `extract_metadata`, `extract_meta_tags` and `escape_html`, reported in
  bytes per second so a regression that only shows at scale is visible
  (#49).
- `escape_html` is a single pass with one allocation instead of five
  `replace` walks; output is byte-identical, pinned by a test against
  the old chain (#47).

### Fixed

- **`unescape_html` decoded its own output.** It was a chain of
  `replace` calls, so `&amp;lt;` became `<`: the text `escape_html` had
  just protected was unprotected again by the reverse function. It is
  now a single left-to-right pass that decodes each entity once. Found by
  the new `fuzz_html_escape` target on its seed corpus; the input is kept
  in `fuzz/regressions/`.
- `extract_json_metadata` deserialises straight into a JSON map. The
  text starts with `{`, so "root is not an object" could only be a
  syntax error; the branch that reported it separately was unreachable.

### Removed

- The `advanced_parsing` Cargo feature. It was declared empty and gated
  nothing; enabling it changed no code path. Dropping it is not a
  behaviour change for any consumer.

## [0.0.6] — 2026-07-25

A CI release. No library change.

### Changed

- CI runs the cross-platform matrix (Linux, macOS, Windows) and pins the
  reusable workflows from `sebastienrousseau/pipelines` by commit SHA
  (#68).
- GitHub Actions bumped: `actions/checkout` 7, `upload-pages-artifact`
  5, `deploy-pages` 5.

## [0.0.5] — 2026-06-28

This release opens the post-audit roadmap (v0.0.5 → v0.0.10). v0.0.5 is the
**Foundation Hardening** milestone; the full breakdown lives at
<https://github.com/sebastienrousseau/metadata-gen/milestones>.

### Changed

- **`tokio` feature set trimmed** from `full` to `default-features = false`
  plus `["fs", "io-util", "rt", "macros"]`. The previous `full` opt-in
  dragged `net`, `signal`, `process`, `tokio-macros`, and `parking_lot`
  through every consumer build for the sake of one `read_to_string`. The
  full Tokio bundle is now a `dev-dependency` only, so doc-tests and
  examples still build, but library users no longer pay for it.
- **First-party crates pinned strictly** — `noyalib = "=0.0.8"` and
  `dtt = "=0.0.10"`. Pre-1.0 patch releases from the same maintainer can no
  longer silently break downstream consumers; future bumps go through a
  deliberate `metadata-gen` release. Captured as ADR-004.
- **`[profile.bench]` corrected** — dropped `debug = true` (which defeated
  inliner heuristics and inflated reported latency by ~10–30 %) in favour
  of `debug = "line-tables-only"` with `lto = true`, `codegen-units = 1`,
  `opt-level = 3` to mirror release codegen.
- **Crates.io metadata refresh** — removed the `command-line-utilities`
  category (the crate ships no `[[bin]]`); keyword set rotated to
  `frontmatter`, `yaml`, `toml`, `seo`, `static-site` (the crate name
  `metadata-gen` is implicit and was removed).

### Removed

- **`anyhow` dependency** — declared but never `use`d in `src/`.
- **`tempfile` from `[dependencies]`** — moved to `[dev-dependencies]`; it
  was only referenced by tests and examples.

- **#22** — `scraper` dependency removed. `extract_meta_tags` rebuilt on
  `quick-xml` (already a declared dependency, previously unused). Drops
  the `html5ever` / `selectors` / `cssparser` / `markup5ever` /
  `fxhash` / `phf_generator` / `phf_macros` subtree — roughly 30
  transitive crates — and silences **RUSTSEC-2025-0057** (`fxhash`,
  unmaintained) and **RUSTSEC-2026-0097** (`rand 0.8` unsound via
  `phf_generator`). Both advisory exemptions are deleted from
  `audit.toml` and `deny.toml`; `cargo deny check advisories` will fail
  if either crate ever re-enters the tree. New regression tests cover
  document-order preservation, self-closing syntax, HTML entity
  decoding, malformed-HTML tolerance, and `<meta>` elements missing
  `content`.

### CI / supply chain

- **Local rustdoc workflow** (`.github/workflows/docs.yml`) replaces the
  external `pipelines/docs.yml` reusable workflow. Docs are built with
  `RUSTDOCFLAGS="--cfg docsrs --deny warnings"` and deployed via
  `actions/upload-pages-artifact@v3` + `actions/deploy-pages@v4`. The old
  `gh-pages` branch deploy is retired and the Pages source has been
  switched to "GitHub Actions".
- **`cargo-deny` and `cargo-audit` gating** added to the CI workflow.
  Advisories, licenses, bans, and source allowlists now fail the build on
  any violation.
- **Dependabot config sharpened** — security advisories ship as their own
  PR (not bundled with weekly maintenance), `versioning-strategy` set to
  `increase-if-necessary`, first-party 0.0.x crates (`noyalib`, `dtt`)
  are excluded from automated minor/patch bumps to honour ADR-004.
- **Repo positioning refreshed** — GitHub description rewritten for the
  2026 audit context, topics updated to surface `frontmatter`, `wasi`,
  `sbom`, `supply-chain`, `cargo-deny`, `no-std-friendly`, and the
  static-site-generator audience.

### Docs

- **README rewritten end-to-end** — value-prop, when-to-use, three
  per-format examples, a comparison table vs `gray_matter` /
  `yaml-front-matter` / `matter`, supply-chain section, MSRV policy,
  roadmap table, and a 12-question FAQ. Every code block is a passing
  doc-test under `cargo test --doc`.

### Performance

- **#25** — Hoisted the YAML and TOML front-matter regexes to
  `std::sync::LazyLock<Regex>` statics. Per-call `Regex::new` compile cost
  (~30–50 µs + heap allocation) is eliminated; on a 2024 reference laptop
  `extract_metadata` measures **4.6 µs** (was ~10 µs) and
  `extract_and_prepare_metadata` measures **8.0 µs**, both well under the
  documented 1 s budget.

### Fixed

- **#26** — JSON front-matter detector rewritten on top of
  `serde_json::Deserializer::from_str(...).into_iter::<Value>().next()`.
  The previous non-greedy regex (`^\s*\{\s*(.*?)\s*\}`) silently
  truncated nested objects (`{"author": {"name": "X"}}` lost
  `author.name`) and arrays of objects. Malformed JSON now surfaces a
  `MetadataError::ExtractionError` with the underlying `serde_json`
  message rather than the misleading "No valid front matter found"
  fallback. Three regression tests pin the behaviour.

### Roadmap (still tracked under v0.0.5 milestone)

The remaining items from the audit are tracked as individual issues for
review and acceptance before merge:

- **#27** — wire `cargo-deny` and `cargo-audit` as gating CI checks
  (shipped in the initial v0.0.5 hardening commit).
- **#28** — emit a CycloneDX SBOM and attach it to GitHub Releases.
- **#29** — `cargo-vet` audit imports and exemption documentation.

## [0.0.4] — 2026-06-21

### Changed

- **MSRV bumped to `1.88.0`** (was `1.56.0`), pinned transitively by
  `dtt 0.0.10` → `time 0.3.47` → `time-core =0.1.8` (edition2024). The
  `time` upgrade closes a medium-severity stack-exhaustion DoS
  ([RUSTSEC time advisory](https://rustsec.org/)) and cannot be
  downgraded without re-introducing the vulnerability.
- **`dtt` 0.0.9 → 0.0.10** — pulls in the `time` security fix, optional
  `serde` feature, expanded API (`DateTime::iso_year()`, disambiguated
  timezone codes), and `pastey` migration to close RUSTSEC-2024-0436.
- **`quick-xml` 0.39 → 0.40** — `DecodingReader` BOM auto-detection,
  XML attribute normalization API, and a serde-deserializer
  `unreachable!()` panic fix discovered via libFuzzer.
- **`scraper` 0.23 → 0.27** — bumps `selectors`, `cssparser`,
  `html5ever`, and `indexmap`; no API breakage.
- **`toml` 0.8 → 1.1** — first stable major release. The public API
  surface used here (`toml::Value`, `toml::from_str`,
  `toml::de::Error`) is unchanged.
- **`yaml-rust2` 0.10 → 0.11** — bumps `hashlink` to `0.11`.
- **`criterion` 0.5 → 0.8** (dev) — drop `async-std`, MSRV bump to
  `1.86`, throughput-on-summary plots, alloca-based memory-layout
  randomisation. Bench imports updated to use `std::hint::black_box`
  (criterion's re-export is now deprecated).

### Internal

- `cargo update` refresh of the lockfile to absorb transitive bumps
  (`wasm-bindgen 0.2.125`, `web-sys 0.3.102`, `winnow 1.0.3`,
  `zerocopy 0.8.52`, `toml_datetime 1.1.1`, etc).
- Supersedes dependabot PRs #13, #14, #16, #17, #18, #19.

### Compatibility

- Source-level API surface is unchanged. Library callers only need to
  bump their MSRV to `1.88.0`.

## [0.0.3] — 2026-04-18

### Changed

- Migrated YAML extraction from the hand-rolled `crates/serde_yml`
  shim to `noyalib 0.0.8` (default-features off, `std` feature only).
- Documentation, CI, and CDN URL housekeeping.

## [0.0.2] — Earlier

- See `git log` for pre-CHANGELOG history.

## [0.0.1] — Initial release

- Initial publication of `metadata-gen` to crates.io.

[0.0.5]: https://github.com/sebastienrousseau/metadata-gen/releases/tag/v0.0.5
[0.0.4]: https://github.com/sebastienrousseau/metadata-gen/releases/tag/v0.0.4
[0.0.3]: https://github.com/sebastienrousseau/metadata-gen/releases/tag/v0.0.3
[0.0.2]: https://github.com/sebastienrousseau/metadata-gen/releases/tag/v0.0.2
[0.0.1]: https://github.com/sebastienrousseau/metadata-gen/releases/tag/v0.0.1
