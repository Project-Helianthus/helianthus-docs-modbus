# Fronius SunSpec Qualification Readiness V1

## Scope and evidence state

This procedure covers offline replay and operator-approved read-only runs.
The qualification card uses the exact GEN24 example as its regression case.
Common Model 1 must contain manufacturer `Fronius`, model `Symo GEN24 10.0`.
The driver reads and decodes the device regardless of the reported firmware.

The Fronius evaluation requires an admitted standard three-phase SunSpec
monitoring capability and a supported ordered wire chain. Documented support is
declared from the SunSpec Common model identity. A hardware test of an
operator-owned installation is recorded as `tested_on_hardware` and conditions nothing.

The [family discovery contract and registry status](sunspec-family-applicability.md#gen24-example-and-registry-status)
describe the separate generic SunSpec path and the pending Fronius discovery
work in ModbusReg #715. A card mismatch records a replay outcome. Capability
discovery evaluates the actual addressed chain and its native evidence.

## Qualification card

The card identity is
`sunspec.qualification.fronius.gen24.float.readonly@1.0.0`. It permits only FC03
holding-register reads to Unit Identifier 1 beginning at PDU offset 40000.
The initial base-candidate set is exactly `[40000]`; the maximum chain is 512
words and 64 model occurrences; and each individual read is bounded by the
protocol acquisition adapter to at most 125 words. A caller supplies endpoint
and capture identity, which must remain consistent across the complete chain.

The card requires this ordered chain:

```text
1/65
113/60
120/26
121/30
122/44
123/24
160/88
124/24
ffff/0
```

The terminal marker is part of the required result. The Fronius evaluator
also accepts the chain without Model 123. The card's `Qualify` requires
the exact chain shown above and replays its exact acquisition plan.
Every valid decoded fact of the admitted models is eligible for semantic mapping.

## Complete-chain replay matrix

Every row begins at the acquisition adapter and uses source-backed logical
views. Classification happens only after the terminal marker is accepted.

| Case | Required result |
| --- | --- |
| Matching Common identity and exact card chain on any reported firmware | admit the standard capability and retain the complete observation |
| Matching Common identity and the complete example without Model 123 | the Fronius evaluator may match; the card rejects the chain |
| Structurally valid unknown model | retain the opaque occurrence, raw words, order, and source spans; generic capability may remain admitted; reject the unsupported Fronius wire chain |
| Duplicate known model | retain each occurrence separately; reject the unsupported Fronius wire chain |
| Known model with an unsupported length | retain it as `unsupported_length`; reject the unsupported Fronius wire chain |
| Zero model length, nonzero terminal length, extent overflow, or contradictory source range | fail the chain terminally and produce no qualification observation |
| Missing payload chunk or terminal chunk | remain incomplete and produce no qualification observation |
| Unavailable sentinel in a required Model 113 fact | retain the raw value; reject the required monitoring capability |
| Different manufacturer or model | generic standard capability may remain admitted; reject the Fronius Common identity |
| Different Unit Identifier, write function, or mixed capture provenance | reject the qualification card |

Unknown or duplicate occurrences must never be discarded merely to make the
wire chain match. A missing chunk must never be inferred from a later
chunk, padded, or converted into a partial positive result.

## Typed native facts and retention

The following facts were observed on hardware. Every valid decoded fact of the admitted models is eligible for semantic mapping:

- `inverter.ac.current.total`
- `inverter.ac.current.phase_a`
- `inverter.ac.current.phase_b`
- `inverter.ac.current.phase_c`
- `inverter.ac.voltage.phase_a`
- `inverter.ac.voltage.phase_b`
- `inverter.ac.voltage.phase_c`
- `inverter.ac.power.active`
- `inverter.ac.frequency`
- `inverter.ac.energy_lifetime`
- `inverter.temperature.cabinet`
- `inverter.operating_state`
- `inverter.events.1`
- `inverter.events.2`

Each fact must have its declared unit, a valid non-sentinel value, and exact
source evidence. This list is a candidate boundary for a later semantic owner;
it is not a promotion or publication decision. All model words, including
unlisted fields and unavailable values, remain available as native raw evidence.
The qualification observation also retains occurrence order, decoder key or
opaque disposition, source spans, logical-view words, function, table, unit,
connection and transport generation, poll generation, deadline identity, and
authorization scope.

## Sanitized expected result

A successful synthetic replay has status `OFFLINE_REPLAY_MATCH`, the generic
three-phase monitoring capability, the matched ordered wire chain,
candidate field identifiers, and retained-evidence markers for
`raw_words`, `occurrence_order`, `source_spans`, and
`logical_view_provenance`. The current card lists the fourteen recorded
monitoring fields first, followed by optional apparent power, reactive
power and line-to-line voltages, then the four Model 160 candidates for
DC energy, voltage, current and power.

Documented support is declared from the SunSpec Common model identity. A hardware test of an operator-owned installation is recorded as `tested_on_hardware` and conditions nothing. Every valid decoded fact of the admitted models is eligible for semantic mapping.

Synthetic values and identifiers are test data only. A public expected result
contains no installation endpoint, serial number, account, private capture, or
device fingerprint.

## Failure and requalification boundary

An offline match proves the decoder, acquisition adapter, qualification card,
and evidence retention are ready for a bounded read-only hardware experiment.
It does not prove a currently reachable device, live qualification, a gateway integration, consumer output, or successful physical qualification.

Identity mismatches, unsupported wire chains and unavailable required facts
fail their respective checks. Any real device access
requires a concrete operator-approved procedure at action time. This contract
defines no write, control, configuration, or safety-relevant operation.
