# Huawei family evidence closure checklist

This checklist records remaining evidence; it creates no selector, decoder,
provider, qualification, or support claim. The native contracts come first:
[gateway candidates](gateway-readonly-v1.md),
[qualification cards](qualification-readiness-v1.md), and
[inverter/battery disposition](inverter-battery-readonly-v1.md). The observation
record and the contracts derived from it are the
[SmartLogger observation](smartlogger-observed-inventory-v1.md), the
[S-Dongle observation](sdongle-observed-identity-v1.md), the
[EMMA observation](emma-observed-identity-v1.md), the
[SUN2000 identity contract](sun2000-observed-identity-v1.md), and the
[power-meter contract](gateway-power-meter-v1.md).
This protocol evidence summary follows the [CC0 publication lane](https://github.com/Project-Helianthus/helianthus-docs-modbus/blob/main/LICENSE).
It does not copy or relicense registry implementation or vendor source material.

## Distinct evidence levels

Proven, Hypothesis, and Unknown describe evidence for an individual claim.
They are separate from parser acceptance, identity matching, profile admission,
and physical qualification. A synthetic test can prove an offline behavior;
it cannot prove that an installation has that identity or capability.

| Family | Published contract | Synthetic parser coverage | Admissible identity tuple | Native profile | Driver reads |
| --- | --- | --- | --- | --- | --- |
| SmartLogger | Bounded gateway candidate and qualification card | Stable inventory and rejection cases; card is `QUALIFICATION_TEST_READY` | Defined by the gateway contract, including one exact observed tuple; connected evidence exists for that tuple only, and the documentary entry (model `SmartLogger`, firmware from the V300R001C00 floor) is unobserved | Read-only provider with the M3 series profile and the MA-V200 card for children | Plant, meter, and inverter groups; no support claim |
| EMMA | Independent FC03 identity and qualification card, plus one observed gateway entry | Model admission by family with the two observed models, branch floors, inventory rejection cases; the observed entry has its own card in the registry companion | `OFFLINE_IDENTITY_ADMITTED` only; complete tuple required; one connected observation of the candidate's tuple at unit 0 (model value, branch, and suffix withheld) after four refused runs; children are two inverters at their own units and a listed backup box | Read-only provider with catalogue card plans for children | Site, meter, inverter, and battery groups; identity matching alone supplies no native telemetry fact |
| S-Dongle | Separate gateway and child contracts, plus one observed single-inverter tuple | Candidate tuple evaluation; a positive synthetic input for the candidate cannot replace the recorded stop; the observed tuple has its own card in the registry companion | The offline candidate (SDongleA-05, SDongleB-03, or SDongleB-06 from the V200R022C10 floor) is unobserved; one observed exact tuple (gateway unit 100, child unit 1) exists, and the gateway's product and software are Unknown | Read-only provider with the M1 series profile; the qualification record stays `PRE_LIVE_INSUFFICIENT_EVIDENCE` | Plant, meter, inverter, and battery groups; the recorded `LIVE_STOPPED_PERSISTENT_NON_RESPONSE` is the record of one run and limits none of these reads |
| SUN2000 | Fail-closed disposition | Decision rows are documentary, not executable detection | One observed exact identity tuple in the identity contract; the catalogue cards carry the register maps | Declared; M3 and M1 series profiles and catalogue card plans | Inverter groups on the three gateway paths; no live qualification |
| LUNA2000 | Separate fail-closed battery disposition | Decision rows are documentary, not executable detection | Unknown; no observed tuple; battery identity cannot be inherited from parent or gateway | Declared; battery groups of the catalogue cards | Battery groups at the inverter units; no live qualification |
| Power meter | Class, listing, and observed exposure facts, with the role as configuration | Not applicable; the meter groups answered once per path in observations, with value form Hypothesis | Unknown; make, model, and firmware are not established, and the exposure path is observed on three paths only | Meter groups of the monitoring contract; no make or model identity | Meter groups on the three paths; no live qualification |

All rows retain no support claim and no write authority. No row is
`HARDWARE_TEST_READY`. The reads are on the
[monitoring contract](monitoring-readonly-v1.md).

Registry evidence locators in `helianthus-modbusreg` are
`profiles/vendor/huawei/smartlogger-disposition.json`,
`profiles/vendor/huawei/emma-disposition.json`, and
`profiles/vendor/huawei/sdongle-disposition.json`. Their assertions are in
`huawei_smartlogger_disposition_test.go`, `huawei_emma_test.go`, and
`huawei_sdongle_disposition_test.go`; bounded offline inventory coverage is in
`huawei_smartlogger_inventory_test.go` and `huawei_emma_inventory_test.go`,
with S-Dongle candidate evaluation in `huawei_sdongle_observation_test.go`.
These locators identify inspected evidence, not a test execution or a dependency
on a private artifact. SUN2000 and LUNA2000 Unknown rows come from their linked
native disposition contract.

## SmartLogger closure

- [x] `sanitized_extended_mei_self_entry_fixture`: the evidence is closed for
  the observed tuple (self entry read under an equal counter bracket). The
  registry fixture is the registry companion's work.
- [x] `exact_child_attribute_encoding_fixture`: closed for the observed key set.
  The meaning of keys 3, 6, 9, and 10 stays Unknown.
- [x] `pairwise_negative_overlap_with_emma_fixture`: closed for the probes
  issued. EMMA probes at the SmartLogger endpoint are rejected, and the
  SmartLogger counter read is refused at the EMMA unit and at one inverter. The
  counter read at an S-Dongle's unit 100 stays open.
- [x] Publishable evidence from a bounded read-only qualification for the full
  unit identity, the firmware under its floor, self entry, and inventory guarded
  by equal before and after counters, with native child attributes and
  pagination anomalies preserved under the existing bounds, exists for the
  observed tuple.
- [ ] The same evidence for the card's documentary entry (model `SmartLogger`),
  which was never observed.
- [ ] Reconcile that evidence into the registry disposition before claiming
  qualification of the reads.

`QUALIFICATION_TEST_READY` describes offline procedure preparation only. It
does not supersede the registry's missing evidence or mean provider-ready.

## EMMA closure

Observation status: one bounded read-only run, taken after the operator allowed
the capture host, observed the candidate's FC03 tuple at gateway unit 0, the
basic identification and the four-entry extended inventory, and two inverters at
units 3 and 4. Four earlier runs from two capture hosts were refused. The items
below are closed for the observed installation only, or stay open. The evidence
and its grades are on the [EMMA observation](emma-observed-identity-v1.md).

- [x] Connected evidence of the complete FC03 offering, model, and software
  tuple, with its exact model values and the software floors of its branches,
  exists for the observed installation. Optional MEI enrichment is neither
  initial identity nor a reason to discard a valid FC03 tuple. The model value, branch, and suffix
  are withheld on the published pages and are carried by the registry fixture.
- [ ] The other observed model, any further model of the family (admitted by
  family, Hypothesis until observed), and the other software branch, which were
  not observed.
- [x] `negative_overlap_with_smartlogger`: closed for the probes issued, in both
  directions.
- [ ] Close `sanitized_readonly_capability_fixture` and
  `model_specific_capability_fixture`. No capability, monitoring, or battery
  block was read in that run; the monitoring run's reads are on the
  [monitoring contract](monitoring-readonly-v1.md#emma-path). Keep capability
  variants separate; an identity token establishes no optional load, charger,
  control, or telemetry capability.
- [x] Battery addressing: the batteries answer as registers of the inverter
  units (ME-05 of the monitoring contract), and the driver reads the battery
  groups there. No listing entry names a battery.
- [ ] A guard for an EMMA listing: the SmartLogger counter is refused at the
  EMMA, and no other guard is known.
- [ ] The backup-box entry at unit 2, which has no class contract and was never
  read.
- [ ] Reconcile the supersession of the refused runs for identity only into the
  registry disposition. The cause of the refusal is a Hypothesis (a client that
  the gateway does not allow), and the allow mechanism is Unknown.
- [ ] Qualify the reads of the [monitoring
  contract](monitoring-readonly-v1.md#emma-path) independently of the existing
  offline identity match.

## S-Dongle closure

Observation status: two bounded read-only runs on one S-Dongle fronting one
inverter exist, and the persistent non-response did not reproduce at unit 100.
The items below are closed for the observed tuple only, or stay open.

- [ ] The recorded stop of the qualification run is closed for the identity of
  the observed tuple only by a same-class run that matches the whole tuple on
  one connection generation; the two observation runs used separate connections
  and did not. It is a qualification record and limits none of the driver's
  reads.
- [ ] `sanitized_basic_mei_product_model_fixture`: partly closed. The gateway
  refuses basic identification with exception 1 and the child returns vendor and
  family; the gateway's product string was not obtained.
- [ ] `exact_protocol_version_encoding_fixture`: partly closed. The words are
  recorded as read at the gateway and the child; their encoding is Unknown.
- [x] `separately_qualified_child_unit_inventory_fixture`: closed for the
  observed tuple (child unit 1, one page, one entry).
- [x] `gateway_unit_100_topology`: closed for the observed tuple.
- [x] `completed_search_stable_sequence_capacity_fixture`: closed for the
  observed tuple by one before and after pair. The coding of the state value is
  a Hypothesis, and the bracket around the child inventory is Unknown.
- [x] `pairwise_negative_overlap_with_emma_fixture`: closed for the probes
  issued. EMMA probes at the S-Dongle path do not return an EMMA tuple, and the
  S-Dongle status reads are refused at an EMMA's unit 100 and at one inverter.
  The status reads at an EMMA's unit 0 stay open.
- [ ] Connected identity at the candidate's tuple, which the observed gateway
  did not name: it reports no product and no software. The A-05 build that the
  sanitized disposition names as its qualification target lies above the
  V200R022C10 floor and falls under the candidate, and the candidate's protocol
  word requires main revision 5 with a release revision from 0 onward.
- [ ] Name the child unit without a scan, and establish the product string of
  the gateway. A gateway timeout permits no child scan, inferred address, or
  extended-MEI fallback. Reconcile the disposition before claiming
  qualification.

Non-response proves neither absence nor incompatibility. Private functions
remain no-send under the native contract; the
[sanitized disposition](https://github.com/Project-Helianthus/helianthus-docs-modbus/blob/main/architecture/sdongle-qualification-disposition-v1.md)
provides application admission guidance under its separate AGPL license.

## SUN2000 and LUNA2000 closure, independently per family

- [ ] Pin the vendor document name and version and establish publishable facts
  before revising the native contract. The current source is inspection-only;
  its existence grants no redistribution or relicensing permission.
- [x] SUN2000 identity evidence: one observed exact tuple exists. The sanitized
  fixture is the registry companion's work.
- [ ] SUN2000 monitoring fixtures, LUNA2000 identity and monitoring fixtures,
  and executable negative overlap against SmartLogger, EMMA, and S-Dongle. A
  companion page alone closes none of these requirements.
- [x] An exact identity applicability contract for the observed SUN2000 tuple,
  covering model, firmware, and unit identity, exists in the identity contract.
- [x] Register maps for SUN2000 and the battery groups: the catalogue cards and
  the monitoring contract state them, and the driver selects, decodes, and reads
  with them.
- [ ] An exact qualification applicability contract for LUNA2000.

Battery identity stays Unknown. No model family or firmware carries a support
claim. That is a support state and sets no
software limit under the [software applicability
rule](monitoring-readonly-v1.md#software-applicability). An inverter identity
does not prove battery presence; a gateway child listing proves neither inverter
nor battery identity or capability. Optional absent groups remain unknown, never
numeric zero; optional-group exceptions retain last-known-good values where a
future profile permits, without invalidating an already identified unit.

## Power meter closure

- [x] The rule that a meter's electrical role is configuration and is never
  derived from registers is stated in the power-meter contract.
- [ ] The make, model, and firmware of each meter; the operator confirms them.
  The operator's family declaration is configuration, and the CT ratio and meter
  number are Unknown.
- [ ] The exposure path beyond the three observed (routed meter units behind the
  SmartLogger, the EMMA's unit 0, and the S-Dongle child): whether the
  SmartLogger path also serves meter values at unit 0.
- [ ] A meter class contract with an exact identity read. Until then no meter
  make or model is stated, and the driver publishes a meter without a role for
  each meter unit with a decoded value.

## Evidence retention and closure boundary

Preserve native observations and their identity, provenance, and version context;
document any application projection loss separately. Public examples must be
synthetic and self-contained, without private identifiers or captures. An invalid
inventory yields no partial admission or partial child list; that rule does not
authorize erasing unrelated valid last-known-good observations.

Software below a floor within its branch, missing discriminators, collisions,
unstable inventory, and exhausted bounds remain fail-closed under the linked
contracts. A build that no observation has seen is not an unknown version: it
inherits under the software applicability rule. Evidence never transfers between
gateway, inverter, and battery families. Closing any checklist item does not
itself register a profile or establish live qualification, production
acquisition, hardware acceptance, or parent-issue completion.

## Documents consulted

| Document title | Document version | Document date | Used for |
| --- | --- | --- | --- |
| SmartLogger V300R024C10SPC191 ModBus Interface Definitions | Issue 52 | 2025-06-06 | the V300R001C00 floor of the SmartLogger documentary entry (p. 15) |
| SmartLogger V300R024C10SPC210 ModBus Interface Definitions | Issue 49 | 2025-03-19 | the V300R001C00 floor of the SmartLogger documentary entry (p. 13) |
| SDongle V200R025C00SPC120 MODBUS Interface Definitions | Issue 01 | 2025-12-23 | the three models and the V200R022C10 floor of the S-Dongle candidate (pp. 8–9) and its protocol-version note (p. 9) |
| SDongle V200R022CC10 MODBUS Interface Definitions | Issue 02 | 2023-04-20 | the V200R022C10 floor for SDongleA-05 and SDongleB-06 (pp. 8–9) and the protocol-version note (p. 9) |
| Huawei gateway Modbus reference | reference baseline 2026-10-26.1 | 2026-10-26 | locating the floors and the protocol-version note in the documents above |

The checklist states these floors as the gateway contract does, and every other
row rests on the linked contracts and observations. No table, label, or text of
the documents is reproduced here.

**Copyright note.** The information on this page that is derived from the
SmartLogger documents listed above is attributed to Huawei Technologies Co.,
Ltd., which retains the copyright in those documents. This page states that
information in its own words and does not reproduce the documents. The CC0-1.0
dedication of this page covers its own expression only and does not relicense
those documents.

**Copyright note.** The information on this page that is derived from the
SDongle documents listed above is attributed to Huawei Digital Power
Technologies Co., Ltd., which retains the copyright in those documents. This
page states that information in its own words and does not reproduce the
documents. The CC0-1.0 dedication of this page covers its own expression only
and does not relicense those documents.

**Reference note.** The facts that the Documents consulted section attributes
to the Huawei gateway Modbus reference were taken through that independent
documentary work, whose contributors dedicate its original writing under
CC0-1.0. The vendor documents it cites keep their rights, as the copyright note
states. This page restates those facts in its own words and carries over none
of the reference's engineer-review or operational-authorization clauses.
