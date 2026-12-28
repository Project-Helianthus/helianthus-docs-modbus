# Growatt Protocol II Read-Only Candidate V1

## Scope

This profile defines the native Growatt Modbus RTU Protocol II v1.24 TL3-X
read profile for the MAX, MID, and MAC families, using holding and input
ranges 0 through 249. It is a native Growatt map, not SunSpec.

A caller selects the family MAX, MID, or MAC for a configured endpoint and
unit. The driver then reads input words 0 through 249 in two FC04 reads of 125
words, at offsets 0 and 125, decodes them, and publishes the inverter. No
protocol version is selected.

Automatic matching has no result, because the document has no map of device
types.

## Transport and addressing

The candidate uses Modbus RTU with addressed units 1 through 254. Unit 0 is
broadcast and is forbidden for read operations. The managed driver accepts a
configured unit from 1 through 247. Each register is one 16-bit word. Requests
use FC03 for holding registers and FC04 for input registers. FC06 and FC16 are
outside this read-only profile.

Register addresses are zero-based PDU offsets. Register and multi-register
numeric values are big-endian. ASCII fields preserve exact register extent and
remove only terminal NUL or space padding.

## Identity tuple

An offline candidate fixture must contain one coherent FC03 snapshot with:

- offsets 9 through 14, six words, for primary and control firmware text;
- offsets 23 through 27, five words, for native serial text;
- offset 43, one word, for the device type code;
- offsets 82 and 83, two words, for the model-letter build tuple; and
- offset 88, one word, for the Modbus protocol version.

Manufacturer text, unit readability, one firmware field, or register range
alone is insufficient.

The FC03 observation is raw native candidate evidence. It accepts only a
fixture declared as Protocol II v1.24 TL3-X MAX/MID/MAC whose FC03 fields agree
with the caller-selected identity profile. It does not itself match a family.
Unknown device type, malformed ASCII, a protocol value outside the selected
schema, or disagreement among identity fields remains `insufficient_evidence`
for automatic matching.

The configured profile does not need this observation, and the managed driver
does not read it at start. A decode without it carries no identity and reports
automatic qualification as `unknown`. Where FC03 evidence from the configured
unit is supplied and names another family, or other source-backed evidence
places the endpoint outside the selected family, admission is refused. Evidence
from another unit is ignored. The managed factory's proposed
`protocol_ii.identity` option takes such an observation from the host.

Automatic matching has no result (`NO_ADMISSIBLE_PROFILE`), because the
document has no map of device types. No device-type word and no
protocol-version word selects a family.

The public constructor of the applicability value admits one configured
selection of MAX, MID, or MAC with a unit from 1 through 254. It refuses an
empty or other family, unit 0 or 255, and contrary identity evidence. The zero
applicability value admits nothing. The inspected manual identifies the TL3-X
MAX/MID/MAC family and register range, but its revision `1.24` is not treated
as a device-reported protocol-register value. Before an automatic match is
possible, an owning source must establish one exact device-type, model-build,
and protocol-value tuple tied to the FC04 schema.

## Native identity capability

A qualified runtime identity contains the selected family, unicast unit,
normalized firmware text, native serial text, device type code, the two-word
model-build pair, Modbus protocol version, and the five exact FC03 identity
slices in their declared order. Each field comes from the exact identity tuple
above; it is not inferred from a related Growatt family.

The runtime API may carry its configured endpoint and transport context with
this native observation. Public documentation and fixtures use synthetic
identity values and do not publish installation-specific identifiers, captures,
or endpoint coordinates. A failed tuple gate produces no partial identity
projection.

## Native identity projection

A qualified identity result returns the selected family, unicast
unit, normalized firmware text, native serial text, device type code,
model-build pair, protocol version, and the five exact FC03 identity slices as
`native_identity` without a redaction marker or a substitute digest. Each field
retains its native tuple position and is not inferred from a related Growatt
family, unit, or firmware selection.

An incomplete, conflicting, or unsupported identity tuple produces no partial
identity projection. The identity projection does not authorize an FC06, FC16,
or other write.

The enumerated operations are FC03 identity acquisition and the two FC04 input
reads. This contract does not define an FC06 or FC16 control operation, so no
control command is constructed from it. A later exact operation contract may
add command construction and fake execution without making a real-device write
automatic.

## FC04 monitoring foundation

With a configured family of MAX, MID, or MAC, the public FC04 decoder and
observer produce typed telemetry. The observer makes two FC04 reads of 125
words. The managed driver makes both at start and publishes the inverter.
The live FC04 record uses offset 0 and width_words=250 for words 0 through 249, acquired through FC04 0/125 and 125/125 in address order. An explicit endpoint and family selection of a documented TL3-X MAX, MID, or MAC family activates that configured profile, and the same evidence without a selection gives no automatic match. Word 113 keeps the MAX real power percent and the Storage Power daily AC-charge energy low word, and the raw observation is retained when the device qualifier is absent, inapplicable, or matches more than one interpretation. Word 125 keeps the PID and MAX HV Flyspan alternatives, and the raw observation is retained when the device qualifier is absent, inapplicable, or matches more than one interpretation. Word 939 is a source-table fact only and the live FC04 record is exactly two blocks. For n = 1 through 8 only, PV input n uses unsigned word 3 + 4(n-1) for voltage, unsigned word 4 + 4(n-1) for current, and the unsigned high/low pair starting at 5 + 4(n-1) for power. Holding register 43 is the device-type field and holding register 88 is the reported protocol-version field. The manufacturer uses 207 as an example of reported V2.07. Edition v1.24 is the document revision. The identified edition gives no numeric device-type and version map to that family schema, and that gap stays named. Words 35 through 38 keep their native AC and grid meanings and never serve as PV9. Temperature word 93 is the inverter temperature at 0.1 degrees Celsius. PV9 words 875 through 878 are source-only outside the 250-word live record.

