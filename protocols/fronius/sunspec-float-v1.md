# Fronius SunSpec Float Reads

## Scope

This historical GEN24 example records two three-phase float SunSpec chains.
The ordered sequences are regression references for the example.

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

Each pair is `model-id/declared-length`. A different length selects another
supported shape or remains opaque. The historical Fronius evaluator also
accepted the sequence with Model 123 omitted. Both sequences include the
terminal marker. The qualification card replays the sequence that includes
Model 123.

## Applicability

For the replay card, the following identity checks apply.
Common Model 1 must contain manufacturer `Fronius`, model `Symo GEN24 10.0`.
The driver reads and decodes the device regardless of the reported firmware.

The card requires an admitted standard three-phase monitoring capability with
one Model `113/L60` source and the complete ordered sequence above. Its
512-word chain budget applies to that replay. ModbusReg main after #717 finds
family monitoring from the actual addressed chain and allows integer and float
layouts under the [family applicability contract](sunspec-family-applicability.md).
The reported Common version remains native evidence. Apply a documented
firmware floor only to the feature and device or interface bundle it covers.

The [managed family observation contract](qualification-readiness-v1.md#managed-family-observations)
describes the current TCP walk budget and the planned #719 corrections for the
longer GEN24 US image and the separate short mixed-revision excerpt. These
examples serve as regression cases. Family qualification uses the addressed
device's own chain.

## Read-only result

Decoding either example chain yields the standard fields that are valid in
Models 1, 113, 120, 121, 122, 123, 160, and 124. Unknown blocks and unknown
fields retain raw extent and provenance. Catalog entries describe how to
interpret applicable data. Hardware capabilities require evidence from the
addressed device and the applicable family documentation.

This read contract describes observations, including Model 121 and Model 124.
Hardware test status records an evidence level.

Executable fixture decoding and negative-overlap proof belong to the consuming
profile registry. This page creates no profile admission by itself.

The bounded read-only experiment, complete-chain negative controls, retained
native evidence, and sanitized expected result are defined in
[`qualification-readiness-v1.md`](qualification-readiness-v1.md).
