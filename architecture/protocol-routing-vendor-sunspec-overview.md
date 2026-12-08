# SunSpec Protocol References

This AGPL-3.0 page indexes Helianthus acquisition and qualification contracts.
Implementation-neutral wire references remain separately under CC0-1.0 in
[the protocol directory](../protocols/sunspec/README.md).

- [`sunspec-model-chain-v1.md`](protocol-routing-vendor-sunspec-model-chain-v1.md) defines the
  SunSpec model-chain, retention, and capability-admission contract.
- [`fronius-observed-flavor-v1.md`](protocol-routing-vendor-fronius-observed-flavor-v1.md) records a historical observation.
- [`fronius-observed-flavor-v1-1.md`](protocol-routing-vendor-fronius-observed-flavor-v1-1.md) records a historical observation.
- [`fronius-observed-flavor-v1-2.md`](protocol-routing-vendor-fronius-observed-flavor-v1-2.md)
  records a historical observation. As a qualification record, V1.2 does not
  replace or widen V1 or V1.1.
- [`additional-model-evidence-v1.md`](protocol-routing-vendor-sunspec-additional-model-evidence-v1.md)
  records the FMV3-M7-01 manufacturer-neutral candidate sets and read-only
  admission boundary for later standard-model expansion. The same page records
  the grid-support hand-write surface and the model 703 enter-service voltage
  thresholds.
- [`sunspec-model-chain-v1.md`](protocol-routing-vendor-sunspec-model-chain-v1.md)
  states the multi-register data-encoding rule. Models 708 and 709 refer to
  that rule for their 32-bit writable points.

Each observed flavor is a `tested_on_hardware` record of one model and bounds
nothing. Current reads follow the [Fronius SunSpec float read contract](../protocols/fronius/sunspec-float-v1.md).

The page is an independently authored contract. It does not redistribute
upstream specification text, model files, vendor manuals, or vendor register
tables. Helianthus scheduling, acquisition, vendor applicability, and runtime
activation policy remain under `docs/platform/` and are not relicensed by this
directory.
