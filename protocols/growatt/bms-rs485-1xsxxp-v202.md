# Growatt 1xSxxP ESS BMS RS485 Read-Only Candidate V2.02

## Scope

This contract defines a caller-selected native observation contract for the
Growatt 1xSxxP ESS battery protocol over Modbus RTU. It is a battery-to-inverter
interoperability protocol, not Growatt inverter Protocol II and not SunSpec.

This page permits a bounded offline decoder for an externally supplied,
revision-declared observation. A decoder may retain only fields with an exact,
versioned definition and must retain every other admitted word as opaque.

This page creates no catalog entry, executable detector, automatic runtime
acquisition, telemetry publication, or support claim.

## Exact applicability and revision

Applicability requires one exact, externally declared revision tuple:

- protocol family label `1xSxxP ESS`;
- file revision family `Rev2.01`;
- document header version `V2.0`; and
- cumulative change record through revision `2.02`.

These values are one combined applicability key. They are not interchangeable
version aliases and do not establish an ordering against another Growatt
protocol. No wire register in the admitted read set proves this document
revision.

## Public evidence and source boundary

This contract paraphrases only the identified pages of the inspection-only
source. It does not reproduce its register tables or create a control recipe.

- The revision tuple and cumulative history are bounded by [page 1](https://www.amosplanet.org/wp-content/uploads/2022/04/Growatt_BMS_RS485_protocal_1xSxxP_ESS_V2.02-1.pdf#page=1) and [page 2](https://www.amosplanet.org/wp-content/uploads/2022/04/Growatt_BMS_RS485_protocal_1xSxxP_ESS_V2.02-1.pdf#page=2).
- The Battery ID field treatment is bounded by [page 12](https://www.amosplanet.org/wp-content/uploads/2022/04/Growatt_BMS_RS485_protocal_1xSxxP_ESS_V2.02-1.pdf#page=12).
- The reported group word and two fixed cell blocks are bounded by [page 14](https://www.amosplanet.org/wp-content/uploads/2022/04/Growatt_BMS_RS485_protocal_1xSxxP_ESS_V2.02-1.pdf#page=14) and [page 15](https://www.amosplanet.org/wp-content/uploads/2022/04/Growatt_BMS_RS485_protocal_1xSxxP_ESS_V2.02-1.pdf#page=15).
- The `0x0109` listing and the `0x010C` exclusion are bounded by [page 15](https://www.amosplanet.org/wp-content/uploads/2022/04/Growatt_BMS_RS485_protocal_1xSxxP_ESS_V2.02-1.pdf#page=15); the native per-cell balance mapping is bounded by [page 19](https://www.amosplanet.org/wp-content/uploads/2022/04/Growatt_BMS_RS485_protocal_1xSxxP_ESS_V2.02-1.pdf#page=19) and [page 20](https://www.amosplanet.org/wp-content/uploads/2022/04/Growatt_BMS_RS485_protocal_1xSxxP_ESS_V2.02-1.pdf#page=20).
- The extension fault conditions at `0x0107` and `0x0108` are bounded by [page 18](https://www.amosplanet.org/wp-content/uploads/2022/04/Growatt_BMS_RS485_protocal_1xSxxP_ESS_V2.02-1.pdf#page=18) and [page 19](https://www.amosplanet.org/wp-content/uploads/2022/04/Growatt_BMS_RS485_protocal_1xSxxP_ESS_V2.02-1.pdf#page=19).

The `1xSxxP` label describes this protocol topology.
It does not automatically apply the contract to any commercial battery,
inverter, logger, or later
product merely because that product is branded Growatt, uses RS485, or exposes
FC03.

## Transport and addressing

The transport is Modbus RTU with a default line configuration of 9600 baud,
eight data bits, no parity, and one stop bit. Frames use the standard Modbus
CRC16 wire order. A 200 millisecond response interval is the documented
protocol expectation; an implementation still requires an explicit bounded
operation deadline and must not retry by widening the request.

Only unit addresses 1 through 247 are response-bearing candidates.
Unit 0 is broadcast and is always `NO_SEND`.
A unit is selected explicitly; there is no
unit scan, first-response selection, address fallback, or inferred default.
One request is in flight on one RTU session at a time.

## FC03 read-only boundary

All documented addresses are zero-based PDU offsets. The only admitted
function is FC03 Read Holding Registers. An offline fixture may contain these
bounded base-observation slices:

- offset 0x0001, quantity 7, for bounded firmware and gauge-version context;
- offset 0x000D, quantity 29, for company/generation, capability, status,
  telemetry, warning, topology, and cell-series context;
- offset 0x0100, quantity 12, for the read-only prefix of the 2.02 extension;
  and
- offset 0x010D, quantity 2, for the final read-only extension values before
  the writable calibration range.

Only the typed extension words listed below are decoded. Every other extension
word remains opaque until an exact, versioned field definition establishes its
distinct byte and word encoding. Reserved or unknown fields inside an admitted
slice stay opaque and retain their position.

## Opt-in fixed multi-group diagnostic observation

The base observation remains complete with its four FC03 slices. An opt-in
multi-group diagnostic may be evaluated only after that base observation and
its exact revision tuple qualify. It adds exactly these three FC03 slices, in
this order, to the caller-selected unicast unit. They neither select a battery
nor select a group:

- offset 0x0070, quantity 1, for the reported battery-group ID word;
- offset 0x0071, quantity 16, for the first fixed cell-voltage word block;
- offset 0x0081, quantity 16, for the second fixed cell-voltage word block;

The two cell blocks are exactly 0x0071 through 0x0080 and 0x0081 through
0x0090. They are fixed bounds, not an example from which another group, block,
cell count, offset, or coalesced request may be inferred. Each retained word is
an unsigned native millivolt word for this revision. A decoder preserves the
raw word, offset, and block membership even when it additionally exposes that
fixed unit.

The driver calculates the cell-voltage spread by subtracting the minimum
qualified cell voltage from the maximum across the two cell slices above.
The diagnostic identifies both cells and the spread retains both voltage
words. A missing extremum or a maximum below the minimum yields no spread.
The semantic `storage.cell.voltage_spread` fact requires an inferred
assertion, a derived origin and derivation metadata. Without these, a
valid spread remains available as a native diagnostic.

At offset 0x001F, bits 8 through 13 are the reported Battery ID; bits 14 and
15 are reserved. At offset 0x0070, the whole raw word is the reported
battery-group ID. Neither value is a Modbus unit identifier, an address
selector, a discovery key, or evidence that a request to another battery or
group is permitted. This contract does not assign a broader numeric domain to
the group word.

Offset 0x0109 is a native, revision-scoped balance-state word. Bits 0 through 15 retain the documented per-cell off/on states in native bit order. The raw word remains available with that view; the view does not claim active-balancer actuation, health, control authority, or a meaning for another revision.

Offset 0x010C is excluded from every admitted slice. This contract defines no selector, scan, broadcast, handshake, write, or read-modify-write operation.
Missing, contradictory, malformed, or reserved-bit-invalid identity evidence;
an incomplete diagnostic slice set; or a malformed cell or balance response is
`insufficient_evidence`, with no repeated diagnostic facts and no diagnostic
send. It does not erase qualified base status telemetry.

Offsets 0x0009 through 0x000C contain barcode material and are not read,
retained, or used for identity. A larger coalesced read that includes those
offsets is outside this contract.

## Offline identity tuple

The minimum offline tuple combines all of:

- MCU software version at offset 0x0001;
- BMS company and generation at offset 0x000D;
- battery-pack company and generation at offset 0x000E;
- bounded box or battery topology evidence at offset 0x001F; and
- cell-series count at offset 0x0029.

Company codes, generation values, software version, a readable unit, or one
telemetry value alone are insufficient. The company fields are scoped to this
protocol and are not a global Growatt vendor detector. Barcode, serial number,
and unit address are not independent identity selectors; the complete
revision-declared tuple remains required.

Because the protocol revision is not wire-identifiable, a fixture must declare
the exact revision tuple independently and prove that its decoded identity
fields are coherent with that declaration.

## Pack topology and repeated data

The protocol can describe more than one pack or box by repeated register
regions and pack identifiers. The fixed multi-group diagnostic observation
above does not infer a second pack layout from the first one. Every repeated
region requires an exact extent, an explicit pack identity, duplicate
detection, and a fixture proving the mapping.

Missing, duplicate, changing, or contradictory pack identity is
`insufficient_evidence`. Disappearance does not cause a remaining pack to be
renumbered or to inherit the missing pack's values.

## Values and unknown retention

Each ordinary Modbus register is one 16-bit word. Signedness, scaling, bitfield
meaning, byte order across a field, and multi-register word order come only
from an exact field definition for this revision. They are never copied from
Growatt Protocol II, another BMS protocol, or a nearby address.

Malformed extents, impossible counts, invalid enum or bitfield values, unknown
scales, and unsupported extension fields are retained as bounded opaque words
or reject the candidate. They never become guessed telemetry.

## Typed read-only fields

The typed subset is limited to the fields listed below. It is decoded only
after the complete four-slice base observation and exact revision tuple pass
their existing validation; no individual slice produces a partial typed result.

- `0x0001` and `0x0002` are version byte pairs: the high byte precedes the low
  byte for the MCU and gauge versions, respectively.
- `0x000D` and `0x000E` hold the BMS and battery-pack identity components.
  Company and generation occupy the low and high bytes, respectively, and are
  numeric protocol values rather than a global vendor detector.
- At `0x0013`, the high byte must be zero. Bits 0 and 1 of the low byte give
  the operating state (soft-starting, standby, charging, or discharging).
  Bit 2 independently reports whether the Error byte is valid. Other low-byte
  flags stay in the native word and leave the operating state unchanged.
- SOC is the low byte at `0x0015` and must be in the inclusive range 0 through
  100. Its high byte must be zero. Voltage at `0x0016` is unsigned in 10 mV
  units. Current at `0x0017` is signed two's-complement and uses 10 mA units.
  Temperature at `0x0018` is signed degrees Celsius and must be between -127
  and 127.
- Remaining and full-charge capacity at `0x001A` and `0x001B` are unsigned in
  10 mAh units. Cycle count at `0x001E` is an unsigned 16-bit count.
- The typed extension measurements are `0x0100`, `0x0101`, `0x0102`, `0x0104`,
  `0x0105`, and `0x0106`: charge time in seconds; current-cycle charge capacity
  in 0.1 Ah; average cell voltage in mV; floating pack voltage in 0.1 V; and
  cumulative charge and discharge capacity in 0.1 Ah.
- The typed status conditions come from documented warning bits at `0x0022`,
  fault bits at `0x0107` and `0x0108`, and the separate warning and protection
  bits at `0x0108`. The conditions require an observed word and the
  applicability described below. Undecoded bits in those words, `0x0103`,
  `0x0109` through `0x010B`, and both `0x010D` slice words remain opaque.

The status, capability, topology and condition words remain available at their
native offsets alongside applicable typed fields.
The control and calibration words the document defines are read and published natively.
A bit the document leaves undefined stays opaque and named.
Decoding a field does not by itself send a write.

## Native warning, protection and error conditions

These offsets and bit positions apply only to the exact RS-485 BMS revision
tuple above. They belong to the base FC03 observation for one selected unit
and the same identified pack. Growatt inverter Protocol II and CAN condition
encodings have separate applicability and supply no definitions here.

### Warning

At `0x0022`, each defined warning bit is clear at `0` and present at `1`
within its applicability. Bits 14–15 encode the battery chemistry, with
`00` for lithium iron phosphate, `01` for ternary lithium and `10` for
lithium titanate. The value `11` is reserved and stays opaque.

| Word offset | Bit | Warning when set |
| --- | --- | --- |
| `0x0022` | 0 | Cell voltage too high |
| `0x0022` | 1 | Cell voltage too low |
| `0x0022` | 2 | Pack voltage too high |
| `0x0022` | 3 | Pack voltage too low |
| `0x0022` | 4 | Discharge current too high |
| `0x0022` | 5 | Charge current too high |
| `0x0022` | 6 | Discharge temperature too high |
| `0x0022` | 7 | Discharge temperature too low |
| `0x0022` | 8 | Charge temperature too high |
| `0x0022` | 9 | Charge temperature too low |
| `0x0022` | 10 | MOSFET temperature too high |
| `0x0022` | 11 | Ambient temperature too high |
| `0x0022` | 12 | Ambient temperature too low |
| `0x0022` | 13 | Low pack voltage ahead of shutdown |

The recovery clauses for bits 0–3 name lithium iron phosphate and ternary
lithium only. Recovery for those four warnings on lithium titanate is unknown.
Bits 4–13 have no individual chemistry qualifier. Warning thresholds depend
on the pack.

### Error word

Status word `0x0013` bit 2 marks the Error byte as valid at `1` and invalid
at `0`. The flag leaves the separate operating state in bits 0–1 unchanged.
For example, status words `0x0002` and `0x0006` both report charging, with
the Error validity flag clear and set respectively. The flag description
does not specify how it applies to the upper byte of `0x0014`. Invalid Error
data supplies no condition state.

The recognized range of `0x0014` depends on the BMS company at `0x000D`.
The edition identifies one supplier variant limited to bits 0–10 and
defines bits 0–14 for the
other covered batteries. Its company-code list does not map the supplier
exception to a numeric company code. Bits outside the established applicable
range stay opaque.

| Word offset | Bit | Meaning | State encoding |
| --- | --- | --- | --- |
| `0x0014` | 0 | Discharge overcurrent protection | Polarity unspecified |
| `0x0014` | 1 | Discharge short-circuit protection | Polarity unspecified |
| `0x0014` | 2 | Overvoltage protection | Polarity unspecified |
| `0x0014` | 3 | Undervoltage protection | Polarity unspecified |
| `0x0014` | 4 | Discharge overtemperature protection | Polarity unspecified |
| `0x0014` | 5 | Charge overtemperature protection | Polarity unspecified |
| `0x0014` | 6 | Discharge undertemperature protection | Polarity unspecified |
| `0x0014` | 7 | Charge undertemperature protection | Polarity unspecified |
| `0x0014` | 8 | Soft-start failure | `0` disabled, `1` enabled |
| `0x0014` | 9 | Permanent fault | `0` disabled, `1` enabled |
| `0x0014` | 10 | Cell voltage difference fault | `0` disabled, `1` enabled |
| `0x0014` | 11 | Charge overcurrent protection | Polarity unspecified |
| `0x0014` | 12 | MOSFET overtemperature protection | Polarity unspecified |
| `0x0014` | 13 | Ambient overtemperature protection | Polarity unspecified |
| `0x0014` | 14 | Ambient undertemperature protection | Polarity unspecified |

The protection rows describe recovery but leave the bit values for active and
clear unspecified. Bit 15 has no defined meaning.

### Extended Error and extension fault words

| Word offset | Bit | Condition label |
| --- | --- | --- |
| `0x0024` | 0 | Parallel modules use different switch settings |
| `0x0024` | 1 | Module software versions differ |
| `0x0024` | 2 | Serial number missing |
| `0x0024` | 3 | Module communication interrupted because the primary is missing |
| `0x0024` | 4 | Module communication interrupted because a secondary is missing |
| `0x0108` | 9 | MOSFET overtemperature protection |
| `0x0108` | 10 | MOSFET overtemperature warning |

The `0x0024` labels have no explicit polarity or validity rule. Bits 5–15
are undefined. The extension at `0x0107` bits 0–15 and `0x0108` bits 0–8
reports faults, with `0` normal and `1` fault. At `0x0108`, bit 9 is
`0` normal or `1` protection active and bit 10 is `0` normal or `1`
warning present. Neither bit has a documented chemistry qualifier. These
definitions apply where the respective extension word is available for the
declared revision. Bits 11–15 of `0x0108` are reserved. The separately listed
second-group Error and Warning offsets `0x0044` and `0x0052` are outside
the admitted slices.

| Word offset | Bit | Condition when set |
| --- | --- | --- |
| `0x0107` | 0 | External CAN communication fault |
| `0x0107` | 1 | Internal CAN communication fault |
| `0x0107` | 2 | State of charge too low, first level |
| `0x0107` | 3 | State of charge too low, second level |
| `0x0107` | 4 | Short circuit |
| `0x0107` | 5 | Precharge fault |
| `0x0107` | 6 | External RS-485 communication fault |
| `0x0107` | 7 | Internal serial communication fault |
| `0x0107` | 8 | Fault current to earth |
| `0x0107` | 9 | Front-end chip fault |
| `0x0107` | 10 | Main power supply fault |
| `0x0107` | 11 | Sensor power supply fault |
| `0x0107` | 12 | EEPROM fault |
| `0x0107` | 13 | Real-time clock fault |
| `0x0107` | 14 | Cell missing |
| `0x0107` | 15 | Temperature sample missing |
| `0x0108` | 0 | Pack voltage sampling fault |
| `0x0108` | 1 | Pack current sampling fault |
| `0x0108` | 2 | Load voltage sampling fault |
| `0x0108` | 3 | External flash fault |
| `0x0108` | 4 | Calibration parameter load fault |
| `0x0108` | 5 | Charge MOSFET close fault |
| `0x0108` | 6 | Charge MOSFET open fault |
| `0x0108` | 7 | Discharge MOSFET close fault |
| `0x0108` | 8 | Discharge MOSFET open fault |

The typed native status contract reports each applicable warning, protection
and extension fault when its word was observed. It carries the register, bit,
name, and clear or set value and preserves the original words. The Error validity
flag accompanies the raw Error and Extended Error evidence. It does not
establish polarity, upper-byte validity, or a specific fault state.

For the pack warning and protection projection, a clear selected bit is
insufficient when another named or opaque condition bit in the same word
is set. The driver retains that word as native evidence and withholds the
clear state.

### Evidence for independent status outcomes

A synthetic qualified observation for a lithium iron phosphate pack can have
native word `0x0001` at `0x0022` and native word `0x0200` at `0x0108`.
The first word gives a cell overvoltage warning and the second gives active
MOSFET overtemperature protection. Both conditions can be represented in the
same observation. Clearing either bit changes only the corresponding
condition in this example. It does not establish that the pack is free of
all warnings or protections. These two independently scoped conditions have
storage-pack SemReg rows. The additional named conditions remain native
observations with their own register and bit.

The Warning Code uses wording that can also mean alarm. The edition defines
no independent alarm word or bit. There is no admitted mapping from the
Error, Extended Error or extension fault bits to a separate alarm outcome.
An alarm result needs a revision-scoped definition of its offset, bit,
meaning and active and clear values, or an explicit semantic mapping that
defines those outcomes from applicable native conditions. Until then,
alarm is unknown. Preserve the original words and opaque bits, and derive no
clear state from a missing or invalid word, a zero in an opaque bit, or an
empty condition list.

## Native observation projection

For a qualified observation, a status result must return the selected
unit, revision tuple, and all four exact FC03 slices that formed the bounded
base observation. It must preserve every retained word at its native offset, in
the same slice order, alongside any typed identity, status, or telemetry view.
Typed values supplement the native observation; they do not replace it.

When the opt-in diagnostic qualifies, its result additionally retains its three
exact FC03 slices and the raw words at their native offsets. It is a separate
diagnostic view, not an extension that changes the qualified base status
result. A failed diagnostic evaluation emits no repeated diagnostic facts and
does not erase qualified base status telemetry.

Missing, malformed, or contradictory slices produce no qualified projection.
An admitted observation does not authorize FC05, FC06, FC0F, FC10, FC17, a
private function, broadcast, calibration, or any other write.


## Writes and controls

FC10 Preset Multiple Registers, address allocation, handshake writes, force
charge, protection settings, calibration, BMS control, and every field marked
W or WR require an exact operation contract that names function, address,
payload encoding, preconditions, and terminal response. This page enumerates
no such command, so it constructs none.

Offset 0x010C and offsets 0x010F through 0x0161 are control and calibration
words. They are read and published natively, and a bit the document leaves
undefined stays opaque and named. FC05, FC06, FC0F, FC10, FC17, private
functions, and broadcast are not fallback operations.

## Decoder and runtime boundary

A bounded decoder is permitted only for an externally declared
revision tuple, one explicitly selected unicast unit, and the exact FC03 slices
listed above. Runtime observations retain the selected unit, transport context, and exact FC03 slices. Public fixtures use synthetic values and do not publish installation data.
Every decoded field needs an exact versioned
byte-order, word-order, signedness, and scaling definition; otherwise it stays
opaque. Repeated-pack data requires an exact extent and explicit pack identity;
without those, no repeated fact is emitted.

No bounded decoder creates catalog registration, executable detection,
automatic runtime admission, telemetry publication, or a support claim. A
synthetic identity assembled from the document is not a substitute for a
separately qualified identity decision.

## Collision and failure behavior

An observation that also satisfies Growatt Protocol II, SunSpec/Fronius, or a
Huawei family is ambiguous and produces no match. Registration order, vendor
name, unit address, score, or first response never selects a winner.

Timeout, CRC failure, exception, malformed length, unsupported revision,
partial tuple, unknown company/generation, repeated-pack inconsistency, or
encoding uncertainty produces `insufficient_evidence`, no send, and no partial
publication.
