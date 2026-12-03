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
| `sunspec` | Select unit 1. Set `pv` with its system slot. Set `storage` with system, battery and native segment positions mapped to pack slots. Set `meter` with the site and segment positions, roles and any grid-connection slots. |
| `huawei.smartlogger`, `huawei.sdongle`, `huawei.emma` | Supply the routed unit allowlist. Set `pv` with its system slot. Set `huawei_storage` with the storage system and configured routed battery slots or the EMMA site battery slot. Set `huawei_meter` with the site, native unit or grid-point membership, roles and any grid-connection slots. |
| `protocol_ii` | Select `family` as MAX, MID or MAC and supply `unit_id`, the serial transport and `freshness`. This explicit choice enables the two documented FC04 input-register blocks, at 0 and 125 with 125 registers each. It does not create an automatically discovered profile. |
| `legacy_wall_connector` | Set the serial path through `transport` and supply the `compatibility` family. An optional `binding` carries `evse_id`, `connector_id`, `primary_id` and `secondary_id`. Supply `freshness` for bound publication. |
| `growatt_bms_rs485` | Set the serial path, baud, parity, stop bits, response timeout, maximum response delay and quiescence through `transport`. Set the native station `unit_id` and storage system and battery slots through the family block. |
| `tesla_gen3_hsc` | Set the serial path through `transport`. Supply the owned `charger` profile, configured EVSE and connector slots, `graph` attachment, and the `activation` echo count, turnaround budget and capture bounds through the family block. |

For a SunSpec endpoint, the optional `sunspec_models` array declares the native
model identifiers used to plan acquisition. Include Common model 1 and the
models the endpoint lists. An omitted or empty array keeps the full V1 registry.
A declared 700-series DER or 800-series battery model selects the V2 plan, with
listed V1-only models retained as companion decoders. The acquisition still
validates each observed model's identifier and length before decoding it.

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

## Native reads and qualified settings

The instance's registered native reads return retained observations. They do
not trigger a bus read. A scoped setting uses the current resource, binding
and capability published by its native owner. Replacing a generation withdraws
its setting registrations and qualified operations check current evidence,
including the source epoch. The next driver generation supplies its own routes.

Managed Huawei S-Dongle, SmartLogger, and EMMA TCP sessions use Huawei
native framing for padded identification pages. The Huawei profile still
validates the page and qualifies its routes and capabilities. A retained Huawei
PV observation keeps the last committed value, its original receipt and its
evidence. It is marked degraded with the native retention reason. The retention window continues from the
original receipt, including when another routed child supplies a new reading. A
definitive identity mismatch or confirmed removal withdraws that child's PV
facts and identity links. An incomplete listing leaves other routed children
in place. A fresh qualification for the withdrawn child binds its existing
resources through new native links.

A managed SunSpec instance starts with one chain acquisition for observation
and initial setting registration. Battery command registration reads the chain
under its model-definition revision when the observation schema cannot qualify
those models. Invoking a setting reads the current native chain before sending.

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

The Protocol II and legacy Wall Connector factory routes are part of
[Modbus registry issue #541](https://github.com/Project-Helianthus/helianthus-modbusreg/issues/541).
Their replays use synthetic transport fixtures.
