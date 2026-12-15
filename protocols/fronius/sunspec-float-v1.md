# Fronius SunSpec Float Reads

## Scope

This historical GEN24 example records two three-phase float SunSpec chains.
The Fronius evaluator uses standard SunSpec decoders and checks the ordered
wire chain.

## Exact chain geometry

The example with Model 123 has this ordered model sequence:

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

Each pair is `model-id/declared-length`. A different length selects a different
schema revision or remains opaque. The Fronius evaluator also accepts the
sequence with Model 123 omitted. Both sequences include the terminal marker.
The qualification card replays the sequence that includes Model 123.

## Applicability

For the Fronius evaluator on ModbusReg main, the following checks apply.
Common Model 1 must contain manufacturer `Fronius`, model `Symo GEN24 10.0`.
The driver reads and decodes the device regardless of the reported firmware.

The evaluator requires a complete supported wire chain and an admitted
standard three-phase monitoring capability with one Model `113/L60` source.
The [family discovery contract and registry status](sunspec-family-applicability.md#gen24-example-and-registry-status)
describe the separate generic SunSpec path and the pending Fronius discovery
work in ModbusReg #715.

## Read-only result

Decoding either supported chain yields the standard fields that are valid in
Models 1, 113, 120, 121, 122, 123, 160, and 124. Unknown blocks and unknown
fields retain raw extent and provenance.

This read contract describes observations, including Model 121 and Model 124.
Hardware test status records an evidence level.

Executable fixture decoding and negative-overlap proof belong to the consuming
profile registry. This page creates no profile admission by itself.

The bounded read-only experiment, complete-chain negative controls, retained
native evidence, and sanitized expected result are defined in
[`qualification-readiness-v1.md`](qualification-readiness-v1.md).