The decoder applies the selected family to the rows that name a device
qualifier. With MAX it types word 113 as the real output power percent; with
MID or MAC the word stays raw. None of the three families selects the Storage
Power, SPA, PID, or MAX HV flyspan qualifier, so words 108, 109, 116 through
120, and 125 through 140 stay raw. Word 93 is read as an unsigned word, because
the document states no signedness.

The decode is all or nothing. Wrong function,
offset, word count, table/provenance, timeout, Modbus exception, missing
admission, identity/applicability mismatch, malformed response, or an unlisted
inverter-state value yields no typed record. The earlier frozen fixture covered
zero-based offsets 0 through 58 inclusive (59 words). The frozen 0 through 58
fixture remains historical evidence and supplies no current admissible record
width. Words without a typed value stay native raw words.

Multiword values below are unsigned 32-bit integers, high word first. The
manual does not state a sentinel for these rows, so this contract invents none.
The decoder gives these values as named fields. It also gives PV inputs 1
through 8, the inverter temperature, and the further readings, codes, and flags
of the input register source table below.

| Offset(s) | Native fact | Width and scale | Typed result |
| --- | --- | --- | --- |
| 0 | inverter run state | one unsigned word; only 0, 1, 3 | waiting, normal, fault |
| 1-2 | aggregate PV input power | unsigned 32-bit, high word first, 0.1 W | watts |
| 35-36 | aggregate output power | unsigned 32-bit, high word first, 0.1 W | watts |
| 37 | grid frequency | one unsigned word, 0.01 Hz | hertz |
| 38, 39 | phase 1 grid voltage and output current | one unsigned word each, 0.1 V and 0.1 A | volts and amperes |
| 42, 43 | phase 2 grid voltage and output current | one unsigned word each, 0.1 V and 0.1 A | volts and amperes |
| 46, 47 | phase 3 grid voltage and output current | one unsigned word each, 0.1 V and 0.1 A | volts and amperes |
| 53-54 | generated energy today | unsigned 32-bit, high word first, 0.1 kWh | kWh |
| 55-56 | generated energy total | unsigned 32-bit, high word first, 0.1 kWh | kWh |
| 57-58 | total work time | unsigned 32-bit, high word first, 0.5 s | seconds |

The managed driver publishes the aggregate PV input power, the aggregate AC
output power, the grid frequency, the generated energy of today and in total,
the inverter temperature, the run state, the voltage and current of the three
phases, and the voltage, current, and power of PV inputs 1 through 8. The other
decoded values and the raw words stay in the native observation.

