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

## Device and interface evidence

| Family or layout | Inverter and optional data | Interface and limits |
| --- | --- | --- |
| Original Datamanager | TCP SunSpec for connected inverters. Model availability depends on the device and reported layout. | The original Datamanager manual, 42,0426,0173,EA edition 003, PDF page 65, describes TCP. The Datamanager 2.0 RTU and firmware history do not establish original logger support. |
| Classic Symo with Datamanager 2.0 | Integer plus scale factor or float inverter models. Model 160 is documented for multi-string inverters. A meter is optional and separately addressed. | Datamanager manual 42,0410,2049 edition 035. The Datamanager release history identifies the feature introduction dates below. |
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
| MPPT and battery inputs | Model 160 is a shared repeated structure. The illustrated 20-word groups follow eight fixed payload words. Validate their count against the declared model length. Keep observed module identity separately. Fronius storage layouts include battery groups. A group count or ordinal alone does not establish a PV tracker role. |
| Meter identity and direction | Shared meter types define the field encoding. The Fronius meter section assigns sign interpretation by installation location. The same signed power or positive energy counter can have a different role at grid, consumer or external-generation positions. Keep the native sign and meter identity before projection. |
| DER and auxiliary devices | The US GEN24 maps and Datamanager String Control and Sensor Card each have separate workbooks. The [shared DER contract](../sunspec/read-only-core-v2.md) describes 701 AC measurement and 713 storage capacity, plus supported observed or configuration shapes. A 7xx model outside the shared decoder scope stays opaque. Datamanager maps 403 String Control and Sensor Card 302/303/307 independently. Full energy and meter coverage remains tracked in [ModbusReg #418](https://github.com/Project-Helianthus/helianthus-modbusreg/issues/418). |

A new shared mapping of an otherwise unmapped point requires consistent value
evidence from at least two device vendors. Where the vendors differ, carry the
point in the flavor that defines it. Keep an uncorroborated point out of shared
semantic output. Existing standard fields retain their standard definitions.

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

Shared candidates match the catalog point name and register width. This is a
schema correspondence count. It measures neither runtime driver coverage nor
equivalence of every interpretation. Flavor rows include vendor states and
event masks and the interpretation of MPPT labels. The Datamanager Model 121
and 124 discrepancies remain unresolved in the union. They are Model 121
`VARMaxQ1` and `VARMaxQ4`, and Model 124 `WchaGra`, `WchaMax`, and
`WdisChaGra`. Three Datamanager integer meter labels (`PPVphAB`,
`PPVphBC` and `PPVphCA`) lack an exact match in the integer reference.
The same logical labels occur in the float comparison, so the union counts
them once. The integer cases still need their own review.

The shared-candidate share is 128/139, or 92.1%, for the defined legacy
monitoring comparison. The estimate of roughly 90% is consistent with that
bounded comparison. It cannot be extended to all firmware, read-write
operation fields, auxiliary devices, DER 7xx, or non-SunSpec endpoints.
The workbook-specific meter role correction and the historical energy type
change are still relevant even when the point name and register width match.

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
