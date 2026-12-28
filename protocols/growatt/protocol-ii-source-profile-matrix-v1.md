# Growatt Protocol II Source and Profile Evidence Matrix V1

## Scope

This matrix records, for each field of the
[Protocol II read-only candidate](protocol-ii-readonly-v1.md), what the public
document supplies and what the driver does with it. It defines no write. The
sections on [run state symbols](#run-state-symbols) and
[PV resource associations](#pv-resource-associations) also separate what a
publication has to state from what the registry on main states.

## Retained primary source

| Source ID | Title and version | Extent | SHA-256 | Evidence disposition |
| --- | --- | --- | --- | --- |
| `growatt-rtu-v1.24` | *Growatt Inverter Modbus RTU Protocol V1.24* | 85 pages | `fac88d609d74ff6b3c9c31ed65370d166d1fb17461e91b4b4855018fe232a320` | `vendor-copyright-inspection-only`; non-redistributed |

This matrix publishes only neutral facts necessary to state its qualification
boundary. It does not redistribute the source or vendor schema text.

## Bounded profile result

Configured profile: for a caller-selected family MAX, MID, or MAC, the driver
reads input words 0 through 249 in two FC04 reads of 125 words, at offsets 0 and
125, decodes them, and publishes the inverter. The register ranges for these
three families are on `growatt-rtu-v1.24` p. 3, and the input table starts on
p. 47. The document is *Growatt Inverter Modbus RTU Protocol*, version V1.24
(p. 1).

Automatic matching: `NO_ADMISSIBLE_PROFILE` is the result, because the document
has no map of device types. The device-type row at holding word 43 (p. 11) marks
a note that this edition does not contain. There is no exact device-type,
model-build, and device-reported protocol-value tuple. An automatic match needs
publishable evidence that binds one exact tuple to this FC04 schema.

## Requested field disposition

`published` is decoded and published in the facts of the driver. `decoded` is
given by the decoder in the native telemetry without a published fact. `raw`
keeps the native word without a typed value; a note in the last column names the
exceptions. `unknown` is not established by the public document. `unsupported`
means this version enumerates no such operation.

| Requested provider-local fact | Disposition | Document, version, and page | What the document supplies | What the driver does |
| --- | --- | --- | --- | --- |
| exact device type, model-build pair, and device-reported protocol value | unknown | `growatt-rtu-v1.24` pp. 11, 13, 14 | positions at holding words 43, 82, 83, and 88; 207 as an example of V2.07; no map of device types | no automatic match; the configured family selects the profile |
| inverter run state | published | `growatt-rtu-v1.24` p. 47 | word 0, with 0 waiting, 1 normal, and 3 fault | operating state idle or generating, or fault present; any other value yields no telemetry record |
| aggregate PV input power | published | `growatt-rtu-v1.24` p. 47 | words 1-2, 0.1 W | unsigned value at that scale |
| aggregate output power | published | `growatt-rtu-v1.24` p. 48 | words 35-36, 0.1 W | unsigned value at that scale |
| grid frequency | published | `growatt-rtu-v1.24` p. 48 | word 37, 0.01 Hz | unsigned value at that scale |
| phase 1 grid voltage and output current | published | `growatt-rtu-v1.24` p. 48 | words 38 and 39, 0.1 V and 0.1 A | unsigned value at that scale |
| phase 2 grid voltage and output current | published | `growatt-rtu-v1.24` p. 48 | words 42 and 43, 0.1 V and 0.1 A | unsigned value at that scale |
| phase 3 grid voltage and output current | published | `growatt-rtu-v1.24` p. 48 | words 46 and 47, 0.1 V and 0.1 A | unsigned value at that scale |
| generated energy today | published | `growatt-rtu-v1.24` p. 48 | words 53-54, 0.1 kWh | unsigned value at that scale |
| generated energy total | published | `growatt-rtu-v1.24` p. 48 | words 55-56, 0.1 kWh | unsigned value at that scale |
| total work time | decoded | `growatt-rtu-v1.24` p. 48 | words 57-58, 0.5 s | unsigned value at that scale |
| per-PV voltage | published | `growatt-rtu-v1.24` pp. 47-48 | word 3 + 4(n-1) for PV inputs 1 through 8, 0.1 V | unsigned value at that scale |
| per-PV current | published | `growatt-rtu-v1.24` pp. 47-48 | word 4 + 4(n-1) for PV inputs 1 through 8, 0.1 A | unsigned value at that scale |
| per-PV power | published | `growatt-rtu-v1.24` pp. 47-48 | words from 5 + 4(n-1) for PV inputs 1 through 8, 0.1 W | unsigned value at that scale |
| per-phase output power | decoded | `growatt-rtu-v1.24` p. 48 | words 40-41, 44-45, and 48-49, 0.1 VA | unsigned value at that scale |
| line-to-line voltage | decoded | `growatt-rtu-v1.24` p. 48 | words 50 through 52, 0.1 V | unsigned value at that scale |
| per-PV and total PV energy | decoded | `growatt-rtu-v1.24` pp. 48-49 | words 59 through 92, 0.1 kWh | unsigned value at that scale |
| inverter temperature | published | `growatt-rtu-v1.24` p. 49 | word 93, 0.1 degrees Celsius; no signedness | unsigned word at 0.1 degrees Celsius |
| internal IPM temperature | raw | `growatt-rtu-v1.24` p. 49 | word 94, 0.1 degrees Celsius; no signedness | keeps the named native word |
| boost temperature | raw | `growatt-rtu-v1.24` p. 49 | word 95, 0.1 degrees Celsius; no signedness | keeps the named native word |
| battery and bus voltage | decoded | `growatt-rtu-v1.24` p. 49 | words 97 through 99, 0.1 V | unsigned value at that scale |
| power factor | raw | `growatt-rtu-v1.24` p. 49 | word 100, range 0 through 20000; no unit or conversion | keeps the named native word |
| real output power percent and output power limit | decoded | `growatt-rtu-v1.24` pp. 49-50 | word 101 at 1 percent and words 102-103 at 0.1 W | unsigned value at that scale |
| derating | decoded | `growatt-rtu-v1.24` p. 50 | word 104 with its code list | the codes 0 through 9; another code stays raw |
| fault facts | raw | `growatt-rtu-v1.24` pp. 50, 52, 53, 55 | codes in words 105, 107, 115, and 181; bits in words 177 and 229 | keeps the codes native, word 115 named with MAX only; gives the documented bits of words 177 and 229 |
| warning facts | raw | `growatt-rtu-v1.24` pp. 50, 53 | words 110 through 112, 179, and 180 | keeps the native words; word 112 is named with MAX only |
| storage or battery overlays | raw | `growatt-rtu-v1.24` pp. 50-51 | words 108, 109, and 112 through 120 with storage qualifiers | selects no storage qualifier |
| PID status and earth voltage and current | raw | `growatt-rtu-v1.24` p. 51 | words 125 through 140 for PID or MAX HV, and word 141 | keeps words 125 through 140 raw and decodes the status in word 141 |
| string voltage and current | decoded | `growatt-rtu-v1.24` pp. 51-52 | words 142 through 173, 0.1 V and signed 0.1 A | unsigned voltage and signed current at that scale |
| string condition bits | decoded | `growatt-rtu-v1.24` p. 52 | words 174 through 176 and 178 | one value per documented bit |
| isolation, compensation, apparent and reactive power, and arc-fault readings | decoded | `growatt-rtu-v1.24` pp. 54-55 | words 200 through 238 with their units and codes | the values and bit flags the input register source table lists; the others stay raw |
| aging-test flags | decoded | `growatt-rtu-v1.24` p. 53 | words 198 and 199, with 0 or 1 | the flag; another value stays raw |
| every other word from 0 through 249 | raw | `growatt-rtu-v1.24` pp. 49-51, 53, 55-56 | reserved, debug, and undescribed words and the rows without a usable unit | keeps the native word |
| FC06, FC16, and every other control operation | unsupported | none | this read-only version enumerates no control operation | a separate exact operation contract; this matrix does not authorize a real-device write |

## Run state symbols

Input word 0 is the only source of the run state. `growatt-rtu-v1.24` p. 47
gives it three values: 0 waiting, 1 normal and 3 fault. The PV pack of the
semantic catalog declares the operating symbols `pv.status.operating.idle`,
`pv.status.operating.generating` and `pv.status.operating.standby`, and the fault
symbols `pv.status.fault.clear` and `pv.status.fault.present`. A symbol value
carries the fact name in `namespace` and only the last part of the declared
symbol in `token`.

| Word 0 | Native meaning | Fact | `namespace` | `token` |
| --- | --- | --- | --- | --- |
| 0 | waiting | `pv.status.operating` | `pv.status.operating` | `idle` |
| 1 | normal | `pv.status.operating` | `pv.status.operating` | `generating` |
| 3 | fault | `pv.status.fault` | `pv.status.fault` | `present` |
| any other | not established | none | none | none |

The native meanings come from the document. Their assignment to the symbols is
the choice of this profile, not a statement of the document. The profile emits no
`standby` and no `clear`. A waiting or normal record states no fault fact, and a
fault record states no operating fact; a later record withdraws the one it no
longer states.

Any other value gives no record at all, so no symbol and no other value is
published from that read. The values of an earlier record keep their receipt and
age under their freshness policy. At start, such a read fails the start, which is
retried.

These are the symbols of three synthetic records. Each record has the value of
`word_0` in word 0 and zero in words 1 through 249:

```json
[
  {"word_0": 0, "fact_id": "pv.status.operating", "symbol": {"namespace": "pv.status.operating", "token": "idle", "known": true}},
  {"word_0": 1, "fact_id": "pv.status.operating", "symbol": {"namespace": "pv.status.operating", "token": "generating", "known": true}},
  {"word_0": 3, "fact_id": "pv.status.fault", "symbol": {"namespace": "pv.status.fault", "token": "present", "known": true}}
]
```

This is the required publication, and it is proposed. The registry on main
writes the whole declared symbol into `token`, for example
`pv.status.operating.idle` in the namespace `pv.status.operating`. A consumer
that matches the short token does not recognize that value. Validation by the PV
pack accepts both spellings, so it does not show the difference. The companion
change for the short token is ModbusReg #798.

## PV resource associations

One configured endpoint publishes one PV system and one inverter, with DC inputs
and AC phases under the inverter. The anchor of a resource is made of the host's
configured instance, the resource kind, the slot and, for an input or a phase,
the inverter's resource ID. No register enters it: not a serial number, not the
FC03 identity evidence, not the unit address and not the family.

| Resource | Kind | Slot | Parent in the anchor | Source of the number |
| --- | --- | --- | --- | --- |
| PV system | `resource.pv_system` | `system` | none | one for the endpoint |
| Inverter | `resource.inverter` | `inverter` | none | one for the endpoint |
| DC input n | `resource.dc_input` | `input-<n>` | inverter | PV input n of the input table, 1 through 8 |
| Phase p | `resource.phase` | `phase-<p>` | inverter | grid words 38-39, 42-43 and 46-47 for p 1, 2 and 3 |

A publication can assert these directed relations, each with basis `gate_rule`:

| Relation | Core type | From | To | Supported by |
| --- | --- | --- | --- | --- |
| `pv.relation.system_inverter` | `groups` | PV system | inverter | the configured endpoint, with a complete record |
| `pv.relation.inverter_input` | `contains` | inverter | DC input n | a published voltage, current or power of PV input n |
| `pv.relation.inverter_phase` | `contains` | inverter | phase p | a published voltage or current of phase p |

The parent in an anchor gives an input or a phase its identity. It is not a
relation instance. A relation exists only when a publication states it. A failed
read cycle publishes nothing, so it adds no relation and does not state that one
has ended.

The record holds all eight inputs of the input table. This profile establishes no
count of the inputs that a device has, and nothing about what is wired to an
input or a phase. A zero is a reading; it does not state that an input or a phase
is absent or unused. A relation to input n therefore names position n of the
input table, not a connected PV module or string.

These relations are not asserted. A relation that is not stated is unknown, and
does not state that the other device or part is absent.

| Relation | Why it is not asserted |
| --- | --- |
| `pv.relation.inverter_array`, `pv.relation.array_string` | the catalog takes them from configuration, and `protocol_ii` takes no array |
| `pv.relation.inverter_string` | words 142 through 173 stay native readings; no string resource is published, and no assignment of a string to a PV input is established |
| `relation.relays`, `relation.storage_coupling` | the endpoint has no logger and publishes no battery |

The registry on main publishes the four kinds of resource and their values, and
states none of these relations. The relation table is a publication requirement,
not delivered behavior.