The symbol of each run state and the relations between the PV system, the
inverter, its DC inputs and its phases are in the evidence matrix, under
[run state symbols](protocol-ii-source-profile-matrix-v1.md#run-state-symbols)
and
[PV resource associations](protocol-ii-source-profile-matrix-v1.md#pv-resource-associations).
The short symbol token and these relations are proposed publication
requirements, not delivered behavior.

The managed factory's proposed `registers.points` member states the validity of
each word, and the unit and scale of each reading, beside the unchanged raw
words. A zero reading is valid, because the manual states no sentinel. A zero in
word 141 is invalid as a PID working status, because the documented statuses are
1, 2 and 3.

### Monitoring feature inventory

The exhaustive source and requested-field disposition is in the
[Growatt Protocol II source and profile evidence matrix](protocol-ii-source-profile-matrix-v1.md).
The configured profile is the typed profile for MAX, MID, and MAC. It does not
close the broader `NATIVE-07-GROWATT-II` monitoring feature.

## Input register source table

This is the v1.24 input-register source table for words 0 through 249 and for the later PV and string group the same section places at words 875 through 999. Each register is one 16-bit word. A row is unsigned unless the table states a signed range or a signed 32-bit pair. A bit or code the document leaves undefined stays opaque and named. Live DD06 telemetry decodes a documented row only when every word of that row is inside the actual 0 through 249 record. The last column states what the driver gives with a configured family: `typed` is a value or code from the type and scale of the row, `bit flags` is one value per documented bit, `raw` keeps the native word without a typed value, and `not read` is outside the two reads. BB03 string reading uses the same native scales: string voltage is an unsigned word at 0.1 V and string current is a signed word at 0.1 A. PV inputs 1 through 8 are unsigned. Temperature word 93 is the inverter temperature at 0.1 degrees Celsius, and its signedness is not stated. Words 35 through 38 keep their AC and grid meanings and never serve as PV9. PV9 words 875 through 878 and word 939 are source-only and supply neither a live field nor another request. Where a word has more than one device qualifier, or the qualifier is absent or inapplicable, the raw word is kept and neither meaning is selected. Groups after word 999, including the storage group that starts at word 1000, are further source groups and are not rows of the live record.

| Word | Native fact | Type and scale | Qualifier | Record | Driver with MAX, MID or MAC |
| --- | --- | --- | --- | --- | --- |
| 0 | inverter run state | one unsigned word | 0 waiting; 1 normal; 3 fault | live | typed; any other code yields no telemetry record |
| 1-2 | aggregate PV input power | unsigned 32-bit, high word first, 0.1 W | reading | live | typed |
| 3 | PV input 1 voltage | one unsigned word, 0.1 V | PV input 1 through 8 only | live | typed |
| 4 | PV input 1 current | one unsigned word, 0.1 A | PV input 1 through 8 only | live | typed |
| 5-6 | PV input 1 power | unsigned 32-bit, high word first, 0.1 W | PV input 1 through 8 only | live | typed |
| 7 | PV input 2 voltage | one unsigned word, 0.1 V | PV input 1 through 8 only | live | typed |
| 8 | PV input 2 current | one unsigned word, 0.1 A | PV input 1 through 8 only | live | typed |
| 9-10 | PV input 2 power | unsigned 32-bit, high word first, 0.1 W | PV input 1 through 8 only | live | typed |
| 11 | PV input 3 voltage | one unsigned word, 0.1 V | PV input 1 through 8 only | live | typed |
| 12 | PV input 3 current | one unsigned word, 0.1 A | PV input 1 through 8 only | live | typed |
| 13-14 | PV input 3 power | unsigned 32-bit, high word first, 0.1 W | PV input 1 through 8 only | live | typed |
| 15 | PV input 4 voltage | one unsigned word, 0.1 V | PV input 1 through 8 only | live | typed |
| 16 | PV input 4 current | one unsigned word, 0.1 A | PV input 1 through 8 only | live | typed |
| 17-18 | PV input 4 power | unsigned 32-bit, high word first, 0.1 W | PV input 1 through 8 only | live | typed |
| 19 | PV input 5 voltage | one unsigned word, 0.1 V | PV input 1 through 8 only | live | typed |
| 20 | PV input 5 current | one unsigned word, 0.1 A | PV input 1 through 8 only | live | typed |
| 21-22 | PV input 5 power | unsigned 32-bit, high word first, 0.1 W | PV input 1 through 8 only | live | typed |
| 23 | PV input 6 voltage | one unsigned word, 0.1 V | PV input 1 through 8 only | live | typed |
| 24 | PV input 6 current | one unsigned word, 0.1 A | PV input 1 through 8 only | live | typed |
| 25-26 | PV input 6 power | unsigned 32-bit, high word first, 0.1 W | PV input 1 through 8 only | live | typed |
| 27 | PV input 7 voltage | one unsigned word, 0.1 V | PV input 1 through 8 only | live | typed |
| 28 | PV input 7 current | one unsigned word, 0.1 A | PV input 1 through 8 only | live | typed |
| 29-30 | PV input 7 power | unsigned 32-bit, high word first, 0.1 W | PV input 1 through 8 only | live | typed |
| 31 | PV input 8 voltage | one unsigned word, 0.1 V | PV input 1 through 8 only | live | typed |
| 32 | PV input 8 current | one unsigned word, 0.1 A | PV input 1 through 8 only | live | typed |
| 33-34 | PV input 8 power | unsigned 32-bit, high word first, 0.1 W | PV input 1 through 8 only | live | typed |
| 35-36 | aggregate AC output power | unsigned 32-bit, high word first, 0.1 W | AC and grid; never a PV9 word | live | typed |
| 37 | grid frequency | one unsigned word, 0.01 Hz | AC and grid; never a PV9 word | live | typed |
| 38 | phase 1 grid voltage | one unsigned word, 0.1 V | AC and grid; never a PV9 word | live | typed |
| 39 | phase 1 output current | one unsigned word, 0.1 A | AC and grid; never a PV9 word | live | typed |
| 40-41 | phase 1 apparent power | unsigned 32-bit, high word first, 0.1 VA | reading | live | typed |
| 42 | phase 2 grid voltage | one unsigned word, 0.1 V | three-phase | live | typed |
| 43 | phase 2 output current | one unsigned word, 0.1 A | three-phase | live | typed |
| 44-45 | phase 2 apparent power | unsigned 32-bit, high word first, 0.1 VA | three-phase | live | typed |
| 46 | phase 3 grid voltage | one unsigned word, 0.1 V | three-phase | live | typed |
| 47 | phase 3 output current | one unsigned word, 0.1 A | three-phase | live | typed |
| 48-49 | phase 3 apparent power | unsigned 32-bit, high word first, 0.1 VA | three-phase | live | typed |
| 50 | line voltage RS | one unsigned word, 0.1 V | line voltage | live | typed |
| 51 | line voltage ST | one unsigned word, 0.1 V | line voltage | live | typed |
| 52 | line voltage TR | one unsigned word, 0.1 V | line voltage | live | typed |
| 53-54 | generated energy today | unsigned 32-bit, high word first, 0.1 kWh | reading | live | typed |
| 55-56 | generated energy total | unsigned 32-bit, high word first, 0.1 kWh | reading | live | typed |
| 57-58 | total work time | unsigned 32-bit, high word first, 0.5 s | reading | live | typed |
| 59-60 | PV input 1 energy today | unsigned 32-bit, high word first, 0.1 kWh | PV input 1 through 8 | live | typed |
| 61-62 | PV input 1 energy total | unsigned 32-bit, high word first, 0.1 kWh | PV input 1 through 8 | live | typed |
| 63-64 | PV input 2 energy today | unsigned 32-bit, high word first, 0.1 kWh | PV input 1 through 8 | live | typed |
| 65-66 | PV input 2 energy total | unsigned 32-bit, high word first, 0.1 kWh | PV input 1 through 8 | live | typed |
| 67-68 | PV input 3 energy today | unsigned 32-bit, high word first, 0.1 kWh | PV input 1 through 8 | live | typed |
| 69-70 | PV input 3 energy total | unsigned 32-bit, high word first, 0.1 kWh | PV input 1 through 8 | live | typed |
| 71-72 | PV input 4 energy today | unsigned 32-bit, high word first, 0.1 kWh | PV input 1 through 8 | live | typed |
| 73-74 | PV input 4 energy total | unsigned 32-bit, high word first, 0.1 kWh | PV input 1 through 8 | live | typed |
| 75-76 | PV input 5 energy today | unsigned 32-bit, high word first, 0.1 kWh | PV input 1 through 8 | live | typed |
| 77-78 | PV input 5 energy total | unsigned 32-bit, high word first, 0.1 kWh | PV input 1 through 8 | live | typed |
| 79-80 | PV input 6 energy today | unsigned 32-bit, high word first, 0.1 kWh | PV input 1 through 8 | live | typed |
| 81-82 | PV input 6 energy total | unsigned 32-bit, high word first, 0.1 kWh | PV input 1 through 8 | live | typed |
| 83-84 | PV input 7 energy today | unsigned 32-bit, high word first, 0.1 kWh | PV input 1 through 8 | live | typed |
| 85-86 | PV input 7 energy total | unsigned 32-bit, high word first, 0.1 kWh | PV input 1 through 8 | live | typed |
| 87-88 | PV input 8 energy today | unsigned 32-bit, high word first, 0.1 kWh | PV input 1 through 8 | live | typed |
| 89-90 | PV input 8 energy total | unsigned 32-bit, high word first, 0.1 kWh | PV input 1 through 8 | live | typed |
| 91-92 | PV energy total | unsigned 32-bit, high word first, 0.1 kWh | reading | live | typed |
| 93 | inverter temperature | one word, 0.1 degrees Celsius; signedness not stated | reading | live | typed |
| 94 | inverter IPM temperature | one word, 0.1 degrees Celsius; signedness not stated | reading | live | raw |
| 95 | boost temperature | one word, 0.1 degrees Celsius; signedness not stated | reading | live | raw |
| 96 | undefined temperature word | opaque and named | the source marks it reserved | live | raw |
| 97 | battery voltage reported by the DSP | one unsigned word, 0.1 V | battery voltage | live | typed |
| 98 | positive bus voltage | one unsigned word, 0.1 V | internal | live | typed |
| 99 | negative bus voltage | one unsigned word, 0.1 V | internal | live | typed |
| 100 | present output power factor | one unsigned word, range 0 through 20000 | unit not stated | live | raw |
| 101 | real output power percent | one unsigned word, 1 percent | reading | live | typed |
| 102-103 | output power limit | unsigned 32-bit, high word first, 0.1 W | power limit as a reading | live | typed |
| 104 | derating code | one unsigned word | 0 none; 1 PV; 2 unmarked; 3 grid voltage; 4 grid frequency; 5 boost temperature; 6 inverter temperature; 7 control; 8 unmarked; 9 over-backup by time | live | typed; a code outside this list stays raw |
| 105 | inverter fault main code | one unsigned word | code; no symbol list in this row | live | raw |
| 106 | undefined fault word | opaque and named | the source gives this word no definition | live | raw |
| 107 | inverter fault subcode | one unsigned word | code; no symbol list in this row | live | raw |
| 108 | storage remote-control enable | one unsigned word; unit not stated | storage, SPA; priority symbols are printed beside 108 and 109 and are not selected unless that qualifier applies | live | raw |
| 109 | storage remote-control power | one unsigned word; unit not stated | storage, SPA; raw unless that qualifier applies | live | raw |
| 110 | warning bits, high word | one unsigned word | warning reading | live | raw |
| 111 | warning subcode | one unsigned word | warning reading | live | raw |
| 112 | warning main code, or daily AC-charge energy high word | one unsigned word; the energy pair is 0.1 kWh with word 113 | MAX warning, or storage daily AC-charge energy; raw when the qualifier is absent, inapplicable, or matches both | live | raw |
| 113 | real output power percent, or daily AC-charge energy low word | percent 0 through 100 for MAX; 0.1 kWh low word paired with word 112 for storage | MAX or storage; raw when the qualifier is absent, inapplicable, or matches both | live | typed with MAX; raw with MID and MAC |
| 114 | inverter start delay, or AC-charge energy total high word | delay unit not stated; energy high word 0.1 kWh with word 115 | MAX or storage; raw when the qualifier is absent, inapplicable, or matches both | live | raw |
| 115 | combined fault code, or AC-charge energy total low word | fault unit not stated; energy low word 0.1 kWh | MAX or storage; raw when the qualifier is absent, inapplicable, or matches both | live | raw |
| 116 | grid-to-local-load energy, high word | high word of an unsigned pair, 0.1 kWh | storage; raw unless that qualifier applies | live | raw |
| 117 | grid-to-local-load energy, low word | low word of the pair at 116, 0.1 kWh | storage; raw unless that qualifier applies | live | raw |
| 118 | storage priority | one unsigned word | 0 load first; 1 battery first; 2 grid first; storage qualifier | live | raw |
| 119 | battery type | one unsigned word | 0 lead-acid; 1 lithium; storage qualifier | live | raw |
| 120 | storage auto-calibration command | one unsigned word | storage qualifier; this read profile does not send it | live | raw |
| 121-124 | reserved words | opaque and named | the source marks them reserved | live | raw |
| 125 | PV1 positive-to-earth or MAX HV flyspan voltage | one unsigned word, 0.1 V, range 0 through 1000 V | PID or MAX HV flyspan; raw when the qualifier is absent, inapplicable, or matches both | live | raw |
| 126 | PV1 positive-to-earth current | one signed word, 0.1 mA, range -10 through 10 mA | PID | live | raw |
| 127 | PV2 positive-to-earth or MAX HV flyspan voltage | one unsigned word, 0.1 V, range 0 through 1000 V | PID or MAX HV flyspan; raw when the qualifier is absent, inapplicable, or matches both | live | raw |
| 128 | PV2 positive-to-earth current | one signed word, 0.1 mA, range -10 through 10 mA | PID | live | raw |
| 129 | PV3 positive-to-earth or MAX HV flyspan voltage | one unsigned word, 0.1 V, range 0 through 1000 V | PID or MAX HV flyspan; raw when the qualifier is absent, inapplicable, or matches both | live | raw |
| 130 | PV3 positive-to-earth current | one signed word, 0.1 mA, range -10 through 10 mA | PID | live | raw |
| 131 | PV4 positive-to-earth or MAX HV flyspan voltage | one unsigned word, 0.1 V, range 0 through 1000 V | PID or MAX HV flyspan; raw when the qualifier is absent, inapplicable, or matches both | live | raw |
| 132 | PV4 positive-to-earth current | one signed word, 0.1 mA, range -10 through 10 mA | PID | live | raw |
| 133 | PV5 positive-to-earth or MAX HV flyspan voltage | one unsigned word, 0.1 V, range 0 through 1000 V | PID or MAX HV flyspan; raw when the qualifier is absent, inapplicable, or matches both | live | raw |
| 134 | PV5 positive-to-earth current | one signed word, 0.1 mA, range -10 through 10 mA | PID | live | raw |
| 135 | PV6 positive-to-earth or MAX HV flyspan voltage | one unsigned word, 0.1 V, range 0 through 1000 V | PID or MAX HV flyspan; raw when the qualifier is absent, inapplicable, or matches both | live | raw |
| 136 | PV6 positive-to-earth current | one signed word, 0.1 mA, range -10 through 10 mA | PID | live | raw |
| 137 | PV7 positive-to-earth or MAX HV flyspan voltage | one unsigned word, 0.1 V, range 0 through 1000 V | PID or MAX HV flyspan; raw when the qualifier is absent, inapplicable, or matches both | live | raw |
| 138 | PV7 positive-to-earth current | one signed word, 0.1 mA, range -10 through 10 mA | PID | live | raw |
| 139 | PV8 positive-to-earth or MAX HV flyspan voltage | one unsigned word, 0.1 V, range 0 through 1000 V | PID or MAX HV flyspan; raw when the qualifier is absent, inapplicable, or matches both | live | raw |
| 140 | PV8 positive-to-earth current | one signed word, 0.1 mA, range -10 through 10 mA | PID | live | raw |
| 141 | PID working status | one unsigned word | bits 0 through 7: 1 waiting, 2 normal, 3 fault; bits 8 through 15 undefined and opaque | live | typed; another status stays raw, and bits 8 through 15 that are set stay raw bits |
| 142 | string 1 voltage | one unsigned word, 0.1 V | string group starting at word 142 | live | typed |
| 143 | string 1 current | one signed word, 0.1 A, range -15 through 15 A | string group starting at word 142 | live | typed |
| 144 | string 2 voltage | one unsigned word, 0.1 V | string group starting at word 142 | live | typed |
| 145 | string 2 current | one signed word, 0.1 A, range -15 through 15 A | string group starting at word 142 | live | typed |
| 146 | string 3 voltage | one unsigned word, 0.1 V | string group starting at word 142 | live | typed |
| 147 | string 3 current | one signed word, 0.1 A, range -15 through 15 A | string group starting at word 142 | live | typed |
| 148 | string 4 voltage | one unsigned word, 0.1 V | string group starting at word 142 | live | typed |
| 149 | string 4 current | one signed word, 0.1 A, range -15 through 15 A | string group starting at word 142 | live | typed |
| 150 | string 5 voltage | one unsigned word, 0.1 V | string group starting at word 142 | live | typed |
| 151 | string 5 current | one signed word, 0.1 A, range -15 through 15 A | string group starting at word 142 | live | typed |
| 152 | string 6 voltage | one unsigned word, 0.1 V | string group starting at word 142 | live | typed |
| 153 | string 6 current | one signed word, 0.1 A, range -15 through 15 A | string group starting at word 142 | live | typed |
| 154 | string 7 voltage | one unsigned word, 0.1 V | string group starting at word 142 | live | typed |
| 155 | string 7 current | one signed word, 0.1 A, range -15 through 15 A | string group starting at word 142 | live | typed |
| 156 | string 8 voltage | one unsigned word, 0.1 V | string group starting at word 142 | live | typed |
| 157 | string 8 current | one signed word, 0.1 A, range -15 through 15 A | string group starting at word 142 | live | typed |
| 158 | string 9 voltage | one unsigned word, 0.1 V | string group starting at word 142 | live | typed |
| 159 | string 9 current | one signed word, 0.1 A, range -15 through 15 A | string group starting at word 142 | live | typed |
| 160 | string 10 voltage | one unsigned word, 0.1 V | string group starting at word 142 | live | typed |
| 161 | string 10 current | one signed word, 0.1 A, range -15 through 15 A | string group starting at word 142 | live | typed |
| 162 | string 11 voltage | one unsigned word, 0.1 V | string group starting at word 142 | live | typed |
| 163 | string 11 current | one signed word, 0.1 A, range -15 through 15 A | string group starting at word 142 | live | typed |
| 164 | string 12 voltage | one unsigned word, 0.1 V | string group starting at word 142 | live | typed |
| 165 | string 12 current | one signed word, 0.1 A, range -15 through 15 A | string group starting at word 142 | live | typed |
| 166 | string 13 voltage | one unsigned word, 0.1 V | string group starting at word 142 | live | typed |
| 167 | string 13 current | one signed word, 0.1 A, range -15 through 15 A | string group starting at word 142 | live | typed |
| 168 | string 14 voltage | one unsigned word, 0.1 V | string group starting at word 142 | live | typed |
| 169 | string 14 current | one signed word, 0.1 A, range -15 through 15 A | string group starting at word 142 | live | typed |
| 170 | string 15 voltage | one unsigned word, 0.1 V | string group starting at word 142 | live | typed |
| 171 | string 15 current | one signed word, 0.1 A, range -15 through 15 A | string group starting at word 142 | live | typed |
| 172 | string 16 voltage | one unsigned word, 0.1 V | string group starting at word 142 | live | typed |
| 173 | string 16 current | one signed word, 0.1 A, range -15 through 15 A | string group starting at word 142 | live | typed |
| 174 | string unmatch bits | one unsigned word | bits 0 through 15 are strings 1 through 16; suggestive | live | bit flags |
| 175 | string current-unbalance bits | one unsigned word | bits 0 through 15 are strings 1 through 16; suggestive | live | bit flags |
| 176 | string disconnect bits | one unsigned word | bits 0 through 15 are strings 1 through 16; suggestive | live | bit flags |
| 177 | PID fault code | one unsigned word | bit 0 output overvoltage; bit 1 isolation; bit 2 bus voltage; bits 3 through 15 undefined and opaque | live | bit flags |
| 178 | string prompt | one unsigned word | bit 0 unmatch; bit 1 disconnect; bit 2 current unbalance; bits 3 through 15 undefined and opaque | live | bit flags |
| 179 | PV warning value | one unsigned word | unit not stated | live | raw |
| 180 | warning value | one unsigned word | unit not stated; opaque named value | live | raw |
| 181 | fault value | one unsigned word | unit not stated; opaque named value | live | raw |
| 182-197 | debug data words | opaque and named | no scale is stated | live | raw |
| 198 | aging-test flag | one unsigned word, 0 or 1 | flag | live | typed; a value above 1 stays raw |
| 199 | flash-erase aging flag | one unsigned word, 0 or 1 | flag | live | typed; a value above 1 stays raw |
| 200 | PV isolation | one unsigned word, kilohm | reading | live | typed |
| 201 | phase R DC current | one word, 0.1 mA; signedness not stated | reading | live | raw |
| 202 | phase S DC current | one word, 0.1 mA; signedness not stated | reading | live | raw |
| 203 | phase T DC current | one word, 0.1 mA; signedness not stated | reading | live | raw |
| 204 | PID bus voltage | one unsigned word, 0.1 V | reading | live | typed |
| 205 | ground-fault current | one word, mA; signedness not stated | reading | live | raw |
| 206 | compensation status and ratio | one unsigned word | low 8 bits: 0 none, 1 first mode, 2 second mode, 3 both; high 8 bits ratio with no stated scale | live | typed status with a raw ratio; another status leaves the word raw |
| 207 | phase R load current | one unsigned word, 0.1 A | compensation reading | live | typed |
| 208 | phase S load current | one unsigned word, 0.1 A | compensation reading | live | typed |
| 209 | phase T load current | one unsigned word, 0.1 A | compensation reading | live | typed |
| 210-211 | phase R load reactive power | unsigned 32-bit, high word first, 0.1 var | compensation reading | live | typed |
| 212-213 | phase S load reactive power | unsigned 32-bit, high word first, 0.1 var | compensation reading | live | typed |
| 214-215 | phase T load reactive power | unsigned 32-bit, high word first, 0.1 var | compensation reading | live | typed |
| 216 | phase R load harmonic current | one unsigned word, 0.1 A | compensation reading | live | typed |
| 217 | phase S load harmonic current | one unsigned word, 0.1 A | compensation reading | live | typed |
| 218 | phase T load harmonic current | one unsigned word, 0.1 A | compensation reading | live | typed |
| 219-220 | phase R compensated reactive power | unsigned 32-bit, high word first, 0.1 var | compensation reading | live | typed |
| 221-222 | phase S compensated reactive power | unsigned 32-bit, high word first, 0.1 var | compensation reading | live | typed |
| 223-224 | phase T compensated reactive power | unsigned 32-bit, high word first, 0.1 var | compensation reading | live | typed |
| 225 | phase R compensated harmonic current | one unsigned word, 0.1 A | compensation reading | live | typed |
| 226 | phase S compensated harmonic current | one unsigned word, 0.1 A | compensation reading | live | typed |
| 227 | phase T compensated harmonic current | one unsigned word, 0.1 A | compensation reading | live | typed |
| 228 | serial-port aging flag | one unsigned word, 0 or 1 | flag | live | typed; a value above 1 stays raw |
| 229 | fan fault bits | one unsigned word | bits 0 through 3 are fans 1 through 4; bits 4 through 7 undefined and opaque | live | bit flags |
| 230-231 | output apparent power | unsigned 32-bit, high word first, 0.1 W | reading | live | typed |
| 232-233 | output reactive power | signed 32-bit, high word first, 0.1 W | reading | live | typed |
| 234-235 | nominal output reactive power | unsigned 32-bit, high word first, 0.1 var | power limit as a reading | live | typed |
| 236-237 | reactive energy | unsigned 32-bit, high word first, 0.1 kWh | reading | live | typed |
| 238 | arc-fault status | one unsigned word | 0 waiting; 1 self-check; 2 arc detection; 3 fault; 4 update | live | typed; a code outside this list stays raw |
| 239 | present transform value, first channel | one unsigned word | unit not stated | live | raw |
| 240 | present transform value, second channel | one unsigned word | unit not stated | live | raw |
| 241-248 | further debug data words | opaque and named | no scale is stated | live | raw |
| 249 | reserved word | opaque and named | the source marks it reserved | live | raw |
| 875 | PV9 voltage | one unsigned word, 0.1 V | source group outside the live record | source-only | not read |
| 876 | PV9 current | one unsigned word, 0.1 A | source group outside the live record | source-only | not read |
| 877-878 | PV9 power | unsigned 32-bit, high word first, 0.1 W | source group outside the live record | source-only | not read |
| 879 | PV10 voltage | one unsigned word, 0.1 V | source group outside the live record | source-only | not read |
| 880 | PV10 current | one unsigned word, 0.1 A | source group outside the live record | source-only | not read |
| 881-882 | PV10 power | unsigned 32-bit, high word first, 0.1 W | source group outside the live record | source-only | not read |
| 883 | PV11 voltage | one unsigned word, 0.1 V | source group outside the live record | source-only | not read |
| 884 | PV11 current | one unsigned word, 0.1 A | source group outside the live record | source-only | not read |
| 885-886 | PV11 power | unsigned 32-bit, high word first, 0.1 W | source group outside the live record | source-only | not read |
| 887 | PV12 voltage | one unsigned word, 0.1 V | source group outside the live record | source-only | not read |
| 888 | PV12 current | one unsigned word, 0.1 A | source group outside the live record | source-only | not read |
| 889-890 | PV12 power | unsigned 32-bit, high word first, 0.1 W | source group outside the live record | source-only | not read |
| 891 | PV13 voltage | one unsigned word, 0.1 V | source group outside the live record | source-only | not read |
| 892 | PV13 current | one unsigned word, 0.1 A | source group outside the live record | source-only | not read |
| 893-894 | PV13 power | unsigned 32-bit, high word first, 0.1 W | source group outside the live record | source-only | not read |
| 895 | PV14 voltage | one unsigned word, 0.1 V | source group outside the live record | source-only | not read |
| 896 | PV14 current | one unsigned word, 0.1 A | source group outside the live record | source-only | not read |
| 897-898 | PV14 power | unsigned 32-bit, high word first, 0.1 W | source group outside the live record | source-only | not read |
| 899 | PV15 voltage | one unsigned word, 0.1 V | source group outside the live record | source-only | not read |
| 900 | PV15 current | one unsigned word, 0.1 A | source group outside the live record | source-only | not read |
| 901-902 | PV15 power | unsigned 32-bit, high word first, 0.1 W | source group outside the live record | source-only | not read |
| 903 | PV16 voltage | one unsigned word, 0.1 V | source group outside the live record | source-only | not read |
| 904 | PV16 current | one unsigned word, 0.1 A | source group outside the live record | source-only | not read |
| 905-906 | PV16 power | unsigned 32-bit, high word first, 0.1 W | source group outside the live record | source-only | not read |
| 907-908 | PV9 energy today | unsigned 32-bit, high word first, 0.1 kWh | source group outside the live record | source-only | not read |
| 909-910 | PV9 energy total | unsigned 32-bit, high word first, 0.1 kWh | source group outside the live record | source-only | not read |
| 911-912 | PV10 energy today | unsigned 32-bit, high word first, 0.1 kWh | source group outside the live record | source-only | not read |
| 913-914 | PV10 energy total | unsigned 32-bit, high word first, 0.1 kWh | source group outside the live record | source-only | not read |
| 915-916 | PV11 energy today | unsigned 32-bit, high word first, 0.1 kWh | source group outside the live record | source-only | not read |
| 917-918 | PV11 energy total | unsigned 32-bit, high word first, 0.1 kWh | source group outside the live record | source-only | not read |
| 919-920 | PV12 energy today | unsigned 32-bit, high word first, 0.1 kWh | source group outside the live record | source-only | not read |
| 921-922 | PV12 energy total | unsigned 32-bit, high word first, 0.1 kWh | source group outside the live record | source-only | not read |
| 923-924 | PV13 energy today | unsigned 32-bit, high word first, 0.1 kWh | source group outside the live record | source-only | not read |
| 925-926 | PV13 energy total | unsigned 32-bit, high word first, 0.1 kWh | source group outside the live record | source-only | not read |
| 927-928 | PV14 energy today | unsigned 32-bit, high word first, 0.1 kWh | source group outside the live record | source-only | not read |
| 929-930 | PV14 energy total | unsigned 32-bit, high word first, 0.1 kWh | source group outside the live record | source-only | not read |
| 931-932 | PV15 energy today | unsigned 32-bit, high word first, 0.1 kWh | source group outside the live record | source-only | not read |
| 933-934 | PV15 energy total | unsigned 32-bit, high word first, 0.1 kWh | source group outside the live record | source-only | not read |
| 935-936 | PV16 energy today | unsigned 32-bit, high word first, 0.1 kWh | source group outside the live record | source-only | not read |
| 937-938 | PV16 energy total | unsigned 32-bit, high word first, 0.1 kWh | source group outside the live record | source-only | not read |
| 939 | PV9 positive-to-earth or MAX HV flyspan voltage | one unsigned word, 0.1 V, range 0 through 1000 V | PID or MAX HV flyspan; source-only; raw when the qualifier is absent, inapplicable, or matches both | source-only | not read |
| 940 | PV9 positive-to-earth current | one signed word, 0.1 mA, range -10 through 10 mA | PID; source-only | source-only | not read |
| 941 | PV10 positive-to-earth or MAX HV flyspan voltage | one unsigned word, 0.1 V, range 0 through 1000 V | PID or MAX HV flyspan; source-only; raw when the qualifier is absent, inapplicable, or matches both | source-only | not read |
| 942 | PV10 positive-to-earth current | one signed word, 0.1 mA, range -10 through 10 mA | PID; source-only | source-only | not read |
| 943 | PV11 positive-to-earth or MAX HV flyspan voltage | one unsigned word, 0.1 V, range 0 through 1000 V | PID or MAX HV flyspan; source-only; raw when the qualifier is absent, inapplicable, or matches both | source-only | not read |
| 944 | PV11 positive-to-earth current | one signed word, 0.1 mA, range -10 through 10 mA | PID; source-only | source-only | not read |
| 945 | PV12 positive-to-earth or MAX HV flyspan voltage | one unsigned word, 0.1 V, range 0 through 1000 V | PID or MAX HV flyspan; source-only; raw when the qualifier is absent, inapplicable, or matches both | source-only | not read |
| 946 | PV12 positive-to-earth current | one signed word, 0.1 mA, range -10 through 10 mA | PID; source-only | source-only | not read |
| 947 | PV13 positive-to-earth or MAX HV flyspan voltage | one unsigned word, 0.1 V, range 0 through 1000 V | PID or MAX HV flyspan; source-only; raw when the qualifier is absent, inapplicable, or matches both | source-only | not read |
| 948 | PV13 positive-to-earth current | one signed word, 0.1 mA, range -10 through 10 mA | PID; source-only | source-only | not read |
| 949 | PV14 positive-to-earth or MAX HV flyspan voltage | one unsigned word, 0.1 V, range 0 through 1000 V | PID or MAX HV flyspan; source-only; raw when the qualifier is absent, inapplicable, or matches both | source-only | not read |
| 950 | PV14 positive-to-earth current | one signed word, 0.1 mA, range -10 through 10 mA | PID; source-only | source-only | not read |
| 951 | PV15 positive-to-earth or MAX HV flyspan voltage | one unsigned word, 0.1 V, range 0 through 1000 V | PID or MAX HV flyspan; source-only; raw when the qualifier is absent, inapplicable, or matches both | source-only | not read |
| 952 | PV15 positive-to-earth current | one signed word, 0.1 mA, range -10 through 10 mA | PID; source-only | source-only | not read |
| 953 | PV16 positive-to-earth or MAX HV flyspan voltage | one unsigned word, 0.1 V, range 0 through 1000 V | PID or MAX HV flyspan; source-only; raw when the qualifier is absent, inapplicable, or matches both | source-only | not read |
| 954 | PV16 positive-to-earth current | one signed word, 0.1 mA, range -10 through 10 mA | PID; source-only | source-only | not read |
| 955 | string 17 voltage | one unsigned word, 0.1 V | source group outside the live record | source-only | not read |
| 956 | string 17 current | one signed word, 0.1 A, range -15 through 15 A | source group outside the live record | source-only | not read |
| 957 | string 18 voltage | one unsigned word, 0.1 V | source group outside the live record | source-only | not read |
| 958 | string 18 current | one signed word, 0.1 A, range -15 through 15 A | source group outside the live record | source-only | not read |
| 959 | string 19 voltage | one unsigned word, 0.1 V | source group outside the live record | source-only | not read |
| 960 | string 19 current | one signed word, 0.1 A, range -15 through 15 A | source group outside the live record | source-only | not read |
| 961 | string 20 voltage | one unsigned word, 0.1 V | source group outside the live record | source-only | not read |
| 962 | string 20 current | one signed word, 0.1 A, range -15 through 15 A | source group outside the live record | source-only | not read |
| 963 | string 21 voltage | one unsigned word, 0.1 V | source group outside the live record | source-only | not read |
| 964 | string 21 current | one signed word, 0.1 A, range -15 through 15 A | source group outside the live record | source-only | not read |
| 965 | string 22 voltage | one unsigned word, 0.1 V | source group outside the live record | source-only | not read |
| 966 | string 22 current | one signed word, 0.1 A, range -15 through 15 A | source group outside the live record | source-only | not read |
| 967 | string 23 voltage | one unsigned word, 0.1 V | source group outside the live record | source-only | not read |
| 968 | string 23 current | one signed word, 0.1 A, range -15 through 15 A | source group outside the live record | source-only | not read |
| 969 | string 24 voltage | one unsigned word, 0.1 V | source group outside the live record | source-only | not read |
| 970 | string 24 current | one signed word, 0.1 A, range -15 through 15 A | source group outside the live record | source-only | not read |
| 971 | string 25 voltage | one unsigned word, 0.1 V | source group outside the live record | source-only | not read |
| 972 | string 25 current | one signed word, 0.1 A, range -15 through 15 A | source group outside the live record | source-only | not read |
| 973 | string 26 voltage | one unsigned word, 0.1 V | source group outside the live record | source-only | not read |
| 974 | string 26 current | one signed word, 0.1 A, range -15 through 15 A | source group outside the live record | source-only | not read |
| 975 | string 27 voltage | one unsigned word, 0.1 V | source group outside the live record | source-only | not read |
| 976 | string 27 current | one signed word, 0.1 A, range -15 through 15 A | source group outside the live record | source-only | not read |
| 977 | string 28 voltage | one unsigned word, 0.1 V | source group outside the live record | source-only | not read |
| 978 | string 28 current | one signed word, 0.1 A, range -15 through 15 A | source group outside the live record | source-only | not read |
| 979 | string 29 voltage | one unsigned word, 0.1 V | source group outside the live record | source-only | not read |
| 980 | string 29 current | one signed word, 0.1 A, range -15 through 15 A | source group outside the live record | source-only | not read |
| 981 | string 30 voltage | one unsigned word, 0.1 V | source group outside the live record | source-only | not read |
| 982 | string 30 current | one signed word, 0.1 A, range -15 through 15 A | source group outside the live record | source-only | not read |
| 983 | string 31 voltage | one unsigned word, 0.1 V | source group outside the live record | source-only | not read |
| 984 | string 31 current | one signed word, 0.1 A, range -15 through 15 A | source group outside the live record | source-only | not read |
| 985 | string 32 voltage | one unsigned word, 0.1 V | source group outside the live record | source-only | not read |
| 986 | string 32 current | one signed word, 0.1 A, range -15 through 15 A | source group outside the live record | source-only | not read |
| 987 | string unmatch bits, strings 17 through 32 | one unsigned word | source-only | source-only | not read |
| 988 | string current-unbalance bits, strings 17 through 32 | one unsigned word | source-only | source-only | not read |
| 989 | string disconnect bits, strings 17 through 32 | one unsigned word | source-only | source-only | not read |
| 990 | PV9 through PV16 warning | one unsigned word | abnormal input and boost-drive abnormal; source-only | source-only | not read |
| 991 | string 1 through 16 abnormal | one unsigned word | source-only | source-only | not read |
| 992 | string 17 through 32 abnormal | one unsigned word | source-only | source-only | not read |
| 993-998 | words not individually defined | opaque and named | the source does not name each word | source-only | not read |
| 999 | system command | one unsigned word | source-only; this read profile does not send it | source-only | not read |

## Offline telemetry candidate

The configured profile decodes FC04 words 0 through 249 by the family schema.
An identity snapshot is optional evidence and supplies no automatic match. A
word without a typed value stays a raw word. Sentinels, scale, signedness, word
width, and units belong to the exact field definition and are never inferred
from a similar Growatt family.

The downstream POC must prove deterministic fixture decoding. This
specification does not register an automatic detector or claim support for
TL-X, TL-XH, TL-XH US, MAX 1500V, MAX-X LV, MOD TL3-XH, MIX, SPA, or SPH
ranges.

## Failure and overlap

A Growatt fixture that also satisfies a SunSpec signature or any Huawei family
tuple is ambiguous and produces no profile match. Registration order, vendor
name, unit number, or score must not pick a winner.

Malformed extents, inconsistent identity reads, unknown schema revision,
unsupported register range, timeout, or exception produces no send and no
partial publication. This version enumerates no control operation.

Executable fixture decoding and negative-overlap proof belong to the consuming
profile registry. This page creates no admission by itself.
