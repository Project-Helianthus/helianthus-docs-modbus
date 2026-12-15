# Managed Modbus factory

Status is proposed for the [managed factory delivery](https://github.com/Project-Helianthus/helianthus-modbusreg/pull/599).
The [gateway and add-on endpoint contract](modbus-multi-endpoint-runtime.md)
owns how their options reach this factory.

An embedding application links the Modbus registry's `driver.Factory` into
the ordinary [SemReg driver host](https://github.com/Project-Helianthus/helianthus-docs-semantic/blob/main/api/v1/driver-contract.md).
Select kind `modbusreg` and supply one `instance`, `enabled`, `transport` and
`options` record per endpoint. Use distinct instance keys for multiple endpoints
of one family. Planning validates the requested entry without opening the bus.
The host owns capability and resource identity for the configured instance.

The factory declares the registry's native family records to the host. A
managed family reports its composed module and version when the linked
registry has versioned build metadata. Qualification and public hardware
verification remain separate fields.

## Early Tesla observation

A host can call the Modbus factory's `DispatchEarly` method with the full
argument list, including the program name, before it parses configuration.
The factory handles `tesla-observe` when it is the first argument after the
program name. It passes the remaining arguments and the host context to the
observation runner and returns the runner's exit code. The command uses the
selected path with the receive-only Gen3 serial rate of 115200 baud. Other
commands continue through normal host startup.

## Endpoint options

Each TCP transport carries `endpoint` and `dial_timeout`. TCP options carry
`label`, `family`, the applicable routed `units`, and the resolved `pacing`
when supplied. The resolved `pacing.cycle` schedules subsequent TCP observations.
Huawei also honors its native next refresh time. Durations in these Go configuration operands use integer
nanoseconds. The SmartLogger label is also its configured link node slot.

| Family | Host inputs |
| --- | --- |
| `sunspec` | Select unit 1. Optionally set `sunspec_models`. Set `pv` with its system slot. Set `storage` with system, battery and native segment positions mapped to pack slots. Set `meter` with the site and segment positions, roles and any grid-connection slots. |
| `sunspec_rtu` (planned) | Select one inverter station with `unit_id`. Supply the managed serial `transport` and `pv` with its system slot and freshness policy. See [Managed SunSpec RTU](#managed-sunspec-rtu). |
| `huawei.smartlogger`, `huawei.sdongle`, `huawei.emma` | Supply the routed unit allowlist. Set `pv` with its system slot. Set `huawei_storage` with the storage system and configured routed battery slots or the EMMA site battery slot. Set `huawei_meter` with the site, native unit or grid-point membership, roles and any grid-connection slots. |
| `protocol_ii` | Select `family` as MAX, MID or MAC and supply `unit_id`, the serial transport and `freshness`. At startup, this explicit choice reads the two documented FC04 input-register blocks, at 0 and 125 with 125 registers each. It does not create an automatically discovered profile. |
| `legacy_wall_connector` | Set the serial path through `transport` and supply the `compatibility` family. An optional `binding` carries `evse_id`, `connector_id`, `primary_id` and `secondary_id`. Supply `freshness` for bound publication. |
| `growatt_bms_rs485` | Set the serial path, baud, parity, stop bits, response timeout, maximum response delay and quiescence through `transport`. Set the native station `unit_id` and storage system and battery slots through the family block. |
| `tesla_gen3_hsc` | Set the serial path through `transport`. Supply the owned `charger` profile, configured EVSE and connector slots, `graph` attachment, and the `activation` echo count, turnaround budget and capture bounds through the family block. |

An S-Dongle endpoint can list more than one routed child in `units`.
The provider qualifies each configured unit with its own model, basic
identification and inventory entry under the shared gateway guard. A child's
inventory must corroborate its unit before monitoring starts. An inventory
entry alone never adds a unit to the configured allowlist.

Provide the SemReg `freshness` policy with each requested publication group.
A complete policy names `policy_id`, `version`, `fresh_for_ns`,
`retain_for_ns` and `max_wall_uncertainty_ns`. These publication choices
carry the native provenance and keep each endpoint's assets separate. The host
can provision a startup deadline extension for a family that needs extra time
at its documented acquisition cadence. It can also reserve retained observation
capacity for the facts and history it needs. Both are SemReg host options.

The legacy Wall Connector listener receives at 9600 baud. The configured
primary and secondary IDs attribute matching heartbeat frames to the existing
EVSE and connector relation on the scoped asset. Valid frames without that
binding remain available as native observations. A pre-charge heartbeat
withdraws the previously published charging-state candidate for its bound
connector. The listener has no controller send or setting method.

## Managed SunSpec model declaration

`sunspec_models` is an optional array of numeric model IDs in TCP `options`
for `family: sunspec`. Planning rejects the option for other families.
Omitting it or setting it to `[]` selects the default V1 plan with the full
V1 decoder set. A nonempty list selects decoders for the listed IDs. Listing
an ID from 700 through 899 selects the V2 plan for DER or battery monitoring.
For example, `[1, 120, 701]` selects Common, a V1 nameplate companion and
DER AC measurement. `[1, 802]` selects Common and battery base monitoring.

The V2 plan also admits listed, supported V1 companions at their exact
declared lengths. Each companion retains its V1 decoder revision. The bounded
chain read retains occurrences in wire order, including raw words and
acquisition provenance. Unlisted or size-mismatched occurrences remain raw
without an admitted decoder. Listing an ID alone establishes neither decoder
support nor endpoint qualification.

When V2 is selected, the endpoint source descriptor and typed monitoring
publication carry V2 registry evidence. Publication uses the configured
groups and the applicable decoded facts. Model 701 active power keeps the DER
injection sign. See [SunSpec V2 monitoring capabilities](../protocols/sunspec/read-only-core-v2.md#monitoring-capabilities).

The declaration selects read-only acquisition. Native setting registration
uses the retained acquisition through the default V1 admission plan. Native
writes still require the existing V1 qualification, correlated readback and
generation fencing rules.

## Managed SunSpec RTU

Managed `sunspec` currently uses TCP and inverter unit 1. The existing
[production RTU endpoint](https://github.com/Project-Helianthus/helianthus-modbus/blob/main/rtu_production.go)
opens an explicitly configured Linux serial port and provides single-flight
FC03/FC04 reads with exchange evidence. The following planned factory selection
uses only FC03 on that transport. Implementation is tracked in
[ModbusReg #714](https://github.com/Project-Helianthus/helianthus-modbusreg/issues/714).
Periodic refresh is tracked in
[ModbusReg #720](https://github.com/Project-Helianthus/helianthus-modbusreg/issues/720).
For the inverter interface, device addressing and feature-specific software
floors, see [Datamanager 2.0 inverter RTU](../protocols/fronius/sunspec-family-applicability.md#datamanager-20-inverter-rtu).

This synthetic factory record illustrates the selection. Its path, station,
serial format, timing and freshness values are examples. Use the actual
configured station and serial format. Size the timing bounds for the
installation's response times.

```json
{
  "kind": "modbusreg",
  "instance": "example-serial-inverter",
  "enabled": true,
  "transport": {
    "serial_path": "/dev/example-rtu",
    "baud": 9600,
    "parity": "even",
    "stop_bits": 1,
    "response_timeout": 12000000000,
    "max_response_delay": 10000000000,
    "max_quiescence": 11000000000
  },
  "options": {
    "sunspec_rtu": {
      "unit_id": 7,
      "pv": {
        "system": "example-pv",
        "freshness": {
          "policy_id": "example-pv-freshness",
          "version": "1.0.0",
          "fresh_for_ns": "60000000000",
          "retain_for_ns": "300000000000",
          "max_wall_uncertainty_ns": "1000000000"
        }
      }
    }
  }
}
```

Planning selects exactly one family per instance. The `options.sunspec_rtu`
block is mutually exclusive with the TCP options and other serial family
blocks. The serial selection requires one integer `unit_id` from 1 through
247. Omission, broadcast unit 0 and reserved addresses are invalid. Use the
inverter's configured address. A valid station number alone establishes no
device identity. Planning validates the serial operands and PV system slot,
and requires a complete valid `pv.freshness` policy. TCP `units`,
`sunspec_models`, `pacing` and the separate meter and storage selections
belong to their existing routes.

Planning and construction perform no I/O. The plan claims the configured
serial path exclusively for the instance, with one owner across all units
on that port. The enabled instance opens it at startup. The existing RTU
validator requires a serial path and supported baud and framing (eight data
bits, parity `none`, `even` or `odd`, one or two stop bits). Durations are
integer nanoseconds. The response timeout is positive and at most 30 seconds.
The positive maximum response delay is at most that timeout. Maximum
quiescence exceeds the response delay and fits within the response timeout
plus the transport's inter-frame interval and its 60-second bound.

Set the optional `options.sunspec_rtu.pacing.cycle` as a JSON integer in
nanoseconds. Omission, as in the example, or zero runs acquisition only at
startup. A positive duration enables periodic refresh after a successful
startup. Planning rejects negative durations. The cycle schedules new chain
walks. The serial transport's response timeout and quiescence bounds govern
individual exchanges and recovery. The `pv.freshness` policy governs the
age and retention of published observations.

Startup and refresh use sequential, bounded FC03 holding-register requests on
the selected station. Admit only the signature and Common reads and the spans
derived by the [SunSpec chain walk](../protocols/fronius/sunspec-family-applicability.md#discovery-and-attribution).
Validate the signature, Common identity, model lengths and terminal before
admitting the chain. Retain structurally valid unknown blocks as raw words.
There is no port or station scan, automatic fallback to TCP or another unit,
or settings registration on this path.

The host scopes PV resource identity to the instance and configured `pv.system`.
Keep the configured endpoint identity and observed unit, Common identity,
model occurrence and register extent with the native evidence. Correlate
each receipt to its endpoint generation, request ID, unit, function and
span. Retain the native words, integrity and outcome, receipt and clock epoch.
Keep the serial path in the transport claim. Observations can advance only
after a complete, validated chain walk through the terminal, with current,
successful exchanges from one transport generation and clock epoch. A walk
that aborts, for example on a missing terminal reply or a wrong-unit reply,
leaves all prior observations at their original timestamps. Within a
completed walk, valid observations advance independently under the same
resource identity, using the terminal exchange's receipt. If an optional
observation is unavailable, its last-known-good value keeps its original
timestamp and ages under the configured freshness and retention policy.

Withdrawal fences the instance, cancels in-flight acquisition and prevents
late publication. Stop waits for the polling worker to exit before closing
the owned port. RTU transport faults fence the affected transport generation.
After bounded recovery or a new start, a fresh complete walk must establish
observations in the current generation. Retained observations cannot qualify
that generation.

The [managed TCP meter selection](#managed-sunspec-meter-units) continues to
address each configured meter on its own unit and receipt alongside the TCP
inverter on unit 1. RTU inverter configuration carries no meter bridge or
control route. Both the proposed serial behavior and its synthetic example
describe a software contract. Physical comparison is a separate task.

## Managed SunSpec meter units

Per-meter unit selection is planned in
[ModbusReg #716](https://github.com/Project-Helianthus/helianthus-modbusreg/issues/716).
The following contract describes that change. Deployed versions retain
meter selection by position on inverter unit 1 until they include it.

Each object in TCP `options.meter.meters` uses these JSON fields.

| Field | Type and meaning |
| --- | --- |
| `unit` | Optional integer from 1 through 247. This is the Modbus unit on the shared TCP endpoint. Omission selects the inverter unit, 1. Explicit unit 1 also uses the inverter chain. |
| `position` | Required unsigned 32-bit integer of at least 2. This is the one-based model occurrence in that unit's SunSpec chain, with the initial Common model at position 1. |
| `role` | String. An omitted or empty role leaves the meter unassigned. The configured roles are `feeder` and `grid_connection`. |
| `grid_connection` | String. The `grid_connection` role requires a nonempty slot listed in `options.meter.grid_connections` and a nonempty `options.meter.site`. Other roles require this field to be empty or omitted. |

Planning rejects invalid units, positions and roles, duplicate effective
`(unit, position)` pairs, and invalid or repeated grid-connection assignments.
An omitted unit and explicit unit 1 at the same position form a duplicate.
A unit can serve different positions, and distinct units can use the same
position. Role and grid membership come from configuration.

The [Fronius family applicability table](../protocols/fronius/sunspec-family-applicability.md#device-and-interface-evidence)
lists Datamanager TCP bridge unit 240 and GEN24's configurable meter address,
whose factory default is 200. The following redacted JSON excerpts show
separate configurations with synthetic slot names. Use the actual configured
meter unit and position. Family identity alone never selects a meter unit
or triggers a probe.

Datamanager

```json
{
  "options": {
    "meter": {
      "site": "example-site",
      "grid_connections": ["example-grid"],
      "meters": [
        {"unit": 240, "position": 2, "role": "grid_connection", "grid_connection": "example-grid"}
      ]
    }
  }
}
```

GEN24

```json
{
  "options": {
    "meter": {
      "site": "example-site",
      "grid_connections": ["example-grid"],
      "meters": [
        {"unit": 200, "position": 2, "role": "grid_connection", "grid_connection": "example-grid"}
      ]
    }
  }
}
```

At startup and during refresh, the factory attempts bounded FC03 holding
register reads on explicitly configured external meter units. Each external
unit needs its own complete SunSpec chain, including the signature, Common
model and terminal, and replies correlated to that unit's requests.
Publication requires a supported meter occurrence at the configured position
and carries that unit's native evidence and its own receipt. A successful
refresh advances the existing meter observation under the same identity.

A missing, incomplete or wrong-unit meter reply yields no new meter
observation. An optional meter read failure leaves independently valid
inverter observations available. When the meter has a last-known-good
observation, it keeps its original receipt and ages under the configured
freshness and retention policy. The examples establish configuration shape.
Live availability and qualification depend on the endpoint's actual replies.

The factory keeps one transport claim for the shared TCP endpoint.
`options.units` continues to select only inverter unit 1, which remains
the default when that list is omitted. External meter acquisition uses
FC03 only. Inverter writes and the PV and storage control routes continue
to target inverter unit 1 under their existing qualification rules.

## Managed Huawei PV child identity

A timeout, incomplete reply or incomplete inventory preserves the routed
child's admitted facts and identity links under the existing freshness policy.
Definitive identity loss withdraws the affected child's facts and identity
links. Sibling publications and bindings stay in place.

A newly qualified observation restores publication for the same stable
resources through fresh bindings. The earlier identity links remain withdrawn.
Incomplete or stale observations cannot restore a withdrawn child.

This behavior belongs to the managed projection and adds no native wire or
write capability. The [managed-host regression replay](https://github.com/Project-Helianthus/helianthus-modbusreg/issues/625)
covers withdrawal and requalification.

## Native reads and qualified settings

The instance's registered native reads return retained observations. They do
not trigger a bus read. A scoped setting uses the current resource, binding
and capability published by its native owner. Replacing a generation withdraws
its setting registrations and qualified operations check current evidence,
including the source epoch. The next driver generation supplies its own routes.

An admitted SunSpec storage setting publishes its readback on the same
interface observation that periodic polls update. A later receipt advances
that candidate's revision while preserving its identity.

Growatt's instance-root diagnostic method `observe-growatt-storage` takes an
empty JSON object. It performs an explicit refresh of the admitted BMS
profile, publishes the current typed observations and returns the native
status. Its response has `Status` for the typed base values, `Slices` for
the four base register windows, `Receipt` for the acquisition evidence and
`Diagnostic` for the three diagnostic windows and their typed values. The
diagnostic is null when those windows do not supply a complete diagnostic.
Detached reads of diagnostic values absent from the latest published
observation report them as unavailable. Fencing cancels an active refresh and
prevents new refreshes.

### Requested Growatt observation members

This subsection states the requested contract for the schema
`modbus.storage.growatt.observe/v1`. It is a coordinated native-producer
change, not a description of the response that is deployed today. The
currently deployed response carries only `Status`, `Slices`, `Receipt` and
`Diagnostic`. A reader must not assume that the three members below are
present until the native producer delivers them. The gateway passes the
native result through unchanged and holds no Growatt protocol knowledge of its
own. The change defines no new command, changes no profile admission and
implies no hardware validation.

| Member | Requested meaning |
| --- | --- |
| `UnitID` | The station unit of the same correlated base observation that supplied `Status` and `Slices`. It is the unit that observation was read and correlated for, not a constant and not a configuration default. |
| `Profile` | The existing read-only profile identifier `growatt.bms.rs485.1xsxxp.v2_02.readonly.v1`. It names the admitted read-only profile and adds no other profile. |
| `Qualified` | True only when the current response carries a decoded, correlated base observation with a valid `Receipt` for that profile. It does not assert write support, installation qualification or completeness of the diagnostic. |

The new members use the member casing of the existing four. They add to the
response; every existing native value keeps its meaning and its value.

- The acquisition stays the four base reads followed by the three optional
  diagnostic reads. The change adds no read, no default, no timeout and no
  admission gate.
- A missing or incomplete diagnostic leaves `Diagnostic` null. It does not
  change `Qualified`, which reports the base observation alone.
- A failed base read returns an error and no status, as it does today. No
  response with `Qualified` true is produced from it.
- Whether the native owner emits `Qualified` as false in any response, rather
  than returning an error, is not established by the public references and
  stays unknown here. A consumer treats only an explicit true as qualified.

The prior gateway-side Growatt BMS result already names this profile and a
qualified flag. The [prior envelope](https://github.com/Project-Helianthus/helianthus-gateway/issues/1947),
the [synthetic replay that showed the three members missing](https://github.com/Project-Helianthus/helianthus-gateway/issues/1952)
and the [semantic comparison that needs them](https://github.com/Project-Helianthus/helianthus-docs-semantic/issues/306)
are the public evidence. The native read set stays as described in the
[published BMS profile](../protocols/growatt/bms-rs485-1xsxxp-v202.md).
The producer change itself remains open in the registry repository.

The Gen3 instance can register `configure_persistent_current` only when
the native owner qualifies the current-only schema and its t7/t8 response
window. The method takes `max_output_current_amps`, `operation_identity`
and an RFC 3339 `deadline`. When available, it uses the started reader and
keeps the native outcome and retained ADUs separate from a publication
error. The managed plan refuses a current-only qualifier in configuration.
The synthetic replay supplies it after construction and before startup.
The [published Gen3 contract](../protocols/tesla/gen3-current-limit-operation-v1.md)
still leaves omitted-settings behavior unspecified for production profiles.

After a TCP socket loss, a subsequent acquisition uses the transport's
reconnect backoff and opens a fresh connection. An uncertain setting keeps its
original disposition and is never resent as part of recovery. Huawei requires
current qualification for the routed child on the recovered connection before
another setting can reach the wire.

| Family | Native contract that owns the setting |
| --- | --- |
| SunSpec | The admitted model and live native span govern [PV controls](../protocols/sunspec/controls-v1.md) and [storage watts](../protocols/sunspec/bess-controls-v1.md). |
| Huawei | Routed child and current gateway evidence select the applicable [monitoring profile](../protocols/huawei/sun2000-inverter-catalogue-v1.md). A named model in the catalogue alone carries no write authority. A setting uses the selected profile's native register definition and confirmation evidence. |
| Growatt Protocol II | The [read-only profile](../protocols/growatt/protocol-ii-readonly-v1.md) governs the FC04 reads and native observations. The factory uses the configured freshness policy when it publishes the inverter, PV system, DC inputs and AC phase facts. |
| Legacy Wall Connector | The [passive heartbeat contract](../protocols/tesla/legacy-wall-connector-rs485.md) governs allocation, actual current and charging state. |
| Growatt RS-485 BMS | The [published BMS profile](../protocols/growatt/bms-rs485-1xsxxp-v202.md) supplies native and semantic observations. |
| Tesla Gen3 Wall Connector | The [qualified provisional current contract](../protocols/tesla/gen3-current-limit-operation-v1.md) governs native configured current, eligible requests and correlated readback. |

The [early observation entry point](https://github.com/Project-Helianthus/helianthus-modbusreg/issues/540)
and the [explicit factory routes](https://github.com/Project-Helianthus/helianthus-modbusreg/issues/541)
use synthetic transport replays in the registry tests.
