# Fronius SunSpec family and layout applicability

This page records manufacturer evidence for read-only native discovery. It
distinguishes source applicability, layout examples, and shared decoder scope.
It defines the discovery contract for the registry change tracked in
[ModbusReg #714](https://github.com/Project-Helianthus/helianthus-modbusreg/issues/714).
The [GEN24 float read evidence](sunspec-float-v1.md) and its two complete
replay chains remain regression references.

## Discovery and attribution

Start with the SunSpec signature and the Common block on the addressed unit.
Retain the reported manufacturer, model, and version with the source identity.
Derive each next header from the actual model ID and declared payload length.
Walk the chain to the terminal ID `0xffff` with length zero. The manufacturer
manuals for [Datamanager](https://manuals.fronius.com/html/4204102049/en-US.html)
and [GEN24](https://manuals.fronius.com/html/4204102649/en-US.html) both explain
dynamic addressing in edition 035, PDF page 69. A
workbook's one-based displayed register numbers describe an example layout.
Use the protocol request's zero-based address convention.

Bound reads to the endpoint and unit. Preserve the ordinal and source extent of
each repeated model, and retain structurally valid unknown blocks as opaque
evidence. Decode a known model only with supported structure and values.
Malformed extents, a truncated chain, contradictory attribution, and
wrong-unit replies invalidate the affected observation. Keep independently
valid inverter readings when an optional meter, storage model, or MPPT group
is absent or an independent follow-up read fails. Unavailable sentinels do not
stand for zero. Do not copy fixture-specific accuracy claims to other devices.

Fronius applicability requires a validated Fronius manufacturer identity and
the documented device family, interface, and capability. Generic SunSpec
decoding stays available under its own qualification rules. A documented firmware minimum applies only to the affected feature. Exact
SKU, exact build, firmware ceiling, and an exact model sequence are outside
admission. A fixture may assert the exact sequence it replays.

### GEN24 example and registry status

The [float example](sunspec-float-v1.md) records two exact GEN24 chains.
The [qualification card](qualification-readiness-v1.md) replays the
chain with Model 123 under a fixed read-only acquisition plan. Those two chains
bound that replay only. On ModbusReg main, any chain that identifies the family
is read: `EvaluateSunSpec` requires one source whose Common Model 1 has
manufacturer `Fronius` and a non-empty model, and whose chain admits standard
three-phase monitoring, with integer or float layouts. It compares no model
text and no model sequence. The card's `Qualify` adds its own exact acquisition
and chain checks. Neither compares the firmware string. The generic SunSpec
driver acquires the chain on a configured unit and evaluates the capabilities
of each Fronius device in it.
[Fronius evaluator](https://github.com/Project-Helianthus/helianthus-modbusreg/blob/main/fronius/sunspec_fronius.go) ·
[Qualification card](https://github.com/Project-Helianthus/helianthus-modbusreg/blob/main/fronius/sunspec_fronius_qualification_card.go) ·
[Generic driver](https://github.com/Project-Helianthus/helianthus-modbusreg/blob/main/driver/modbus_factory_sunspec.go)

This family discovery, from the addressed Common identity and the capabilities
present in a validated chain, is the change of
[ModbusReg #715](https://github.com/Project-Helianthus/helianthus-modbusreg/issues/715).
An exact-match replay is software evidence for the example. Physical
qualification records the hardware and capabilities actually exercised.

## Device and interface evidence

| Family or layout | Inverter and optional data | Interface and limits |
| --- | --- | --- |
| Original Datamanager | TCP SunSpec for connected inverters. Model availability depends on the device and reported layout. | The original Datamanager manual, 42,0426,0173,EA edition 003, PDF page 65, describes TCP. The Datamanager 2.0 RTU and firmware history do not establish original logger support. |
| Classic Symo with Datamanager 2.0 | Integer plus scale factor or float inverter models. Model 160 is documented for multi-string inverters. A meter is optional and separately addressed. | Datamanager manual 42,0410,2049 edition 035. See [inverter RTU](#datamanager-20-inverter-rtu) for its interface limits and the feature floors. |
| Symo Hybrid | The Datamanager inverter workbook includes Model 124. The manufacturer limits storage Model 124 to a storage solution. | Apply the Hybrid device manual and release history. Preserve battery identity and separate it from Model 160 PV groups. |
| Symo and Primo GEN24 | Archive 1.2.7-2 provides integer 101/103 and float 111/113 maps, separated by region and storage. ROW examples have Model 160 with two groups without storage and four with storage. ROW storage adds Model 124. | GEN24 manual 42,0410,2649 edition 035 covers TCP and RTU. US maps include 701–713. The manual's 700-series activation section limits the documented feature to Primo GEN24 208–240 V, 3.8–10.0 kW. US maps can include a 124 block whose fields are unsupported when no battery is present. |
| Tauro and Tauro Eco | Three-phase 103 or 113. Tauro copies show three Model 160 groups and Eco copies show one. Their ROW maps do not include Model 124 or 7xx. | The Tauro and Tauro Eco device manual and the named Tauro workbooks supply applicability. The GEN24 US variant supplies no Tauro evidence. |
| Verto | Three-phase 103 or 113. The ROW copies distinguish three- and four-MPPT variants. The three-MPPT storage copies show five repeated groups with one battery and include Model 124. | The Verto device manual and named Verto workbooks supply applicability. The 1.2.7-2 archive contains no four-MPPT storage workbook. |
| Optional meter | Datamanager appendix lists 201–203 and 211–213. The GEN24 Smart Meter workbooks also list delta 204/214. | Use the actual meter unit and its own Common block. The Datamanager TCP bridge manual lists unit 240. GEN24 has a configured meter address with factory default 200. Neither value establishes a meter's presence. Preserve the installation role for interpreting native power and directional energy. |

The Datamanager 2 release history, English §§2.1.47, 2.1.46, 2.1.44 and
2.1.33, records the following scope. Keep logger bundles separate from inverter
bundles and from map editions.

| Datamanager 2 bundle | Documented change |
| --- | --- |
| 3.2.2-1 | Adds the SunSpec TCP connection. |
| 3.3.4-8 | Adds the SunSpec RTU interface on Datamanager 2.0. |
| 3.3.6-13 | Adds selectable float or integer representations, the TCP bridge for RTU meters, and Model 160 for multi-string inverters. |
| 3.7.4-6 | Corrects the float meter energy register types to `float32` for 211–214. This is meter-specific evidence. |

### Datamanager 2.0 inverter RTU

The [Fronius Datamanager Modbus TCP and RTU instructions, 42,0410,2049 edition 035](https://www.fronius.com/~/downloads/Solar%20Energy/Operating%20Instructions/42,0410,2049.pdf)
document the addressed inverter in “Modbus Device ID for Inverters”
(PDF page 67) and RTU availability and encoding selection in “Data Output via
Modbus” (PDF pages 77–79). Use the configured inverter number as its device
ID, with inverter number `00` mapped to station `100`. Station `0` is reserved
for broadcast and is outside this read path. Select one known station and
match the configured serial format. Read the signature, Common block and
model chain by FC03. Each device has its own Common block, described on
PDF page 84.

The [Datamanager 2 release history](https://www.fronius.com/~/downloads/Solar%20Energy/Firmware/SE_FW_Changelog_Fronius_Datamanager_DE-EN.pdf)
gives `3.3.4-8` as the minimum interface bundle for RTU (English §2.1.46).
Bundle `3.3.6-13` supplies selectable encoding and adds Model 160 for
multi-string inverters (§2.1.44). Apply that later floor to those features.
Use the observed model ID and payload length to distinguish integer plus
scale factor (101–103) from float (111–113). Changing the encoding moves
subsequent model headers, so follow the reported lengths. Interpret Model 160
only when the addressed inverter supplies an applicable, structurally valid
block. An eligible bundle alone establishes neither the selected encoding nor
the presence of Model 160 or any particular tracker group.

The firmware floors above refer to the Datamanager 2 interface bundle.
The addressed inverter's SunSpec Common `Vr` reports inverter software.
Neither the Common value nor the returned model sequence supplies the
Datamanager bundle. Independently establish that bundle to apply a
bundle-specific floor. If it is unavailable, the interface version and the
corresponding floor check stay unknown. A valid chain can still supply native
evidence under the generic SunSpec structural rules.

The inverter RTU output is a separate path from the TCP meter bridge.
Edition 035 (PDF page 77) states that configuring a Modbus energy meter on
Datamanager disables the inverter RTU output selection. The meter attached
by RS-485 is read through the Datamanager TCP bridge at unit 240 (PDF page 101).
The bridge's `3.3.6-13` introduction and the `3.7.4-6` float meter energy
correction apply to those meter features. Use the meter's independent Common
block, model chain and evidence on the TCP path.

The read contract for [ModbusReg #714](https://github.com/Project-Helianthus/helianthus-modbusreg/issues/714)
covers only the configured inverter station. Comparing physical RTU and TCP
observations remains a separate task, including the actual interface bundle,
reported Common version, model lengths and scaling, and any independently
addressed TCP meter.

### Map revisions

The Datamanager 1.1.7-0 map history marks Model 160 module event fields
`1_DCEvt` and `2_DCEvt` unsupported, following a correction for `Tmp`.
GEN24/Tauro/Verto map history documents US/ROW separation in 1.2.4-0, a Model
124 placeholder for US inverter layouts without a battery in 1.2.6-1, and
tracker-count and availability corrections in 1.2.7-0 and 1.2.7-1.
Edition 1.2.7-2 corrects the unit reference for Model 124 `OutWRte`.
These are
map corrections. Use the manufacturer release notes for device firmware claims.

## Shared decoding, flavor interpretation, and gaps

| Field or group | Source interpretation |
| --- | --- |
| Standard inverter quantities, scaling and state | Use the shared schema for the admitted inverter model. Integer models add scale factors. The float selection changes inverter and meter shapes, while the other models keep their own encodings. |
| Inverter temperature availability | The Datamanager integer Complete Map marks `TmpCab`, `TmpSnk`, `TmpTrns` and `TmpOt` unsupported. The GEN24 ROW integer Complete Map documents `TmpCab` and marks the other three unsupported. In that layout, `Tmp_SF` applies to the temperature group. These are availability statements tied to the named maps. |
| Standard state, event bits and vendor payloads | Decode the standard state and flags from the shared model. Retain the native vendor payload. Datamanager supplies device-family event tables. The GEN24 workbook defines customer event severities in `EvtVnd1` and marks `EvtVnd3` and `EvtVnd4` unsupported. Keep flavor interpretation local. |
| Nameplate, settings, status and storage | Models 120–124 have shared structural definitions. Respect the individual field applicability, units, and sentinels. Model presence does not establish a writable setting or a functional battery. This page covers reads. |
| MPPT and battery inputs | Model 160 is a shared repeated structure. The illustrated 20-word groups follow eight fixed payload words. Validate their count against the declared model length. Keep observed module identity separately. Fronius storage layouts include [battery groups](#model-160-battery-direction). A group count or ordinal alone does not establish a PV tracker role. |
| Meter identity and direction | Shared meter types define the field encoding. The Fronius meter section assigns sign interpretation by installation location. The same signed power or positive energy counter can have a different role at grid, consumer or external-generation positions. Keep the native sign and meter identity before projection. |
| DER and auxiliary devices | The US GEN24 maps and Datamanager String Control and Sensor Card each have separate workbooks. The [shared DER contract](../sunspec/read-only-core-v2.md) describes 701 AC measurement and 713 storage capacity, plus supported observed or configuration shapes. A 7xx model outside the shared decoder scope stays opaque. Datamanager maps 403 String Control and Sensor Card 302/303/307 independently. Full energy and meter coverage remains tracked in [ModbusReg #418](https://github.com/Project-Helianthus/helianthus-modbusreg/issues/418). |

A new shared mapping of an otherwise unmapped point requires consistent value
evidence from at least two device vendors. Where the vendors differ, carry the
point in the flavor that defines it. Keep an uncorroborated point out of shared
semantic output. Existing standard fields retain their standard definitions.

### Split-phase Smart Meter layouts

The Fronius Smart Meter maps in archive 1.2.7-2 list `202/105` and `212/124`
for split single-phase service with lines A and B and neutral (ABN). The
integer-plus-scale-factor `ac_meter (20x)` and float `ac_meter (21x)` sheets
agree with the SunSpec `v2026-04-20` definitions on the layout below.
`L` counts payload registers. Offsets count from the model ID at zero, with
`L` at +1 and the first payload register at +2. Subtract one from the model
sheet's one-based register number, or add two to the SunSpec payload offset.
[Fronius archive 1.2.7-2](https://www.fronius.com/~/downloads/Solar%20Energy/Operating%20Instructions/gen24-modbus-api-external-docs.zip) ·
[SunSpec Model 202](https://github.com/sunspec/models/blob/v2026-04-20/smdx/smdx_00202.xml) ·
[SunSpec Model 212](https://github.com/sunspec/models/blob/v2026-04-20/smdx/smdx_00212.xml)

| Quantity | 202/105 offset | 212/124 offsets |
| --- | --- | --- |
| Total current `A` | +2 | +2–3 |
| Phase currents `AphA`, `AphB`, `AphC` | +3, +4, +5 | +4–5, +6–7, +8–9 |
| Mean phase-to-neutral voltage `PhV` | +7 | +10–11 |
| A–N, B–N, C–N voltages `PhVphA`, `PhVphB`, `PhVphC` | +8, +9, +10 | +12–13, +14–15, +16–17 |
| Mean line-to-line voltage `PPV` | +11 | +18–19 |
| A–B, B–C, C–A voltages | `PhVphAB` +12, `PhVphBC` +13, `PhVphCA` +14 | `PPVphAB` +20–21, `PPVphBC` +22–23, `PPVphCA` +24–25 |

Model 202 uses one `int16` register per measurement. Multiply the raw value
by 10 raised to the signed scale in `A_SF` at +6 for amperes or `V_SF` at
+15 for volts. Each scale factor occupies one `sunssf` register. Model 212
reports amperes and volts as two-register `float32` values with no scale
factors.

Generic Model 202 makes `AphB` and `AphC` mandatory and `AphA` optional.
Generic Model 212 makes `AphA` and `AphB` mandatory and `AphC` optional.
Both models require A–N, B–N and A–B voltage. Both Fronius sheets mark
`AphB` and `AphC` availability as dependent on the grid connection or meter.
They leave the combinations that return an unavailable current unspecified.

For read-only qualification, Model 202 with `0x8000` in `AphC` leaves a
mandatory point unsatisfied. Preserve the raw word as native evidence and
treat the current as unavailable. Model 212 can qualify with `AphC`
unavailable when its mandatory points and the other read-only checks pass.
[Generic SunSpec meter rules](../sunspec/read-only-core-v1-model-families.md#meters) ·
[SunSpec Device Information Model Specification v1.2.1, §6.4.1](https://sunspec.org/wp-content/uploads/2025/01/SunSpec-Device-Information-Model-Specificiation-V1-2-1.pdf#page=34)

Use the addressed meter's own Common `1/65` block for identity. The two
workbooks give `Mn` = `Fronius` and `Md` = `Smart Meter 63A` as examples.
The Smart Meter US instructions document a single-phase three-wire
connection with a midpoint neutral. Which Common pair an addressed meter
returns on that connection, and whether that pair accompanies `202/105`
with `AphC` unavailable, remain unknown. The examples establish neither a
model-prefix match nor a binding to that layout and availability.
[GEN24 Modbus instructions](https://manuals.fronius.com/html/4204102649/en-US.html) ·
[Smart Meter US instructions](https://manuals.fronius.com/html/4204102289/en-US.html)

### Model 160 battery direction

Archive 1.2.7-2 documents the following Model 160 layouts on the
`mppt (160)` sheets. Offsets count registers from the model ID at zero.
`DCV` is one `uint16` word in V with `DCV_SF`. `DCWH` is a two-word
`acc32` counter in Wh with `DCWH_SF`. Both scale factors are in the fixed
block of the [shared Model 160 definition](../sunspec/read-only-core-v1-model-families.md#mppt-inputs).
These encodings apply in both inverter representations.

| Storage workbooks | Model and payload length | Charge group | Discharge group |
| --- | --- | --- | --- |
| GEN24 Primo/Symo, ROW and US, float and integer plus scale factor | 160/88 | 3 (`StCha 3`), DCV +60, DCWH +62–63 | 4 (`StDisCha 4`), DCV +80, DCWH +82–83 |
| Verto three MPPT and one battery, ROW, float and integer plus scale factor | 160/108 | 4 (`StCha 4`), DCV +80, DCWH +82–83 | 5 (`StDisCha 5`), DCV +100, DCWH +102–103 |

The DCV and DCWH notes on both groups distinguish software through 1.30 from
software starting at 1.31. Through 1.30 the charge group reports zero for
these points while discharging, and the discharge group reports zero while
charging. Starting at 1.31 both groups report the inverter battery-port
voltage and each group reports its own directional energy counter
regardless of the current direction. The `_CHANGELOG.TXT` entry for map
edition 1.2.1-2 records the corresponding change in continuous reporting.
The DCA and DCW rows retain separate inactive-direction notes.

The workbook statements cover the listed battery groups. The GEN24 ROW
workbooks without storage have two PV groups, and the US workbooks without
storage mark groups 3 and 4 unsupported. The Verto workbooks without storage
use their groups for PV trackers. The archive has no Verto four-MPPT storage
workbook. Earlier Verto firmware availability, exact deployment builds and
zero behavior at idle or during direction changes are unknown from these rows.
The version distinction governs interpretation of these points only.
Family admission is independent of it. Use independently established
software and group identity before assigning version-specific meaning.

Preserve zero register words and their scale, source and group provenance.
An inactive-direction zero in the documented older behavior supplies no
current battery-port voltage or directional counter value. Keep any
last-known-good value with its own freshness and evidence. When the version,
group role or direction needed to interpret a zero is unknown, retain the
native observation and leave its battery interpretation unknown. A valid
zero counter under the continuous-reporting definition retains its value.
PV groups, unsupported groups and other device families follow their own
definitions.

## Coverage of the workbook crosswalk

The audit compared both current Fronius archives against the
[SunSpec model catalog at 90b4a331](https://github.com/sunspec/models/tree/90b4a331dcca1d6eac69c1bead952fddcc5852e0/json).
The complete archives contain 7 Datamanager workbooks and 20 GEN24/Tauro/Verto
workbooks. The denominator below uses the Complete Map sheets in the 24
inverter and meter workbooks. The three Datamanager auxiliary workbooks are
the state/event reference, String Control and Sensor Card.

Count one logical point per model family from the inverter, nameplate,
settings, status, storage, MPPT and meter shapes, including Common identity.
Count FC03 read-only rows (`R` or `RO`) in Models 1, 103/113, 120–124, 160
and 203/213. Exclude padding, model headers, scale-factor helpers, and rows
explicitly marked unsupported or reserved. Collapse sample MPPT group numbers
within each workbook. For the union, collapse integer/float counterparts,
identical point names across layouts, and historical editions. A field without
an explicit unsupported marker is eligible for this comparison. Its real-world
availability still depends on the source.

| Workbook layout | Shared candidate | Flavor interpretation | Unresolved | Denominator |
| --- | ---: | ---: | ---: | ---: |
| Datamanager inverter with Symo Hybrid storage model, integer or float | 57 | 6 | 5 | 68 |
| Datamanager meter, integer | 37 | 0 | 3 | 40 |
| Datamanager meter, float | 40 | 0 | 0 | 40 |
| GEN24 inverter without storage, ROW or US, integer or float | 65 | 4 | 0 | 69 |
| GEN24 inverter with storage, ROW or US, integer or float | 73 | 4 | 0 | 77 |
| GEN24 archive Smart Meter, integer or float | 52 | 0 | 0 | 52 |
| Tauro, integer or float | 65 | 4 | 0 | 69 |
| Tauro Eco, integer or float | 67 | 4 | 0 | 71 |
| Verto three or four MPPT without storage, integer or float | 65 | 4 | 0 | 69 |
| Verto three MPPT with storage, integer or float | 73 | 4 | 0 | 77 |
| Deduplicated union | 128 | 6 | 5 | 139 |

Shared candidates in this exact-name inventory match the catalog point name
and register width. Flavor rows include vendor states, event masks and
interpretation of MPPT labels. The counts measure schema correspondence.

The shared-candidate share is 128/139, or 92.1%, for the defined legacy
monitoring comparison. The estimate of roughly 90% is consistent with that
bounded comparison. It cannot be extended to all firmware, read-write
operation fields, auxiliary devices, DER 7xx, or non-SunSpec endpoints.
The workbook-specific meter role correction and the historical energy type
change are still relevant even when the point name and register width match.

### Verified field correspondences

The Datamanager 1.1.7-0 integer and float inverter workbooks with
Symo Hybrid Model 124 agree in `Complete Map`, `I121 Basic` and
`IC124 Basic Storage Control`. Compare SunSpec Models 121 and 124 in the
catalog above and the [shared SunSpec field definitions](../sunspec/read-only-core-v1-model-families.md).
The table gives the matching zero-based offsets from each model ID. Each
field occupies one register.

| Model | Datamanager label | SunSpec point | Offset | Type | Scale factor | Meaning |
| --- | --- | --- | ---: | --- | --- | --- |
| 121 | `VARMaxQ1` | `VArMaxQ1` | 8 | `int16` | `VArMax_SF` at +27 | Quadrant 1 maximum reactive power in var |
| 121 | `VARMaxQ4` | `VArMaxQ4` | 11 | `int16` | `VArMax_SF` at +27 | Quadrant 4 maximum reactive power in var |
| 124 | `WchaMax` | `WChaMax` | 2 | `uint16` | `WChaMax_SF` at +18 | Maximum charging power in W |
| 124 | `WchaGra` | `WChaGra` | 3 | `uint16` | `WChaDisChaGra_SF` at +19 | Maximum charge gradient in percent of `WChaMax` per second |
| 124 | `WdisChaGra` | `WDisChaGra` | 4 | `uint16` | `WChaDisChaGra_SF` at +19 | Maximum discharge gradient in percent of `WChaMax` per second |

The Datamanager scale rows spell these helpers `VARMax_SF`, `WchaMax_SF`
and `WchaDisChaGra_SF`. Their signed scale-factor words match the indicated
locations. The Model 121 Q2 and Q3 entries are marked unsupported in these
workbooks and stay outside the inventory. The Model 124 correspondence
covers reads. Its availability still depends on storage.

For three-phase wye meters, compare Model 203/105 in the Datamanager
1.1.7-0 integer meter workbook (`Complete Map`, `M20X Meter`), the 1.2.7-2
integer Smart Meter workbook (`Complete Map`, `ac_meter (20x)`) and the
SunSpec Model 203 definition. The 1.2.7-2 workbook uses the SunSpec names.

| Datamanager label | SunSpec Model 203 point | Offset | Meaning |
| --- | --- | ---: | --- |
| `PPVphAB` | `PhVphAB` | 12 | A-to-B line voltage |
| `PPVphBC` | `PhVphBC` | 13 | B-to-C line voltage |
| `PPVphCA` | `PhVphCA` | 14 | C-to-A line voltage |

All three are one `int16` word in V scaled by the signed `V_SF` at +15.
The float counterparts in Model 213/124 use the `PPVphAB`, `PPVphBC`
and `PPVphCA` names at +20, +22 and +24. Each is a two-word `float32` in V
with no scale factor. See `M21X Meter` in the Datamanager float workbook
and `ac_meter (21x)` in the 1.2.7-2 float Smart Meter workbook. Select the
encoding using the discovered model ID and length. Meter implementation
work is tracked separately in
[ModbusReg #716](https://github.com/Project-Helianthus/helianthus-modbusreg/issues/716).

Counting only the verified correspondences, the Datamanager inverter row
has 62 shared candidates, 6 flavor rows and 0 unresolved of 68. The
Datamanager integer meter row has 40 shared candidates and 0 unresolved of
40. The deduplicated union has 133 shared candidates, 6 flavor rows and 0
unresolved of 139 (95.7% shared). The three meter correspondences add
nothing to the union because the float counterparts already count there.
These adjusted counts apply to the inventory above. Device availability and
software coverage require their own evidence.

## Synthetic examples

These shapes are synthetic inputs derived from the indicated workbook geometry.
Every document-derived model length is a payload length in registers. Inverter
examples lack a meter unless an independently validated unit is supplied.

- Classic Symo integer candidate. Common 1/65, inverter 103/50, known
  intermediate models with documented lengths, 160/48, then the end marker.
  The two-group geometry is from the Datamanager integer workbook. Removing
  the storage block gives a synthetic non-storage case. Inject an opaque
  structurally valid model before a known model to exercise forward progress.
- Tauro Eco float candidate. The Complete Map gives inverter 113/60 and
  160/28. A single MPPT group has the same documented 20-word repeat shape.
- Verto storage candidate. The three-MPPT float storage workbook shows
  inverter 113/60, 160/108 with five groups, and 124/24. Decode known group
  fields without projecting the battery groups as trackers.
- The two [GEN24 regression chains](sunspec-float-v1.md) retain their receive
  order. Perturb a synthetic firmware version and optional-block presence
  independently. A malformed length, missing terminal or response from
  another unit exercises a different failure path.

These examples do not establish physical support beyond the cited source
scope. Record actual chain, unit, scales and publication separately during
hardware comparison.

## Source inventory

The [manufacturer download index](https://www.fronius.com/en/help-center/solar-energy/products/monitoring-control/solutions/open-interfaces/modbus-tcp)
links the current family maps. The 32 indexed documents below comprise 11
protocol editions, 13 device manuals, two map archives and six release
histories. Historical copies supply revision context. The current workbook
comparison uses only the two archive versions named below.

| Source | Scope and publication | Editions or releases |
| --- | --- | --- |
| Protocol | Datamanager TCP and RTU · 42,0410,2049 | [011 (2017) †](https://www.loxforum.com/filedata/fetch?id=207469), [020 (2020) †](https://www.coenergia.com/Apps/WebObjects/Coenergia.woa/wa/downloadFile?path=cd0ae05c8c4bf27443f35b8253e800fe), [021 (2020) †](https://www.photovoltaikforum.com/core/attachment/161967-42-0410-2049-pdf/), [028 (2022) †](https://forum.iobroker.net/assets/uploads/files/1683456976596-bedienungsanleitung-datamanager-modbus-tcp-und-rtu.pdf), [033 (2026) †](https://taphome.com/compatibility/devices/fronius-symo/manufacturer/fronius-datamanager-modbus.pdf), [035 (2026)](https://www.fronius.com/~/downloads/Solar%20Energy/Operating%20Instructions/42,0410,2049.pdf) |
| Protocol | GEN24 TCP and RTU · 42,0410,2649 | [022 (2021) †](https://www.ahlsell.se/external-assets/Documents/32/47/AssetDocument74383247.pdf), [027 (2022) †](https://www.store-charge.com/downloads/FR-09-02/Bedienungsanleitung%20Fronius%20GEN24-%20Modbus%20TCP%20and%20RTU.pdf), [029 (2023) †](https://www.goldmann-expert.at/downloads/anleitungen/Fronius/Bedienungsanleitung%20Fronius%20Sym%20GEN24%20Modbus.pdf), [030 (2023) †](https://www.heima24.de/shop/images/products/media/bed1-symo-24gen.pdf), [035 (2026)](https://www.fronius.com/~/downloads/Solar%20Energy/Operating%20Instructions/42,0410,2649.pdf) |
| Device | Datamanager 2.0 and Box · 42,0426,0191,EA | [003 (2014)](https://www3.fronius.com/datalogger_web/dmc/help/v3/dmc2/en_operating_manual.pdf), [010 (2017) †](https://s2.solacity.com/docs/Fronius/Datamanager%20Manual.pdf), [015 (2020) †](https://www.solet.lt/wp-content/uploads/2021/08/Fronius_Datamanager_operating_instructions.pdf), [020 (2022) †](https://www.helso.lt/uploads/Products/product_4996/other_files/22dc9d910735c3013a16b2b6b9d54fcc6e7449db_42_0426_0191_EA__1_.pdf), [032 (2026)](https://www.fronius.com/~/downloads/Solar%20Energy/Operating%20Instructions/42,0426,0191,EA.pdf) |
| Device | Datamanager original · 42,0426,0173,EA | [003 (2014)](https://www3.fronius.com/datalogger_web/dmc/help/v3/dm1/en_operating_manual.pdf), [006 (2015) †](https://www.vpsolar.com/download/catalog/Inverter/Fronius/Symo/Fronius_Symo_Operating_instruction_EN_0917.pdf), [007 (2019)](https://www.fronius.com/~/downloads/Solar%20Energy/Operating%20Instructions/42,0426,0173,EA.pdf) |
| Device | Symo GEN24 · 42,0426,0492,EA | [017 (2026)](https://www.fronius.com/~/downloads/Solar%20Energy/Operating%20Instructions/42,0426,0492,EA.pdf) |
| Device | Symo Hybrid · 42,0426,0222,EN | [005 (2015)](https://www3.fronius.com/datalogger_web/dmc/help/v3/dm2hy/en_operating_manual.pdf) |
| Device | Symo SnapINverter · 42,0410,1909 | [044 (2025)](https://www.fronius.com/~/downloads/Solar%20Energy/Operating%20Instructions/42,0410,1909.pdf) |
| Device | Tauro and Tauro Eco · 42,0426,0307,EA | [042 (2026)](https://www.fronius.com/~/downloads/Solar%20Energy/Operating%20Instructions/42,0426,0307,EA.pdf) |
| Device | Verto · 42,0426,0531,EA | [019 (2026)](https://www.fronius.com/~/downloads/Solar%20Energy/Operating%20Instructions/42,0426,0531,EA.pdf) |
| Map archive | Datamanager | [1.1.7-0](https://www.fronius.com/~/downloads/Solar%20Energy/Operating%20Instructions/SE_EI_Modbus_Sunspec_Maps_State_Codes_Events_EN.zip) |
| Map archive | GEN24, Tauro, Verto | [1.2.7-2](https://www.fronius.com/~/downloads/Solar%20Energy/Operating%20Instructions/gen24-modbus-api-external-docs.zip) |
| Release log | Datamanager 2 | [3.34.1-7](https://www.fronius.com/~/downloads/Solar%20Energy/Firmware/SE_FW_Changelog_Fronius_Datamanager_DE-EN.pdf) |
| Release log | GEN24, Tauro, Verto | [1.42.9-1](https://firmware-download.fronius.com/releaseGroup/Gen24/common/1.42.9-1/changelog.pdf) |
| Release log | Historical Datamanager | [3.12.1-8 †](https://www.photovoltaikforum.com/core/file-download/71554/) |
| Release log | Legacy SnapINverter | [fro33500](https://www.fronius.com/~/downloads/Solar%20Energy/Firmware/SE_FW_Changelog_Fronius_Galvo_Symo_Primo_Eco_DE-EN.PDF) |
| Release log | SnapINverter | [fro36120](https://www.fronius.com/~/downloads/Solar%20Energy/Firmware/SE_FW_Changelog_New_Fronius_Galvo_Symo_Primo_Eco_DE-EN.pdf) |
| Release log | Symo Hybrid | [1.34.1-7](https://www.fronius.com/~/downloads/Solar%20Energy/Firmware/SE_FW_Changelog_Fronius_Datamanager_Hybrid_DE-EN.pdf) |

† Historical mirror. The current manufacturer maps govern this comparison. A complete separate firmware history for the original Datamanager remains unknown.
