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

After a TCP socket loss, a subsequent acquisition uses the transport's
reconnect backoff and opens a fresh connection. An uncertain setting keeps its
original disposition and is never resent as part of recovery. Huawei requires
current qualification for the routed child on the recovered connection before
another setting can reach the wire.

| Family | Native contract that owns the setting |
| --- | --- |
| SunSpec | The admitted model and live native span govern [PV controls](../protocols/sunspec/controls-v1.md) and [storage watts](../protocols/sunspec/bess-controls-v1.md). |
| Huawei | Routed child and current gateway evidence select the applicable [monitoring profile](../protocols/huawei/sun2000-inverter-catalogue-v1.md). A named model in the catalogue alone carries no write authority. A setting uses the selected profile's native register definition and confirmation evidence. |
| Growatt RS-485 BMS | The [published BMS profile](../protocols/growatt/bms-rs485-1xsxxp-v202.md) supplies native and semantic observations. |
| Tesla Gen3 Wall Connector | The [qualified provisional current contract](../protocols/tesla/gen3-current-limit-operation-v1.md) governs native configured current, eligible requests and correlated readback. |
