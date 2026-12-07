# Modbus Protocol References

This AGPL-3.0 page indexes Helianthus acquisition and qualification contracts.
Implementation-neutral wire references remain separately under CC0-1.0 in
[the protocol directory](../protocols/modbus/README.md).

- [`modbus-phase-one-wire-v1.md`](../protocols/modbus/modbus-phase-one-wire-v1.md) defines the
  public wire contract used by the first Helianthus Modbus implementation.
- [`../sunspec/sunspec-model-chain-v1.md`](protocol-routing-vendor-sunspec-model-chain-v1.md)
  defines the Helianthus SunSpec model-chain and capability
  contract consumed above Modbus transport.
- [`../sunspec/fronius-observed-flavor-v1.md`](protocol-routing-vendor-fronius-observed-flavor-v1.md)
  records an earlier Fronius observation. Current reads follow the
  [Fronius SunSpec float read contract](../protocols/fronius/sunspec-float-v1.md).
- [`growatt-candidate-evidence-v1.md`](protocol-routing-vendor-growatt-candidate-evidence-v1.md)
  records a proprietary Growatt Modbus candidate without claiming SunSpec or
  profile admission.
- [`huawei-gateway-candidate-evidence-v1.md`](protocol-routing-vendor-huawei-candidate-evidence-v1.md)
  separates SmartLogger, S-Dongle, and EMMA as independent first-class
  evidence candidates with fail-closed overlap rules.

Helianthus scheduling, abandonment, provenance, profile, and qualification
policy remains under `docs/platform/` and is not relicensed by this directory.
The [Fronius SunSpec phase-one evidence packet](../docs/platform/fronius-sunspec-evidence-v1.md)
is an AGPL platform-policy artifact; it independently summarizes sources and
does not relicense the separate CC0 wire references.

## Retained Huawei PV child samples

A failed child refresh can leave a previously acquired PV value readable. The
retained child fact stays `available` and carries stored freshness `stale`
with reason `native.huawei.child_stale`. The value and receipt belong to the
successful acquisition. A healthy sibling publishes its own new observation.
SemReg evaluates availability and freshness using the original receipt and the
configured policy, so a recently retained value can still evaluate as fresh.

This is Helianthus projection behavior. The frozen releases contain matching
public snapshot evidence for
[S-Dongle](https://github.com/Project-Helianthus/helianthus-docs-semantic/blob/ef525d2a166000be1321ae111dfe46195d687a89/acceptance/vectors/current/sessions/modbus/dongle-tcp/output.json)
and
[SmartLogger](https://github.com/Project-Helianthus/helianthus-docs-semantic/blob/ef525d2a166000be1321ae111dfe46195d687a89/acceptance/vectors/current/sessions/modbus/logger-tcp/output.json).
The rule applies to PV child samples. Plant and native provider outcomes keep
their existing contracts.

## Application requirements kept out of the CC0 lane

The two opt-in Modbus TCP framing modes are the transport contract for the
Helianthus Modbus TCP transport, written for logger-class devices. The CC0
page records the framing behavior and does not name that transport contract.

The Tesla Gen3 current-limit rules are Helianthus operation requirements, and
the Gen3 read-path acquisition rules are Helianthus lifecycle requirements.
Neither sentence is an additional observation of firmware behavior.

Malformed encodings and duplicate documented singular members of a Gen3 HSC
body are rejected by Helianthus decoder policy. The CC0 body contract retains
unknown members as raw evidence and states the rejection without this policy
name.
