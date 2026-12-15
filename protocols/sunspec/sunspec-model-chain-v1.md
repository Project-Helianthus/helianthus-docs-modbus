# SunSpec Model-Chain Wire Reference V1

This reference records SunSpec wire structure and the evidence needed to
interpret a retained occurrence. It summarizes the Apache-2.0 `sunspec/models`
catalog independently.

## Model occurrences

A SunSpec model occurrence has a model ID, declared length, header offset and
payload offset. The following standard shapes are relevant to the observed
catalog: Common `1/L66` and compatibility shape `1/L65`; inverter integer
models `101`, `102`, `103` at `L50`; FLOAT models `111`, `112`, `113` at
`L60`; `120/L26`, `121/L30`, `122/L44`, `123/L24`, and `124/L24`.

Model `160` has declared length `8 + 20 * N`, where `N` is its reported group
count. A reader can retain an unknown model occurrence when its declared extent
is in bounds. A known model with a different length is a distinct wire shape;
it must not be decoded as an ID-only match.

## Chain framing

The SunSpec signature precedes the Common Model. Model occurrences are ordered,
not a set: duplicate and unknown IDs retain their ordinal and raw words. The
terminal marker is `FFFF/0`. A valid structural walk has nonzero lengths before
that marker, checked extent arithmetic, no overrun, and no trailing words after
the marker. Raw words are big-endian Modbus register words.

These rules preserve a received wire structure. They do not establish device
support, acquisition policy, typed decoding, capability admission, or write
behavior.

## Validating retained occurrences

Validate the wire chain from the signature through `FFFF/0`. Derive each
successor header from the actual declared length. Check the header and payload
offsets and require exact coverage by source spans in register order. Check raw
words against their retained logical views, including the chain's signature and
terminator evidence. A gap, overlap, out-of-range extent, missing terminator or
contradictory register evidence invalidates the chain.

For a retained read observation, verify the physical response and its logical
slice agree on the register range and words. All views must agree on endpoint,
unit, connection, transport and transport generation, authorization scope,
poll generation and deadline identity. The requested and returned function and
table must match FC03 holding-register acquisition for this read path. Derive
the sample identity from the shared nonzero poll generation and deadline
identity. Keep the 125-word maximum for each FC03 request independent of the
chain's total word budget.

An occurrence's wire key is its model ID and declared length. A decoder key
adds the schema revision. Validate a claimed decoder key against that
occurrence's wire key, assigned revision and applicable registered decoder.
Occurrences in one chain can use different schema revisions. Validate each key
before decoding and reject an inconsistent or unsupported claimed key. A
structurally valid block with no applicable decoder stays opaque with its ID,
length, ordinal, raw words and source spans. Preserve duplicate IDs as separate
occurrences, so capability evaluation can detect ambiguous sources.

An applicable decoder describes a block's fields. Family qualification also
requires a valid device identity and supported monitoring facts with specific
source occurrences. For the Fronius example and the planned mixed-revision
correction, see the
[family applicability contract](../fronius/sunspec-family-applicability.md) and
[qualification readiness contract](../fronius/qualification-readiness-v1.md#managed-family-observations).

## References

- [Fronius family discovery tracking, ModbusReg #714](https://github.com/Project-Helianthus/helianthus-modbusreg/issues/714)
- [Merged Fronius layout discovery, ModbusReg #717](https://github.com/Project-Helianthus/helianthus-modbusreg/pull/717)
- [Planned managed walk and qualification corrections, ModbusReg #719](https://github.com/Project-Helianthus/helianthus-modbusreg/issues/719#issuecomment-7742234184)
