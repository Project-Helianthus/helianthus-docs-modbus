# Growatt Protocol II Source and Profile Evidence Matrix V1

## Scope

This matrix records, for each field of the
[Protocol II read-only candidate](protocol-ii-readonly-v1.md), what the public
document supplies and what the driver does with it. It defines no write.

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
