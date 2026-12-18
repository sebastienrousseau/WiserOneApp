<!-- SPDX-FileCopyrightText: 2026 Sebastien Rousseau -->
<!-- SPDX-License-Identifier: Apache-2.0 OR MIT -->

# Changelog

All notable changes to WiserOneApp will be documented in this file.

The format is based on Keep a Changelog, and this project adheres to Semantic Versioning.

## [Unreleased]

## [0.0.5] - 2026-12-13

### Added

- `FixedTimestepLoop` deterministic fixed-timestep accumulator with spiral-of-death clamping and interpolation alpha.
- `SlidingWindowCounter` exact sliding-window event counter driven by injectable `UTCClock`.
- WebAssembly (`wasm32-unknown-wasip1`) compile job in CI workflow.

### Fixed

- Removed dead fallback branch in `OneEuroFilter.process` to achieve 100.00% function and line coverage across all `WiserOneApp` modules.

## [0.0.4] - 2026-12-13

### Fixed

- Import `WASILibc` when available in `SeededRandomNumberGenerator`, `SignalFilter`, and `BackoffSchedule` for WebAssembly (`wasm32-unknown-wasip1`) builds.

## [0.0.3] - 2026-12-13

### Added

- `TokenBucket` continuous-refill rate limiter driven by injectable `UTCClock`.
- `BackoffSchedule` exponential retry backoff with `.none`, `.full`, and `.equal` jitter via `SeededRandomNumberGenerator`.
- `ThrottleGate` (leading-edge) and `DebounceWindow` (trailing-edge) pure-Swift flow control primitives.

## [0.0.2] - 2026-12-13

### Added

- `LRUCache` with array-backed intrusive doubly-linked list, count and cost budgeting, optional TTL expiration via `UTCClock`, and `CacheStats` telemetry.
- `SignalFilter` suite: `LowPassFilter`, `HighPassFilter`, and adaptive `OneEuroFilter` (Casiez et al., CHI 2012).
- `RingBuffer` fixed-capacity O(1) circular buffer with `Double.mean()` helper.

## [0.0.1] - 2026-12-13

### Added

- `UTCDay`, `UTCClock`, `SystemUTCClock`, `FixedUTCClock`, and `DailyStreak` using branch-free integer civil-date algorithms and SplitMix64 high-avalanche daily seeds.
- `SeededRandomNumberGenerator` with `Codable` state, domain-separated `fork(domain:)`, unbiased rejection sampling, cached Box-Muller `nextGaussian()`, and `pick(from:)`.
- `StateDigest` with canonical little-endian FNV-1a, length-prefixed UTF-8/byte sequences, canonicalized `Double` sentinels, and 16-char `hexString`.
- `ShuffledBag` Fisher-Yates shuffler with anti-repeat refill boundary guard and validated `Codable` `Snapshot` save/restore.
- `VersionedEnvelope` with FNV-1a checksum verification, typed `EnvelopeError`, and chained forward `SchemaMigration` pipeline.
- L3 repository standards baseline, 100.00% line and function test coverage, hardened GitHub Actions workflows, OpenSSF Scorecard, and Google ClusterFuzzLite integration.
