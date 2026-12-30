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
nanoseconds. The SmartLogger label is also its configured link node slot. The
serial families take their [read cycle](#serial-read-cycle) from the family
block.

An endpoint can name only its connection: the `transport` record with `label`,
`family`, `units` and `pacing`. For `sunspec`, `units` names the
[inverter units](#managed-sunspec-inverter-units) to read, and omitted `units`
selects unit 1. A Huawei endpoint names its routed children in `units`. Without
`pacing`, a TCP endpoint acquires at startup only. The values such an endpoint
publishes are listed under [Values without a block](#values-without-a-block).

| Family | Host inputs |
| --- | --- |
| `sunspec` | Optionally set `units`, one or more different inverter units from 1 to 247; the default is unit 1. Optionally set `sunspec_models`. Optionally set `pv` with a system slot and freshness policy, `storage` with system, battery and native segment positions mapped to pack slots, and `meter` with the site and segment positions, roles and any grid-connection slots. |
| `sunspec_rtu` | Select one inverter station with `unit_id`. Supply the managed serial `transport`. Optionally set `pv` with a system slot and freshness policy, and `pacing.cycle`. See [Managed SunSpec RTU](#managed-sunspec-rtu). |
| `huawei.smartlogger`, `huawei.sdongle`, `huawei.emma` | Supply the routed unit allowlist. An S-Dongle requires it. Optionally set `pv` with a system slot and freshness policy; an EMMA `pv` block must state the freshness policy. Optionally set `huawei_storage` with the storage system and configured routed battery slots or the EMMA site battery slot, and `huawei_meter` with the site, native unit or grid-point membership, roles and any grid-connection slots. |
| `protocol_ii` | Select `family` as MAX, MID or MAC and supply `unit_id` and the serial transport. `freshness`, `pacing.cycle` and the supplied [`identity`](#supplied-identity-evidence) are optional. At startup and on each [read cycle](#serial-read-cycle), this explicit choice reads the two documented FC04 input-register blocks, at 0 and 125 with 125 registers each. It does not create an automatically discovered profile. |
| `legacy_wall_connector` | Set the serial path through `transport.serial_path` and supply `compatibility`: `build_confirmed`, `family_compatible` or `unknown`. An optional [`binding`](#older-wall-connector-binding) names `station`, `evse` and `connector` by label and gives `primary_id` and `secondary_id`. `freshness` is optional. |
| `growatt_bms_rs485` | Set the serial path, baud, parity, stop bits, response timeout, maximum response delay and quiescence through `transport`. Set the native station `unit_id` through the family block. The storage `system` and `battery` slots, `freshness` and `pacing.cycle` are optional. |
| `tesla_gen3_hsc` | Set the serial path through `transport`. Supply the owned `charger` profile, configured EVSE and connector slots, `graph` attachment, and the `activation` echo count, turnaround budget and capture bounds through the family block. |

An S-Dongle endpoint can list more than one routed child in `units`.
The provider qualifies each configured unit with its own model, basic
identification and inventory entry under the shared gateway guard. A child's
inventory must corroborate its unit before monitoring starts. An inventory
entry alone never adds a unit to the configured allowlist.

An S-Dongle endpoint needs its `units`. Without them, or with the gateway unit
100 among them, the factory refuses the instance as a
[rejected configuration](#errors-without-a-retry). A SmartLogger or EMMA
endpoint without `units` reads no routed child, so it publishes no inverter,
child battery or routed meter.

The connection-only PV and Growatt pack defaults on this page are the change in
[ModbusReg #733](https://github.com/Project-Helianthus/helianthus-modbusreg/pull/733).
A registry version without it publishes PV values only from a `pv` block,
requires `freshness` in each publication block and requires `pv.system` on
SunSpec RTU.

The Huawei battery and meter defaults and the EMMA PV default are the change in
[ModbusReg #762](https://github.com/Project-Helianthus/helianthus-modbusreg/pull/762).
The SunSpec battery and meter defaults and the `protocol_ii` freshness default
are the change in
[ModbusReg #769](https://github.com/Project-Helianthus/helianthus-modbusreg/pull/769).
The [failed start](#failed-start-and-retry) classes, causes and retries are the
change in
[ModbusReg #775](https://github.com/Project-Helianthus/helianthus-modbusreg/pull/775).

The [serial read cycle](#serial-read-cycle) is the change in
[ModbusReg #779](https://github.com/Project-Helianthus/helianthus-modbusreg/pull/779).
A registry version without it takes no `pacing` for `growatt_bms_rs485` and
`protocol_ii`, reads them at startup only, and reads `sunspec_rtu` again only
with a positive cycle. The
[binding by labels](#older-wall-connector-binding) is the change in
[ModbusReg #781](https://github.com/Project-Helianthus/helianthus-modbusreg/pull/781).
A registry version without it takes `evse_id` and `connector_id` in place of the
three labels, and requires `freshness` with a binding.
[Several inverter units](#managed-sunspec-inverter-units) and the decoding of
the 700 and 800 series on an endpoint with blocks are the change in
[ModbusReg #780](https://github.com/Project-Helianthus/helianthus-modbusreg/pull/780).
A registry version without it takes only unit 1 as a `sunspec` inverter unit and,
without `sunspec_models`, chooses those series only for an endpoint without a
block.

### Proposed contracts and minimum revisions

This page states some contracts before their implementation is merged. A proposed
contract describes no released behavior: a build without the named change does
not have it. "On main" means that the change is merged. It does not name a tagged
version.

| Contract | Minimum revision | State |
| --- | --- | --- |
| [Several inverter units](#managed-sunspec-inverter-units) in the factory | A registry with [ModbusReg #780](https://github.com/Project-Helianthus/helianthus-modbusreg/pull/780) | On main |
| [Several `sunspec` units](#unit-list-size-and-unit-addresses) in the gateway's endpoints document | A gateway with the change for [gateway #1998](https://github.com/Project-Helianthus/helianthus-gateway/issues/1998), which requires ModbusReg #780 | Proposed |
| [Declared Huawei status reply](#declared-reply-of-the-huawei-status) | A registry with [ModbusReg #794](https://github.com/Project-Helianthus/helianthus-modbusreg/pull/794) | Proposed |
| [Protocol II identity evidence and register points](#protocol-ii-identity-evidence-and-register-points) | A registry with [ModbusReg #795](https://github.com/Project-Helianthus/helianthus-modbusreg/pull/795) | Proposed |
| [Protocol II run state symbols](#protocol-ii-run-state-and-pv-relations) | A registry with [ModbusReg #798](https://github.com/Project-Helianthus/helianthus-modbusreg/pull/798) | Proposed |
| [Protocol II PV relations](#protocol-ii-run-state-and-pv-relations) | A registry with a change for [gateway #2030](https://github.com/Project-Helianthus/helianthus-gateway/issues/2030); no revision is named | Proposed |
| [Unit conflict of a SunSpec read](#a-reply-that-names-another-unit) | A registry with the change for [ModbusReg #791](https://github.com/Project-Helianthus/helianthus-modbusreg/issues/791), which requires a transport with [Modbus #166](https://github.com/Project-Helianthus/helianthus-modbus/pull/166) | Proposed; the transport change is on main |
| [Retained points of Protocol II and the Gen 3 charger](#retained-points-of-protocol-ii-and-the-gen-3-charger) | A registry with [ModbusReg #804](https://github.com/Project-Helianthus/helianthus-modbusreg/pull/804) | Proposed |

### Serial read cycle

`growatt_bms_rs485`, `protocol_ii` and `sunspec_rtu` read the device at startup
and then on a cycle while the instance runs. `pacing.cycle` in the family block
is the time between the starts of two cycles, an integer in nanoseconds. It is
the only member of this `pacing`. An omitted cycle and a cycle of zero both take
30 s. Planning refuses a negative cycle.

A failed cycle publishes nothing. The former values keep their receipt and age
under their freshness policy until a cycle succeeds. After a transport fault the
next cycle recovers the serial line, and opens the port again when the line
cannot recover. The instance does not start again. The resources keep their
identifiers, and the native members answer with the last reading.
`observe-growatt-storage` reads the battery between cycles. A `protocol_ii`
inverter publishes either its operating status or its fault; a later reading
withdraws the one it no longer states. The default is in
[modbus_factory_poll.go](https://github.com/Project-Helianthus/helianthus-modbusreg/blob/main/driver/modbus_factory_poll.go).

### Older Wall Connector binding

The `legacy_wall_connector` listener receives at 9600 baud. It has no controller
send or setting method. `compatibility` is required and names the tier of the
[legacy contract](../protocols/tesla/legacy-wall-connector-rs485.md#qualification).
With `unknown`, the listener publishes nothing from a `binding`.

`binding` is optional. A `binding` holds these members, all of them required.

| Member | Type and meaning |
| --- | --- |
| `station` | Nonempty label of the charging station |
| `evse` | Nonempty label of its charger |
| `connector` | Nonempty label of the charger's connector |
| `primary_id` | Integer from 0 to 65535, the routing number of the heartbeat initiator |
| `secondary_id` | Integer from 0 to 65535, the routing number of the responding Wall Connector. It differs from `primary_id` |

The listener creates the station, the charger, the connector and their two
relations, station to charger and charger to connector, with the first `FDE0`
response that goes from `secondary_id` to `primary_id`. It publishes the
allocated current, the actual current and the charging state on them. Their
identifiers follow the instance and the three labels and stay the same across a
restart. A heartbeat for other routing numbers publishes nothing. It, and any
valid heartbeat without a binding, remains available as a native observation. A
pre-charge heartbeat withdraws the previously published charging-state candidate
for its bound connector. The rules are in
[modbus_factory_legacy.go](https://github.com/Project-Helianthus/helianthus-modbusreg/blob/main/driver/modbus_factory_legacy.go).

### Values without a block

`sunspec`, `sunspec_rtu` and the three Huawei families publish PV values without
a `pv` block. `growatt_bms_rs485` publishes its battery pack from the family
block, without a `system`, `battery` or `freshness` member. Over Modbus TCP,
battery and meter values need no block either. Besides the transport address,
`dial_timeout` and `label`, a SunSpec endpoint needs only its `family`, and a
Huawei endpoint its `family` and `units`.

With several `sunspec` `units`, the `sunspec` row applies to each unit.

| Family | Inverter | Battery | Meter |
| --- | --- | --- | --- |
| `sunspec` | The inverter and its PV system | A pack with its DC interface for each device of the chain that shows storage | Each meter model of the chain |
| `huawei.smartlogger`, `huawei.sdongle` | Each routed inverter | The battery of each child that shows a storage unit | Each meter with a decoded value |
| `huawei.emma` | Each routed inverter | The battery of each child that shows a storage unit, and the site battery | Each meter with a decoded value, the built-in sensor included, and the grid point with its load |

The families form the blocks differently:

- SunSpec forms the battery and meter only when the options hold no `pv`,
  `storage` or `meter` block. With any one of them, `{}` included, the endpoint
  publishes what its blocks state: a `pv` block alone gives no battery and no
  meter.
- Huawei forms each of `pv`, `huawei_storage` and `huawei_meter` that the
  options do not hold, one by one. A held `huawei_storage` block publishes the
  batteries it lists and the EMMA site battery it names. A held `huawei_meter`
  block publishes the meters and grid points it lists.

A SunSpec device shows storage through an admitted storage model other than the
rating Model 120, or through a Model 714 port of type storage. Without
`sunspec_models`, the driver [chooses the 700 and 800
series](#managed-sunspec-model-declaration) for a chain that carries them. So
without a block the endpoint also publishes the batteries of Models 713, 714 and
802 through 805 and, on a chain without a 100 series inverter model, the values
of Model 701. These come from the same chain walk, with no further request.
Without a block, only the chains of the inverter units supply meters; a meter on
another unit needs a [`meter` block](#managed-sunspec-meter-units).

A meter found without a block has no role. It publishes the values of its single
phases and line pairs and the energy counters whose direction is stated, and no
grid power: no grid exchange, import or export power, no total reactive or
apparent power, no total power factor and no frequency. Its total power stays a
native value. A meter in a `meter` or `huawei_meter` block publishes no grid
power without the `grid_connection` role. A grid value needs such a meter, or a
Huawei grid point, bound to a declared grid connection. The
counters of SmartLogger meters and of the EMMA built-in sensor state no
direction and stay native. On an S-Dongle the meter status word is not decoded,
so a child that answers the meter area gives a meter whatever its values are.
Without a grid connection the EMMA grid point publishes its two energy counters
and the load, and no exchange power. No storage system, site or grid connection
is formed. The rules are in
[modbus_factory_defaults.go](https://github.com/Project-Helianthus/helianthus-modbusreg/blob/main/driver/modbus_factory_defaults.go),
[modbus_factory_sunspec.go](https://github.com/Project-Helianthus/helianthus-modbusreg/blob/main/driver/modbus_factory_sunspec.go) and
[modbus_factory_huawei.go](https://github.com/Project-Helianthus/helianthus-modbusreg/blob/main/driver/modbus_factory_huawei.go).

### Blocks, setting owners and freshness

An explicit block wins and is still validated. The factory uses the slots and
policy the block holds and applies a default only to an omitted one. An
explicit `pv.freshness` applies to every PV value, of every kind. Where a
default exists, a `freshness` that is present must still be complete: planning
refuses a partial or empty object instead of replacing it. A `storage`, `meter`,
`huawei_storage`, `huawei_meter` or `protocol_ii` member without `freshness`
takes the default below, as does a `legacy_wall_connector` member with a
`binding`. A `legacy_wall_connector.freshness` is checked and used only with a
`binding`. An EMMA `pv` block has no default: it states its `freshness`.

On SunSpec TCP, SmartLogger and S-Dongle, a `pv` block, an empty one included,
also enables the PV setting owners under their existing qualification rules.
Without the block the endpoint publishes PV values, starts no PV setting owner
and declares no PV setting route. SunSpec TCP native setting methods are
registered either way. With no `pv`, `storage` or `meter` block, SunSpec TCP
startup walks the chain of each unit once: the native setting owner replays the
replies of the monitoring walk.

The battery follows the same rule. The storage setting owners start only with a
`storage` or `huawei_storage` block, under their existing qualification rules;
Huawei storage settings also need `huawei_storage.system`. Without the block the
endpoint publishes the battery, starts no storage setting owner and declares no
storage setting route. A `huawei.emma` endpoint without a `pv` block starts no PV
setting owner either.

A complete policy names `policy_id`, `version`, `fresh_for_ns`,
`retain_for_ns` and `max_wall_uncertainty_ns`. Every default policy has version
`1.0.0` and a maximum wall uncertainty of 0.

| Family or block | Value kind | Default `policy_id` | Fresh for | Retained for |
| --- | --- | --- | --- | --- |
| `sunspec`, `sunspec_rtu` | Telemetry: every PV value outside the next two rows | `pv.telemetry.fast.v1` | 30 s | 300 s |
| `sunspec`, `sunspec_rtu` | Energy: every PV value in joules | `pv.accumulator.v1` | 900 s | 86400 s |
| `sunspec`, `sunspec_rtu` | Status: `pv.status.operating`, `pv.status.derating` and `pv.status.fault` | `pv.status.v1` | 60 s | 600 s |
| `huawei.smartlogger`, `huawei.sdongle`, `huawei.emma` | Telemetry, energy and status | `pv.telemetry.fast.v1` | 60 s | 300 s |
| `meter` | Every SunSpec meter value | `pv.telemetry.fast.v1` | 30 s | 300 s |
| `huawei_meter` | Every Huawei meter and load value | `pv.telemetry.fast.v1` | 60 s | 300 s |
| `protocol_ii` | Every value | `pv.telemetry.fast.v1` | 30 s | 300 s |
| `growatt_bms_rs485`, `storage`, `huawei_storage` | Every battery value | `policy:gateway-storage-native-receipt` | 60 s | 300 s |
| `legacy_wall_connector` | Every heartbeat value | `evse.telemetry.fast.v1` | 60 s | 300 s |

The policies are in
[modbus_factory_defaults.go](https://github.com/Project-Helianthus/helianthus-modbusreg/blob/main/driver/modbus_factory_defaults.go);
`protocol_ii` applies its default in
[modbus_factory_protocol2.go](https://github.com/Project-Helianthus/helianthus-modbusreg/blob/main/driver/modbus_factory_protocol2.go)
and `legacy_wall_connector` in
[modbus_factory_legacy.go](https://github.com/Project-Helianthus/helianthus-modbusreg/blob/main/driver/modbus_factory_legacy.go).

### Resource slots

When no `pv.system` is named, a SunSpec inverter and its PV system share one
anchor slot, a digest of the Common manufacturer, model and serial. On a
`sunspec` unit other than 1 the slot also ends in `.unit-<unit>`, so units that
state the same identity stay separate devices. If any of the three is blank,
the slot is `unit-<unit>.position-<position>`, from the unit and the Common
model's position in the chain. A named `pv.system` replaces the PV system slot
of every unit; each inverter keeps its own.
[Huawei anchors](#managed-huawei-pv-child-identity) follow the label and routed
unit. The SunSpec rule is in
[pv/sunspec.go](https://github.com/Project-Helianthus/helianthus-modbusreg/blob/main/driver/pv/sunspec.go).

A `growatt_bms_rs485` endpoint with no `battery` publishes the pack alone. The
pack slot is a digest of the host's asset ID, whether or not slots are named.
No battery or storage system resource is formed, and those relations stay
unknown. `battery` adds the battery, and `system` then adds the storage system;
`system` alone adds neither. Without a block, SunSpec forms no battery or
storage system resource, and Huawei forms a battery for each child that shows
one but no storage system. In a held storage block an omitted `system` stays
unset, as does an omitted SunSpec `battery`. The Growatt pack slot rule is in
[storage/ids.go](https://github.com/Project-Helianthus/helianthus-modbusreg/blob/main/driver/storage/ids.go).

The other slots used without a block are these. `<label>` is the endpoint label
and `<unit>` the routed or inverter unit.

| Family | Resource | Slot | Source |
| --- | --- | --- | --- |
| `sunspec` | Battery pack, with its interface `dc` | `unit-<unit>.position-<n>`, where `<n>` is the position of the Common model | [storage/sunspec.go](https://github.com/Project-Helianthus/helianthus-modbusreg/blob/main/driver/storage/sunspec.go) |
| `sunspec` | Pack of a Model 714 storage port | `unit-<unit>.position-<n>-port-<i>` | [storage/sunspec.go](https://github.com/Project-Helianthus/helianthus-modbusreg/blob/main/driver/storage/sunspec.go) |
| `sunspec` | Meter | `unit-<unit>.position-<n>`, where `<n>` is the position of the meter model | [meter/relations.go](https://github.com/Project-Helianthus/helianthus-modbusreg/blob/main/driver/meter/relations.go) |
| Huawei | PV system and inverter of a child | `<label>/<unit>` and `<label>/<unit>#1` | [pv/huawei.go](https://github.com/Project-Helianthus/helianthus-modbusreg/blob/main/driver/pv/huawei.go) |
| Huawei | Battery of a child | `<label>/<unit>` | [storage/huawei.go](https://github.com/Project-Helianthus/helianthus-modbusreg/blob/main/driver/storage/huawei.go) |
| Huawei | Meter, with its native values on `<label>/<unit>/meter` | `<label>/<unit>` | [meter/huawei.go](https://github.com/Project-Helianthus/helianthus-modbusreg/blob/main/driver/meter/huawei.go) |
| `huawei.emma` | Site battery, grid point meter and load | `<label>/site` | [modbus_factory_defaults.go](https://github.com/Project-Helianthus/helianthus-modbusreg/blob/main/driver/modbus_factory_defaults.go) |
| `protocol_ii` | Inverter, PV system, DC inputs and AC phases | `inverter`, `system`, `input-<n>` and `phase-<n>` | [modbus_factory_protocol2.go](https://github.com/Project-Helianthus/helianthus-modbusreg/blob/main/driver/modbus_factory_protocol2.go) |
| `legacy_wall_connector` | Station, charger and connector | The `station`, `evse` and `connector` labels | [evse/reader/legacy_graph.go](https://github.com/Project-Helianthus/helianthus-modbusreg/blob/main/driver/evse/reader/legacy_graph.go) |

The factory supplies anchors and the host allocates resource IDs. The host
returns an existing resource ID only when its identity store holds the entry
for that anchor. Otherwise it allocates a new one. For a complete SunSpec
Common identity on unit 1 and for SmartLogger and S-Dongle children, the
default PV slots are the ones `helianthus-gateway` anchors the same devices on. A host whose
identity store holds those entries therefore keeps their IDs. The Growatt pack
slot matches an earlier entry only when both used the same asset ID.

These publication choices carry the native provenance and keep each endpoint's
assets separate. The host can provision a startup deadline extension for a
family that needs extra time at its documented acquisition cadence. It can also
reserve retained observation capacity for the facts and history it needs. Both
are SemReg host options.

## Failed start and retry

A failed start is either retried or reported as a rejected configuration. A
retried failure carries one of four classes, `DIAL_FAILED`, `TIMEOUT`,
`TRANSPORT_CLOSED` or `OTHER`, and a short cause. No cause names an address,
port or device path. The classes and causes are in
[modbus_start_failure.go](https://github.com/Project-Helianthus/helianthus-modbusreg/blob/main/driver/modbus_start_failure.go).

Every family plans a persistent start retry, without end. The delay starts at
1 s, is limited to 5 s and has no jitter. A TCP endpoint takes
`pacing.backoff_floor` and `pacing.backoff_ceiling` instead when they are set.
The times are in
[modbus_factory_plan.go](https://github.com/Project-Helianthus/helianthus-modbusreg/blob/main/driver/modbus_factory_plan.go) and, for the Gen 3
charger, [modbus_factory_gen3.go](https://github.com/Project-Helianthus/helianthus-modbusreg/blob/main/driver/modbus_factory_gen3.go).

A device that does not answer a start is therefore shown as an instance that
waits for its next attempt, with the class, the cause and the time of that attempt. The
same instance runs once the device answers, with no new operator decision.

| Class | Cause | Failure |
| --- | --- | --- |
| `DIAL_FAILED` | `the connection was refused` | The TCP connection is refused. |
| `DIAL_FAILED` | `the device is unreachable` | No route to the host, or the network is unreachable. |
| `DIAL_FAILED` | `the connection could not be opened` | Another TCP connection failure. |
| `DIAL_FAILED` | `the serial port could not be opened`, with the system error text where there is one | The serial device is absent or does not open. |
| `TIMEOUT` | `the connection attempt timed out` | The TCP connection does not complete. |
| `TIMEOUT` | `the device did not answer in time` | A request gets no reply. |
| `TRANSPORT_CLOSED` | `the device closed the connection` | The connection ends or the serial device goes away. |
| `TRANSPORT_CLOSED` | `the request could not be sent to the device` | The request write fails. |
| `TRANSPORT_CLOSED` | `the serial connection was closed or lost` | A running `legacy_wall_connector` listener loses its line and reports a terminal failure. |
| `OTHER` | `the device answered with Modbus exception <code>` | The device refuses the read. |
| `OTHER` | `the answer of the device is not a valid Modbus reply` | The reply is malformed. |
| `OTHER` | `the answer is not that of the expected device` | The replies are not those of the configured device. |
| `OTHER` | `the device answered for unit <received> instead of unit <requested>` | Proposed. A `sunspec` read has a [unit conflict](#a-reply-that-names-another-unit). |
| `OTHER` | `the charger activation failed` | The Gen 3 activation fails for no other listed reason. |

A `sunspec` start fails when no inverter unit was read; one failed unit of
several does not fail it.
A Huawei start fails when its first read cycle loses the connection or gets no
reply at all. A Modbus exception or an invalid reply is an answer, so it does
not fail the start by this rule. An S-Dongle start ends with `TIMEOUT` when its
first three requests get no reply, within the host's default start budget of
30 s. A Gen 3 charger start takes its class and cause from the failed charger
lifecycle, which keeps the decision to retry. The S-Dongle request limit is in
[modbus_factory_huawei.go](https://github.com/Project-Helianthus/helianthus-modbusreg/blob/main/driver/modbus_factory_huawei.go).

These rules cover a start. After it, a periodic read that fails gives no new
value, and the earlier ones age under their freshness policy. A Huawei instance
also reports its last poll in
[`read-instance-status`](#retained-observations-and-status).

### A reply that names another unit

This is the proposed change for
[ModbusReg #791](https://github.com/Project-Helianthus/helianthus-modbusreg/issues/791).
It applies to reads over Modbus TCP. The transport drops a reply that does not
match its request and keeps the facts of the frame as evidence. The driver
reports a unit conflict only when all of these hold for one dropped frame:

- its transaction identifier is present, zero included, and the transport states
  that the transaction was `active` when the frame arrived;
- it arrived on the connection of the read, and both its generation and the
  active generation are that of the read;
- the request of that transaction has the unit and function of the read;
- its function is that function, with or without the exception bit;
- its unit differs from the requested unit;
- the wait then ends by a timeout or a lost connection, without a matching reply.

The driver continues to wait after a dropped frame, so a conflicting read lasts
until its own timeout. That is 2 s for each read of a SunSpec chain. The dropped
frame stays uncorrelated and none of its register data is published.

| What arrives | Result of the read |
| --- | --- |
| A matching reply, alone or after a dropped frame | The reply is used. There is no conflict. |
| A reply or an exception from another unit on the active transaction, and no matching reply | A unit conflict |
| An exception from the requested unit, alone or after a dropped frame | The exception. At a start its cause is `the device answered with Modbus exception <code>`. |
| A frame of another transaction or function | Not a conflict. Without a matching reply the read times out. |
| A late frame, for a request that was completed or abandoned or from an earlier generation | Not a conflict. Without a matching reply the read times out. |
| No frame | The timeout, or the closed connection |
| A cancellation, also after a frame from another unit | The cancellation |

A conflict appears in these places:

- **Start.** When no inverter unit was read and the first failure is a conflict,
  the start fails with class `OTHER` and a cause such as `the device answered for
  unit 2 instead of unit 1`. The [start retry](#failed-start-and-retry) applies.
- **`read-instance-status`.** An endpoint with two or more `units` gives the unit
  the `failure` `unit_conflict` after a poll that ended so. The other units keep
  publishing. An endpoint with one unit does not have this method: after a good
  start, its values age.
- **`read-registers`.** The call returns an error and no words. The error starts
  with `the register read was refused: the device answered for unit 2 instead of
  unit 1` and gives the function, transaction, connection and generation. It does
  not name the endpoint. The Huawei endpoints share this method and its refusal.
  Their start causes and their `read-instance-status` have no unit conflict.

A [meter on its own unit](#managed-sunspec-meter-units) that another unit answers
is left out, without a reported reason. The serial families are unchanged.

The driver always compares the unit. The [wire
reference](../protocols/modbus/modbus-phase-one-wire-v1.md#correlation) makes it
significant only for a device behind a gateway or bridge, and the driver does not
know which form an endpoint has. A server connected directly to TCP that answers
with another unit is therefore refused too, and for such a server the refusal
does not establish a unit conflict. In no case does it establish which device
answered. The transport states `abandoned` and `stale_generation` separately; the
wire reference counts them under `retired` or `unknown`.

A registry without this change ends the read at the first dropped frame. The
start cause is then `the answer is not that of the expected device`, and the unit
status is `refresh_failed`.

### Errors without a retry

Refused options and transport settings are a rejected configuration. The host
reports `CONFIG_INVALID` and schedules no retry. This covers:

- options that planning refuses, such as an unknown family or member, two family
  selections, an incomplete `freshness` or a unit outside the family's range;
- a `sunspec` unit list that is empty, repeats a unit or holds one outside 1 to
  247;
- a negative serial `pacing.cycle`, a missing or unlisted `compatibility`, or a
  `binding` that lacks a member, holds an empty label or gives equal routing
  numbers;
- a Huawei unit list with unit 0, a unit above 247 or a repeated unit, and an
  S-Dongle list that is empty or holds unit 100;
- an endpoint name or serial settings that the transport refuses before it opens
  a connection or port;
- slots or operands that a publisher refuses at start;
- proposed: a `protocol_ii.identity` that is
  [incomplete or contradicts the selected family](#supplied-identity-evidence).

## Managed SunSpec inverter units

`units` in the TCP options of a `sunspec` endpoint is an array of one or more
different integers from 1 through 247, each an inverter unit behind the
endpoint. Omitted, it is `[1]`. Planning refuses an empty array, a repeated unit
and a value outside that range. The gateway's endpoints document has its own
[limits](#unit-list-size-and-unit-addresses).

- The units are read one after the other, in list order, on the one connection.
  Each publishes its inverter, battery and meter for each Common model of its
  chain.
- Unit 1 keeps its resource identifiers. Another unit has its own
  [resource slots](#resource-slots).
- A unit that does not answer leaves the others publishing, and keeps what it
  has published. One such unit does not fail a start in which another unit was
  read. Whether the later units are still read when six or more units in a row
  do not answer is not established.
- An endpoint with two or more units has the method
  [`read-instance-status`](#retained-observations-and-status), which names each
  unit and the failed step of its last poll. A read that another unit answers is
  a [separate failure](#a-reply-that-names-another-unit).
- A `pv` block applies to every unit. A meter without `unit` and the segments of
  a `storage` block are in the chain of the first unit of the list, and with a
  `storage` block only that unit publishes batteries.
- The settings of each unit are written to that unit and confirmed from it. The
  names of the methods for settings made by hand, and the routes of the
  photovoltaic setting owner, carry `<label>` for unit 1 and
  `<label>.unit-<unit>` for another unit. The storage limits of a `storage`
  block belong to the first unit of the list, and their routes carry `<label>`
  whatever that unit's number is.

The rules are in
[modbus_factory_sunspec_units.go](https://github.com/Project-Helianthus/helianthus-modbusreg/blob/main/driver/modbus_factory_sunspec_units.go).

### Unit list size and unit addresses

The size of the list and the range of a unit address are separate limits. The
number 32 counts the entries of a list and is not the highest address: `[247]`
is a valid list of one unit.

| Rule | Gateway endpoints document | Managed factory |
| --- | --- | --- |
| Entries in a `sunspec` list | 1 to 32, proposed for [gateway #1998](https://github.com/Project-Helianthus/helianthus-gateway/issues/1998) | One or more, without a separate limit |
| Unit address | 1 to 247 | 1 to 247 |
| Repeated unit | Refused | Refused |
| Empty list | Refused | Refused |
| Order | Passed on as written | The order of the reads |
| Omitted `units` | No list is passed to the factory | `sunspec` reads unit 1 |

The gateway refuses a list as `INVALID_UNITS`. A gateway without the change for
#1998 takes `units` for `sunspec` only absent or `[1]`, as the
[endpoints document](modbus-multi-endpoint-runtime.md#members-and-bounds) states.
The proposed rule is the one that the document already has for the Huawei
families. Only the default differs: without `units`, a SmartLogger or EMMA
endpoint reads no routed child, and an S-Dongle endpoint is
[refused](#errors-without-a-retry).

For example, this synthetic excerpt of one endpoint entry selects three inverter
units, read in this order:

```json
{"family": "sunspec", "units": [1, 2, 247]}
```

## Managed SunSpec model declaration

`sunspec_models` is an optional array of numeric model IDs in TCP `options`
for `family: sunspec`. Planning rejects the option for other families.
Omitting it or setting it to `[]` selects the default V1 plan with the full
V1 decoder set. A nonempty list selects decoders for the listed IDs. Listing
an ID from 700 through 899 selects the V2 plan for DER or battery monitoring.
For example, `[1, 120, 701]` selects Common, a V1 nameplate companion and
DER AC measurement. `[1, 802]` selects Common and battery base monitoring.
With an omitted or empty list the driver chooses the series from the chain. A
chain that carries a model from 700 to 899 is decoded with the V1 and the V2
definitions, with or without blocks, and no request is added. The bounds of the
walk stay: up to 4096 words for an endpoint without a `pv`, `storage` or `meter`
block, and up to 1024 words for one with a block. The
[blocks](#values-without-a-block) still decide what is published. PV values come
from Model 701 only on a chain without a 100 series inverter model.

The V2 plan also admits listed, supported V1 companions at their exact
declared lengths. Each companion retains its V1 decoder revision. The bounded
chain read retains occurrences in wire order, including raw words and
acquisition provenance. Unlisted or size-mismatched occurrences remain raw
without an admitted decoder. Listing an ID alone establishes neither decoder
support nor endpoint qualification.

When the list selects V2, the endpoint source descriptor and typed monitoring
publication carry V2 registry evidence. Publication uses the configured or
default groups and the applicable decoded facts. Model 701 active power keeps
the DER injection sign. See [SunSpec V2 monitoring capabilities](../protocols/sunspec/read-only-core-v2.md#monitoring-capabilities).

The declaration selects read-only acquisition. Native setting registration
uses the retained acquisition through the default V1 admission plan. Native
writes still require the existing V1 qualification, correlated readback and
generation fencing rules.

## Managed SunSpec RTU

Managed `sunspec` uses TCP; `sunspec_rtu` reads one inverter station over a
serial line. The
[production RTU endpoint](https://github.com/Project-Helianthus/helianthus-modbus/blob/main/rtu_production.go)
opens an explicitly configured Linux serial port and provides single-flight
FC03/FC04 reads with exchange evidence. This factory selection uses only FC03
on that transport. The route comes from
[ModbusReg #714](https://github.com/Project-Helianthus/helianthus-modbusreg/issues/714)
and its periodic refresh from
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
device identity. Planning validates the serial operands. The `pv` block and its
members are optional and follow the SunSpec defaults in
[Endpoint options](#endpoint-options), so `unit_id` alone is enough. A
`pv.freshness` that is present must be complete and valid. The TCP `units`,
`sunspec_models`, `pacing` and the separate meter and storage selections belong
to the TCP route. The `sunspec_rtu` block has its own `pacing`, with `cycle`
only.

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
nanoseconds. Omission, as in the example, or zero takes the 30 s default of the
[serial read cycle](#serial-read-cycle). Planning rejects negative durations.
The cycle schedules new chain walks after a successful startup. The serial
transport's response timeout and quiescence bounds govern individual exchanges
and recovery. The PV freshness policy, explicit or default, governs the age and
retention of published observations.

Startup and refresh use sequential, bounded FC03 holding-register requests on
the selected station. Admit only the signature and Common reads and the spans
derived by the [SunSpec chain walk](../protocols/fronius/sunspec-family-applicability.md#discovery-and-attribution).
Validate the signature, Common identity, model lengths and terminal before
admitting the chain. Retain structurally valid unknown blocks as raw words.
The chain opens with its only Common model and carries admitted inverter
monitoring data from Models 101 through 103 or 111 through 113; the 700 and 800
series are not decoded on this route. There is no port or station scan,
automatic fallback to TCP or another unit, or settings registration on this path.

The host scopes PV resource identity to the instance. The inverter and PV
system take the SunSpec anchors in [Endpoint options](#endpoint-options).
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

The [managed TCP meter selection](#managed-sunspec-meter-units) addresses each
configured meter on its own unit and receipt alongside the TCP inverter units.
RTU inverter configuration carries no meter bridge or control route. The serial
behavior and its synthetic example describe a software contract. Physical
comparison is a separate task.

## Managed SunSpec meter units

Each TCP meter can name its own unit, as
[ModbusReg #716](https://github.com/Project-Helianthus/helianthus-modbusreg/issues/716)
specifies.

Each object in TCP `options.meter.meters` uses these JSON fields.

| Field | Type and meaning |
| --- | --- |
| `unit` | Optional integer from 1 through 247. This is the Modbus unit on the shared TCP endpoint. Omission selects the first unit of [`units`](#managed-sunspec-inverter-units), 1 by default. A unit that `units` lists uses that inverter chain. |
| `position` | Required unsigned 32-bit integer of at least 2. This is the one-based model occurrence in that unit's SunSpec chain, with the initial Common model at position 1. |
| `role` | String. An omitted or empty role leaves the meter unassigned. The configured roles are `feeder` and `grid_connection`. Only a `grid_connection` meter publishes grid power. |
| `grid_connection` | String. The `grid_connection` role requires a nonempty slot listed in `options.meter.grid_connections` and a nonempty `options.meter.site`. Other roles require this field to be empty or omitted. |

Planning rejects invalid units, positions and roles, duplicate effective
`(unit, position)` pairs, and invalid or repeated grid-connection assignments.
An omitted unit and the first unit of `units`, named explicitly, at the same
position form a duplicate.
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
`options.units` selects the inverter units. A meter unit outside that list is
external: its acquisition uses FC03 only, and nothing is written to it. Inverter
writes and the PV and storage control routes target the
[inverter unit they belong to](#managed-sunspec-inverter-units) under their
existing qualification rules.

## Protocol II identity evidence and register points

This section is the proposed change in
[ModbusReg #795](https://github.com/Project-Helianthus/helianthus-modbusreg/pull/795).
The [Protocol II page](../protocols/growatt/protocol-ii-readonly-v1.md) owns the
register facts. A registry without the change refuses the `identity` member as
unknown and returns `registers` without `points`.

### Supplied identity evidence

`protocol_ii.identity` is optional. It holds an FC03 identity observation that
the host already has. The driver sends no request for it, and this contract asks
no host to read it. The family always comes from `protocol_ii.family`.

| Member | Value |
| --- | --- |
| `unit_id` | The observed unit, 1 to 254 |
| `function` | 3 |
| `profile` | `schema`, which is `Protocol II v1.24 TL3-X`; `family`, which is `MAX`, `MID` or `MAC`; `device_type`; `model_build`, an array of two words; and `protocol_version` |
| `slices` | Five objects with `offset` and `words`, in this order: offset 9 with six words, 23 with five, 43 with one, 82 with two and 88 with one |

Every member is required. The words of offsets 43, 82 and 88 must equal
`device_type`, `model_build` and `protocol_version`. The words of offsets 9 and
23 must each hold nonempty printable ASCII text, with NUL or space padding only at
the end.

| Evidence | Result |
| --- | --- |
| Absent or `null` | The start continues. `identity_observed` is false. |
| Complete, from the configured unit, with the selected family | The start continues. `identity_observed` is true. |
| Complete, from the configured unit, with another family | The start is refused with `NO_ADMISSIBLE_PROFILE`. |
| Complete, from another unit | It is ignored. `identity_observed` is false. |
| Incomplete, inconsistent, with an unknown member, or with a member stated twice | The start is refused, whichever unit it names. |

A refusal is a [rejected configuration](#errors-without-a-retry) of this instance
at its start, before the serial port opens. Planning accepts the options, so the
other instances of the host run. Nothing is published for the refused instance.

The native member `qualification` returns `configured_family`,
`configured_unit`, `automatic_qualification` and `identity_observed`.
`automatic_qualification` stays `unknown` in every case, because the document has
no map of device types. The evidence never selects a family.

This synthetic example is evidence for a configured `MID` at unit 17. Its device
type, build, version and texts are invented:

```json
{
  "protocol_ii": {
    "family": "MID",
    "unit_id": 17,
    "identity": {
      "unit_id": 17,
      "function": 3,
      "profile": {
        "schema": "Protocol II v1.24 TL3-X",
        "family": "MID",
        "device_type": 4660,
        "model_build": [19777, 22577],
        "protocol_version": 292
      },
      "slices": [
        {"offset": 9, "words": [18007, 11569, 0, 0, 0, 0]},
        {"offset": 23, "words": [21326, 11568, 12336, 12544, 0]},
        {"offset": 43, "words": [4660]},
        {"offset": 82, "words": [19777, 22577]},
        {"offset": 88, "words": [292]}
      ]
    }
  }
}
```

### Register points

The native member `registers`, with schema `modbus.growatt.protocol_ii.fc04/v1`,
keeps the raw FC04 image: `Offset`, which is 0, and `Words`, the 250 words as
received. `points` is added beside them and changes neither. The points are in
the order of their offsets and cover every word.

| Point | Members besides `offset`, `width` and `validity` | `validity` |
| --- | --- | --- |
| Reading | `name`, `unit`, `scale`, `value` | `valid` |
| Code in its documented list | `name`, `code`, `raw` | `valid` |
| Documented bit | `bit`, `name`, `set` | `valid` |
| Documented code with a word outside its list | `name`, `raw` | `invalid` |
| Named word without a typed value | `name`, `raw` | `unknown` |
| Undefined bit that is set | `bit`, `set`, `raw` | `unknown` |
| Word that no row of the selected family types | `raw` | `absent` |

`width` is 1 or 2 words. `value` is the native integer times `scale`, in `unit`.
The units are `W`, `VA`, `var`, `V`, `A`, `Hz`, `kWh`, `s`, `C` for degrees
Celsius, `percent` and `kilohm`. `raw` is the whole word, except that
`compensation_ratio` at word 206 gives the high byte. A word can have more than
one point.

The register map states no sentinel, so a zero reading is `valid`. A code is
different: zero is valid only when its list has zero. Word 141, the PID working
status, lists 1, 2 and 3 in its low byte. A zero there is `invalid`, has no
`code` and keeps `raw` 0. At word 104, zero is the documented code `none` and is
`valid`. `valid` does not state that a value is inside a documented range,
because the decoder does not check ranges.

An unlisted run state at word 0 gives no record at all. The cycle then publishes
nothing, and `registers` keeps its last image and points.

These are four points of a synthetic `MID` image with zero in words 3, 104 and
141 and 500 in word 125:

```json
[
  {"offset": 3, "width": 1, "name": "pv_input_voltage", "unit": "V", "scale": 0.1, "value": 0, "validity": "valid"},
  {"offset": 104, "width": 1, "name": "derating_code", "code": "none", "raw": 0, "validity": "valid"},
  {"offset": 125, "width": 1, "raw": 500, "validity": "absent"},
  {"offset": 141, "width": 1, "name": "pid_working_status", "raw": 0, "validity": "invalid"}
]
```

## Protocol II run state and PV relations

This section states two proposed publication requirements. The
[Protocol II evidence matrix](../protocols/growatt/protocol-ii-source-profile-matrix-v1.md#run-state-symbols)
owns their tables.

For the run state at word 0, `namespace` is the fact name and `token` is the
short symbol: `idle` for 0 and `generating` for 1 in `pv.status.operating`, and
`present` for 3 in `pv.status.fault`. Another value gives no record and no
symbol. The companion change is
[ModbusReg #798](https://github.com/Project-Helianthus/helianthus-modbusreg/pull/798).
On main, the
[Protocol II rows](https://github.com/Project-Helianthus/helianthus-modbusreg/blob/main/driver/rows/pv/growatt_protocol_ii.go)
write the whole declared symbol into `token`, such as
`pv.status.operating.idle`. The
[PV pack](https://github.com/Project-Helianthus/helianthus-semreg/blob/main/semreg/v1/packs/pv/definitions.go)
declares the symbols, and the
[graph vectors](https://github.com/Project-Helianthus/helianthus-semreg/blob/main/fixtures/v1/graph-acceptance-vectors.json)
show the short token.

The relations are
[`pv.relation.system_inverter`, `pv.relation.inverter_input` and `pv.relation.inverter_phase`](../protocols/growatt/protocol-ii-source-profile-matrix-v1.md#pv-resource-associations),
with basis `gate_rule`. On main, the
[Protocol II publication](https://github.com/Project-Helianthus/helianthus-modbusreg/blob/main/driver/modbus_factory_protocol2.go)
publishes the PV system, inverter, DC input and phase resources and states no
relation. Their slots and anchor parents are not relation instances.

## Managed Huawei PV child identity

SmartLogger and S-Dongle anchors depend on whether `pv.system` is named. EMMA
anchors depend on whether the options hold a `pv` block:

| Resource | Without `pv.system` | With `pv.system` |
| --- | --- | --- |
| Child PV system | `<label>/<unit>` | `<instance>/<unit>` |
| Child inverter | `<label>/<unit>#1` | `<instance>/<unit>#1` |
| Plant PV system | `<instance>` | The named system |

`<label>` is the endpoint label, `<unit>` the routed child unit and
`<instance>` the instance key. If the instance key itself reads as
`<label>/<unit>`, the unnamed plant takes `<instance>/plant`, so plant and child
totals keep separate subjects. The `#1` suffix is fixed: the factory records no
inverter replacement ordinal. A `huawei.emma` endpoint without a `pv` block takes
the anchors of the `Without pv.system` column. With a `pv` block, its children
stay on the instance-key anchors `<instance>/<unit>` and `<instance>/<unit>#1`,
with or without `pv.system`. The host's
[resource ID rule](#endpoint-options) applies to every slot.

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

## The battery under its inverter

The driver relates an inverter to the battery read at the same place. The
relation is `relation.storage_coupling`, a core definition with basis
`gate_rule`. It runs from the `resource.inverter` to the battery, and from the
inverter to each storage interface of that battery's packs. These relations are
the change in
[ModbusReg #741](https://github.com/Project-Helianthus/helianthus-modbusreg/pull/741).
A registry version without it states none of them.

The place anchors the relation. The inverter and the battery keep their own
resource anchors.

| Family | Same place | Storage declaration |
| --- | --- | --- |
| `sunspec` | One Common model in the unit's chain | A `storage` segment, in the first unit's chain, whose `position` is that Common model's position, where the chain has an admitted storage model other than Model 120. Without a `pv`, `storage` or `meter` block, no declaration: each Common model that shows storage |
| `huawei.smartlogger`, `huawei.sdongle`, `huawei.emma` | One routed unit | A `huawei_storage.batteries` entry for that unit, where the unit shows a battery. Without the block, no declaration: each unit that shows a battery |

A battery resource, from a configured battery slot or from a Huawei endpoint
without a `huawei_storage` block, gives both couplings. Without one, as for
SunSpec without a block, the inverter is coupled to the storage interface only.
No `pv.system` is needed. A Model 120 rating alone shows no battery. The EMMA
site battery, formed or selected by `huawei_storage.emma_site`, names no unit
and is not coupled. `sunspec_rtu` has
no storage block, so it has no coupling. The driver does not publish
`relation.storage_system_inverter`.

A host sees these results when a side is absent:

- With no inverter published at the battery's place, no coupling is stated. The
  battery, its packs and its interfaces are still published.
- An inverter with no battery read at its place gets no coupling.
- A missing coupling does not state that the other device is absent.
- A later poll that misses the battery or the inverter keeps a stated
  coupling, except after the identity loss described next.
- A Huawei child whose inverter identity is definitively lost has its coupling
  withdrawn. Sibling couplings stay. The same inverter states it again when it
  returns. The lost inverter's link claim stays in the host's ledger, because
  the driver cannot withdraw a claim.
- A coupling ends with its inverter's binding. A new source epoch states only
  what it reads under the current configuration.

## Huawei transport event counts

`Factory.TransportMetrics` returns the transport event counts of the running
`huawei.smartlogger` and `huawei.sdongle` instances as Prometheus text. The
counter is `helianthus_huawei_transport_events_total`. This method is part of
[ModbusReg #733](https://github.com/Project-Helianthus/helianthus-modbusreg/pull/733);
this page defines no HTTP route for the text.

| Label | Values |
| --- | --- |
| `family` | `huawei.smartlogger` or `huawei.sdongle` |
| `function` | `fc03` for a holding-register read, `fc2b_mei0e` for a device identification read |
| `outcome` | The event kind, one of the four below |

| `outcome` | Transport event |
| --- | --- |
| `write_invocation` | A request write was invoked. |
| `response_receive` | A response was received. |
| `response_timer_fire` | The response timer fired. |
| `caller_cancellation` | The caller cancelled the request. |

Counts are summed over the running instances of a family. They carry no
endpoint, label, unit or wire bytes. Other function codes, other event kinds and
other families, `huawei.emma` included, are not counted. A stopped instance
leaves the sum, so a series can fall or disappear. A full counter stays at the
largest unsigned 64-bit value.

A series exists only after its first event; there are no zero samples. While
nothing is counted, the method returns an empty string, with no `HELP` or `TYPE`
line. This is the case before an instance starts, after all counting instances
stop, and when only uncounted events occurred. A synthetic sample:

```text
# HELP helianthus_huawei_transport_events_total Read-only Huawei native transport events.
# TYPE helianthus_huawei_transport_events_total counter
helianthus_huawei_transport_events_total{family="huawei.sdongle",function="fc03",outcome="response_receive"} 5
```

## Native read methods

A host reads device values through methods on the root of a running instance.
Each method takes one JSON object with the named members only. These methods,
apart from `observe-growatt-storage`, are the change in
[ModbusReg #738](https://github.com/Project-Helianthus/helianthus-modbusreg/pull/738).

| Method | Instances | Arguments | Device reads |
| --- | --- | --- | --- |
| `read-registers` | `sunspec`, `huawei.smartlogger`, `huawei.sdongle` and `huawei.emma` over Modbus TCP | `unit_id`, `function`, `offset`, `quantity` | One register read |
| `read-profile-observation` | `sunspec` over Modbus TCP | Optional `sample_id` | None |
| `read-instance-status` | `huawei.smartlogger`, `huawei.sdongle`, `huawei.emma`, and `sunspec` with two or more `units` | `{}` | None |
| `read-current-limits` | `tesla_gen3_hsc` | `{}` | None |
| `read-charger-status` | `tesla_gen3_hsc` | `{}` | None |
| [`observe-growatt-storage`](#native-reads-and-qualified-settings) | `growatt_bms_rs485` | `{}` | A new battery observation |

`sunspec_rtu`, `protocol_ii` and `legacy_wall_connector` declare none of these
methods.

### `read-registers`

All four arguments are required integers.

| Argument | Accepted values |
| --- | --- |
| `unit_id` | 1 through 247. It need not appear in `units`. |
| `function` | 3 for holding registers or 4 for input registers |
| `offset` | 0 through 65535 |
| `quantity` | 1 through 125, with `offset` plus `quantity` at most 65536 |

The result has `endpoint_ref`, a digest in place of the endpoint, and echoes
`unit_id`, `function`, `offset` and `quantity`. It carries `words` and
`wire_bytes_hex`. Its provenance members are `wire_response_id`,
`logical_view_id`, `physical_request_id`, `connection_id`,
`transport_generation`, `poll_generation_id` and `deadline_identity`.

The read shares the instance's connection, request slot and pacing. An instance
admits four calls in any one second. A call ends after three seconds, including
any wait for the slot and any reconnect. A failed read that leaves the
connection needing a reconnect is tried once more on the next one, within the
same three seconds.

A refused or incomplete read returns an error and no result, never a partial
word list.

- An invalid argument, a missing or unknown member, or a fifth call within one
  second sends nothing. An invalid call does not count toward the quota.
- A stopped instance refuses the call. Stopping cancels a running call.
- A device exception or a reply with another word count is an error.
- Proposed: a [reply that names another unit](#a-reply-that-names-another-unit),
  without a matching reply, is an error that names both units.
- A network failure or an expired call is an error that does not name the
  endpoint address.

### Retained observations and status

`read-profile-observation` returns one of the newest 32 qualified observations
of the instance. It returns the newest when `sample_id` is omitted. A published
chain is retained only when the registry qualifies its layout. Other chains and
failed refreshes leave the retained ones in place, so check
`local_receipt_time`. The call fails when nothing is retained or the sample is
no longer held. The observations of all inverter units share these 32 places.
The result has these members:

- `profile_id`, `profile_version`, `codec_version`, `sample_id` and
  `poll_generation_id`;
- `source_validity`, which is `terminal_verified`, an empty `source_time` and
  `local_receipt_time`;
- `detection_evidence` and `activation_evidence`;
- `observation_json_base64`, with endpoints replaced by digests;
- `replay`, a list of `logical_view_id`, `wire_response_id`, `offset` and
  `words`.

For `sunspec`, `read-instance-status` returns `family` and `units`, in the
configured order. Each entry has `unit` and, when the last poll of that unit
failed, `failure`: `reconnect_failed`, `refresh_failed` or
`publication_failed`. The proposed value `unit_conflict` states that
[another unit answered](#a-reply-that-names-another-unit).

For a Huawei family, `read-instance-status` reports the last poll: `family`,
`disposition`, `qualified`, `failure`, `cycle`, `completed_at`, `children`,
`published_resources` and `loss`. `disposition` is `COMPLETE`, `INCOMPLETE` or
`INSUFFICIENT_EVIDENCE`. `qualified` is true when the gateway identity is
established. `failure` is absent, or it is `reconnect_failed`,
`refresh_failed` or `publication_failed`. After a failed reconnect or refresh,
`disposition` is `INCOMPLETE` and `qualified` is false. The children and
`completed_at` still describe the last completed cycle. Each child has `unit`,
`family`, `profile`, `evidence` and `reason`, and where known `resource`,
`identity_link_state` and `binding_incarnations`. A child with current evidence
that is not published has `refusal` `not_published` or `identity_withdrawn`.
A host can look up these members [before a
connection](#declared-reply-of-the-huawei-status).

`read-current-limits` returns `operation_version`, `outbound_allowed`,
`persistent` and `provisional`. A limit with `present` true carries its values:
`max_output_current_amps` for the persistent limit, and
`limit_current_max_amps`, `limit_timeout_s`, `inhibit_charging` and
`configured_current_amps` for the provisional one. A limit with `present` false
has no value. Its `reason` is `never_received` or `payload_mismatch`, and any
received payloads are still listed. The provisional limit needs the set request,
its acknowledgement and the readback. A charger that is only polled therefore
reports `never_received` there.

`read-charger-status` returns `disposition`, `version`, `compatibility`,
`outbound_allowed` and `native_records`, one for each retained payload. A
record carries the payload with its slot, operation, direction, outcome,
provenance digest and receipt. If a retained payload forms no record, the call
returns an error and no status.

### Declared reply of the Huawei status

This is the proposed change in
[ModbusReg #794](https://github.com/Project-Helianthus/helianthus-modbusreg/pull/794).
`Factory.NativeReply` returns the declaration of a native reply. It works on an
unused factory: it needs no planned, started or connected instance, runs no
native method and sends nothing.

```go
reply, declared := factory.NativeReply("modbusreg", "modbus.huawei.instance_status/v1", "1.0.0")
```

The arguments are the owner, the schema and the version, and all three must
match exactly. Otherwise `declared` is false and the reply is empty. The Huawei
reply of `read-instance-status` is the only declared one: the `sunspec` status
and `read-registers` have no declaration. The result has `Owner`, `Method`, which
is `read-instance-status`, `Schema`, `Version` and `Members`. `reply.Member(path)`
returns one member, or false for an unknown path. Paths are case-sensitive.

Each member has `Path`, `Type`, `Items` for the element type of an array, and
`Optional`. An optional member can be absent from the object that holds it.

| `Path` | `Type` | `Items` | `Optional` |
| --- | --- | --- | --- |
| `family` | string | | No |
| `disposition` | string | | No |
| `qualified` | boolean | | No |
| `failure` | string | | Yes |
| `cycle` | integer | | No |
| `completed_at` | string | | No |
| `children` | array | object | No |
| `children.unit` | integer | | No |
| `children.family` | string | | No |
| `children.profile` | string | | No |
| `children.evidence` | string | | No |
| `children.reason` | string | | No |
| `children.resource` | string | | Yes |
| `children.identity_link_state` | string | | Yes |
| `children.binding_incarnations` | integer | | Yes |
| `children.refusal` | string | | Yes |
| `published_resources` | array | string | No |
| `loss` | array | string | No |

`children.unit` names the member `unit` of each element of `children`. The array
is always present and can be empty. The members of a child are declared also when
a reply holds no child, so a missing child does not change the schema. A
declaration states which members a reply can hold. It is not evidence that a
device answered or that a child exists.

## Native reads and qualified settings

The instance's registered native members return retained observations. They do
not trigger a bus read. The [native read methods](#native-read-methods) state
which calls read the device. A scoped setting uses the current resource, binding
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
| Growatt Protocol II | The [read-only profile](../protocols/growatt/protocol-ii-readonly-v1.md) governs the FC04 reads and native observations. The factory uses the configured or default freshness policy when it publishes the inverter, PV system, DC inputs and AC phase facts. |
| Legacy Wall Connector | The [passive heartbeat contract](../protocols/tesla/legacy-wall-connector-rs485.md) governs allocation, actual current and charging state. |
| Growatt RS-485 BMS | The [published BMS profile](../protocols/growatt/bms-rs485-1xsxxp-v202.md) supplies native and semantic observations. |
| Tesla Gen3 Wall Connector | The [qualified provisional current contract](../protocols/tesla/gen3-current-limit-operation-v1.md) governs native configured current, eligible requests and correlated readback. |

The [early observation entry point](https://github.com/Project-Helianthus/helianthus-modbusreg/issues/540)
and the [explicit factory routes](https://github.com/Project-Helianthus/helianthus-modbusreg/issues/541)
use synthetic transport replays in the registry tests.

## Retained points of Protocol II and the Gen 3 charger

This section is the proposed change in
[ModbusReg #804](https://github.com/Project-Helianthus/helianthus-modbusreg/pull/804)
for [ModbusReg #803](https://github.com/Project-Helianthus/helianthus-modbusreg/issues/803).
A registry without it offers no retained point for `protocol_ii` or
`tesla_gen3_hsc`. This section does not describe the points of other families.

A retained point is one numeric native reading that a host draws on its own. It
is not a SemReg fact. The semantic publication, the other native members,
[`registers.points`](#register-points) included, and the native methods of both
families do not change.

The evidence is offline. The
[synthetic tests in the change](https://github.com/Project-Helianthus/helianthus-modbusreg/pull/804/files),
`driver/retained_points_inverter_test.go` and
`driver/retained_points_charger_test.go`, replay invented register images and
charger messages. They verify no physical inverter or charger, and they are not
evidence that the change is merged.

Reading a point does not poll, send or write. The driver answers from the last
decoded inverter image or from the retained charger reply, and works out the age
at the time of the read. The [serial read cycle](#serial-read-cycle) of the
inverter and the
[configured reads](../protocols/tesla/gen3-read-acquisition-v1.md#scheduling-and-single-flight)
of the charger run as they do without points. A point has no setting route. A
host gets these points only if its session accepts observed native members.

### Shape and identity

| Part | Value |
| --- | --- |
| Node kind | `native.device.inverter` or `native.device.charger` |
| Node contract | `modbusreg.retained_point` |
| Member | Named by the point, mode `retained`, scope `diagnostic`; the channel is the index of an indexed point |
| Member schema | `modbusreg.retained_point.number`, or `modbusreg.retained_point.temperature` for a value in `unit.kelvin` |

One node holds one member. A point is identified by its instance, device class,
point name and index. It keeps that identity across a stop and start of the
instance, and two instances never share a point. The name holds no unit number,
address, serial number, family or firmware version. The points of an instance
end with it, and a new start takes no value over from the former one.

### What a member holds

| State | What the host gets | When |
| --- | --- | --- |
| Numeric observation | A value, its time of receipt and its age; it is fresh | A usable number that is younger than `freshness.fresh_for_ns` |
| Observation without a value | A time of receipt and an age; it is stale | The number is older than that. For the charger also, at once, an [unusable number](#absent-zero-and-unusable-numbers) |
| No observation | The point exists, with no value, time of receipt or age | Charger only: no reply yet, a member that the last reply leaves out, or a firmware version without a layout |

An aged number and an unusable one have the same state. The freshness is the
`freshness` of the family block for every point, energy counters included.
`protocol_ii` takes the [default](#blocks-setting-owners-and-freshness) of 30 s
when it has none, and `tesla_gen3_hsc` requires its `freshness`.
`retain_for_ns` removes no point and no observation: a stale point stays until
the instance stops. A charger message is read again when the window of its read
says so, so a window that is longer than `fresh_for_ns` leaves its points stale
between reads.

A value is a JSON number in the unit of the point, possibly in exponent
notation. A native value in degrees Celsius is given in kelvin (add 273.15) and
one in watt-hours in joules (multiply by 3600). Other native units are kept:
kilowatt hours stay kilowatt hours.

### Growatt Protocol II inverter

A `protocol_ii` instance has 104 points of class `native.device.inverter`, the
same set for MAX, MID and MAC. They come from the last complete
[FC04 image](../protocols/growatt/protocol-ii-readonly-v1.md#fc04-monitoring-foundation),
and their time of receipt is that of its second window, at offset 125. The
words, types and scales are those of the
[input register source table](../protocols/growatt/protocol-ii-readonly-v1.md#input-register-source-table).

The coverage is that of the configured profile: the v1.24 input register map for
the family that the options select. The driver checks no device type, protocol
version or firmware version for these points.

| Points | Index | Words | Native unit | Point unit |
| --- | --- | --- | --- | --- |
| `aggregate_pv_input_power` | | 1-2 | 0.1 W | `unit.watt` |
| `aggregate_output_power` | | 35-36 | 0.1 W | `unit.watt` |
| `output_power_limit`, a limit that the device reports | | 102-103 | 0.1 W | `unit.watt` |
| `real_output_power_percent` | | 101 | 1 percent | `unit.percent` |
| `grid_frequency` | | 37 | 0.01 Hz | `unit.hertz` |
| `phase_1_voltage`, `phase_2_voltage`, `phase_3_voltage` | | 38, 42, 46 | 0.1 V | `unit.volt` |
| `phase_1_current`, `phase_2_current`, `phase_3_current` | | 39, 43, 47 | 0.1 A | `unit.ampere` |
| `line_voltage_rs`, `line_voltage_st`, `line_voltage_tr` | | 50, 51, 52 | 0.1 V | `unit.volt` |
| `generated_energy_today`, `generated_energy_total` | | 53-54, 55-56 | 0.1 kWh | `unit.kilowatt_hour` |
| `pv_energy_total` | | 91-92 | 0.1 kWh | `unit.kilowatt_hour` |
| `total_work_time` | | 57-58 | 0.5 s | `unit.second` |
| `inverter_temperature`, read as an unsigned word | | 93 | 0.1 degrees Celsius | `unit.kelvin` |
| `battery_voltage`, `positive_bus_voltage`, `negative_bus_voltage`, `pid_bus_voltage` | | 97, 98, 99, 204 | 0.1 V | `unit.volt` |
| `phase_r_load_current`, `phase_s_load_current`, `phase_t_load_current` | | 207, 208, 209 | 0.1 A | `unit.ampere` |
| `phase_r_load_harmonic_current`, `phase_s_load_harmonic_current`, `phase_t_load_harmonic_current` | | 216, 217, 218 | 0.1 A | `unit.ampere` |
| `phase_r_compensated_harmonic_current`, `phase_s_compensated_harmonic_current`, `phase_t_compensated_harmonic_current` | | 225, 226, 227 | 0.1 A | `unit.ampere` |
| `pv_input_voltage` | PV input n, 1 to 8 | 3 + 4(n-1) | 0.1 V | `unit.volt` |
| `pv_input_current` | PV input n, 1 to 8 | 4 + 4(n-1) | 0.1 A | `unit.ampere` |
| `pv_input_power` | PV input n, 1 to 8 | two words from 5 + 4(n-1) | 0.1 W | `unit.watt` |
| `pv_input_energy_today` | PV input n, 1 to 8 | two words from 59 + 4(n-1) | 0.1 kWh | `unit.kilowatt_hour` |
| `pv_input_energy_total` | PV input n, 1 to 8 | two words from 61 + 4(n-1) | 0.1 kWh | `unit.kilowatt_hour` |
| `string_voltage` | string n, 1 to 16 | 142 + 2(n-1) | 0.1 V | `unit.volt` |
| `string_current`, signed | string n, 1 to 16 | 143 + 2(n-1) | 0.1 A | `unit.ampere` |

A running instance has all 104 points from its first image. A cycle that fails
before the points are stored, as on a failed read or an image with an
[undocumented run state](../protocols/growatt/protocol-ii-source-profile-matrix-v1.md#run-state-symbols),
changes nothing: the former readings age. The points are stored before the
semantic publication. If the image decodes and the SemReg commit or another step
of that publication then fails, the cycle returns an error, but the points
already hold the new readings and their time of receipt. The semantic facts are
not updated by that cycle. The register map states no sentinel, so
a zero word is a value of zero, also at a PV input or string with nothing
connected. A zero therefore does not show that an input or string exists.

### Tesla Gen 3 charger

The points of class `native.device.charger` have no index. An instance declares
them for each read that `charger.Operations` selects: 13 `vitals.` points with
`wc.get_vitals` and 10 `lifetime.` points with `wc.get_lifetime_stats`. A read
that is not selected gives no point at all.

The driver decodes both messages for firmware 26.34.0 and 26.42.0, the versions
for which the TEDAPI Specification defines
[vitals](../protocols/tesla/tedapi-specification.md#641-61--62-wcapigetvitalsrequest--wcapigetvitalsresponse)
and
[lifetime statistics](../protocols/tesla/tedapi-specification.md#642-63--64-wcapigetlifetimestatsrequest--wcapigetlifetimestatsresponse)
over RS-485. The version is the configured `charger.Version`. With any other
version, earlier or later, the points are declared and have no observation, also
where the [driver sends the read](../protocols/tesla/gen3-read-acquisition-v1.md#operations-in-scope).
The time of receipt of a point is that of the reply that states it.

Member names below are those of
[`WCVitals`](../protocols/tesla/tedapi-specification.md#661-wcvitals),
`WCLifetimeStats` and `AccumulatedEnergy`.

| Point | Message member | Native unit | Point unit |
| --- | --- | --- | --- |
| `vitals.uptime` | `uptimeS` | s | `unit.second` |
| `vitals.session_duration` | `sessionDurationS` | s | `unit.second` |
| `vitals.pcba_temperature` | `pcbaTempC` | degrees Celsius | `unit.kelvin` |
| `vitals.handle_temperature` | `handleTempC` | degrees Celsius | `unit.kelvin` |
| `vitals.mcu_temperature` | `mcuTempC` | degrees Celsius | `unit.kelvin` |
| `vitals.input_thermopile_voltage` | `inputThermopileV` | V | `unit.volt` |
| `vitals.prox_voltage` | `proxV` | V | `unit.volt` |
| `vitals.pilot_high_voltage` | `pilotHighV` | V | `unit.volt` |
| `vitals.pilot_low_voltage` | `pilotLowV` | V | `unit.volt` |
| `vitals.vehicle_voltage` | `acMeasurementVehicle.voltageVrms` | V | `unit.volt` |
| `vitals.line_earth_voltage` | `line1EarthVrms` | V (rms) | `unit.volt` |
| `vitals.neutral_earth_voltage` | `neutralEarthVrms` | V (rms) | `unit.volt` |
| `vitals.instantaneous_power` | `instantaneousPowerWatts`, a wrapper | W | `unit.watt` |
| `lifetime.uptime` | `uptimeS` | s | `unit.second` |
| `lifetime.charging_time` | `chargingTimeS` | s | `unit.second` |
| `lifetime.average_startup_temperature` | `avgStartupTempC` | degrees Celsius | `unit.kelvin` |
| `lifetime.alert_count` | `alertCount` | count | `unit.count` |
| `lifetime.contactor_cycles` | `contactorCycles` | count | `unit.count` |
| `lifetime.contactor_cycles_loaded` | `contactorCyclesLoaded` | count | `unit.count` |
| `lifetime.thermal_foldbacks` | `thermalFoldbacks` | count | `unit.count` |
| `lifetime.charge_starts` | `chargeStarts` | count | `unit.count` |
| `lifetime.charging_energy` | `chargingEnergy.energyWh` | Wh | `unit.joule` |
| `lifetime.discharging_energy` | `dischargingEnergy.energyWh` | Wh | `unit.joule` |

A point name and unit do not add protocol meaning. For the temperatures, the
thermopile, proximity, pilot and earth voltages and the session duration, the
specification gives a unit and leaves the description Not specified.

#### Absent, zero and unusable numbers

In the protocol, a station does not encode a field that holds its default value,
and a client reads an absent scalar as that default. An absent wrapper means that
there is no value
([reading rules](../protocols/tesla/tedapi-specification.md#14-reading-rules)).
The points treat the two as follows:

- Every point except `vitals.instantaneous_power` comes from a scalar. A scalar
  that the last reply does not carry gives **no observation**, not zero. This
  differs from the protocol reading rule: the driver states no zero for a member
  that it cannot tell from one that the station does not report. A consumer must
  not fill in a zero. In particular, a zero session duration, foldback count or
  discharged energy normally appears as no observation.
- `vitals.instantaneous_power` comes from a wrapper. A reply without the wrapper
  gives no observation, as with no vehicle connected. A wrapper without its
  inner scalar states 0 W.
- A number that is not finite is an observation without a value. So is an energy
  that is negative, that carries `periodS`, or whose `accumulationType` is not 1.
  An energy member without `energyWh` gives no observation.

#### Loss of a member and of a reply

A later reply replaces the former one whole. A member that it leaves out loses
its value at once and has no observation; the former number does not age on.
These cases differ:

- A vitals reply without its vitals message changes nothing, and the former
  values age.
- A lifetime reply without its statistics leaves all ten lifetime points without
  an observation.
- A read that fails, times out, ends in a status reply or has a malformed
  documented field changes nothing, and the former values age.

### Readings without a point

- Protocol II: every apparent power, reactive power and reactive energy
  reading; PV isolation in kilohm; codes, flags, states and bit words; every word
  that stays raw, such as the IPM and boost temperatures and the power factor;
  and word 113 of MAX, a second word named `real_output_power_percent`. The
  source table states `output_apparent_power` (words 230-231) and
  `output_reactive_power` (words 232-233) in watts and `reactive_energy` (words
  236-237) in kilowatt hours. None of the three has a point.
- Gen 3 charger: flags, codes and states; the vehicle identification number; the
  ground resistance in ohm; the line current, whose unit is Provisional; the
  connector cycles, which are Not specified; the persistent and provisional
  current limits, which
  [`read-current-limits`](#retained-observations-and-status) serves; and the
  readings of the other messages.
- The legacy Wall Connector has no retained point.

## Power limit step

A SunSpec percentage register holds only whole steps of the rating. This applies
to `pv.operation.set_active_power_limit`,
`storage.operation.set_charge_limit` and
`storage.operation.set_discharge_limit` on the SunSpec TCP setting routes. The
published step is the change in
[ModbusReg #737](https://github.com/Project-Helianthus/helianthus-modbusreg/pull/737).
The lowering is done by the SemReg router with
[SemReg #337](https://github.com/Project-Helianthus/helianthus-semreg/pull/337).

The route states a minimum of 0 W, the rating as maximum, and a step of the
rating times 10 to the power of the register scale, divided by 100. Both come
from device reads. An 8,000 W rating with scale -1 gives 8 W. A 4,600 W rating
gives 4.6 W. The [SunSpec controls](../protocols/sunspec/controls-v1.md) page
states which rating each limit uses. A route states no step when the register
scale is not established or the exact step does not fit a SemReg decimal.

The router rounds down. It requests the greatest step that does not exceed the
caller's value: 3,333 W with an 8 W step becomes 3,328 W. A value below one step
becomes 0 W. The route's and the pack's bounds are checked against the caller's
own value, so a refused value is never lowered into range. A value on the step,
a release and a route without a step are unchanged. The Huawei routes state no
step.

The driver reads the device again before the first write. If the rating or
scale changed and the value is no longer on the step, it refuses with
`off_step` and sends nothing. The result has `kernel_outcome`
`failed_no_contact` and `delivery` `not_sent`, and the step in
`compound_execution` carries the reason. After the limit owner's own device
reads show another rating or scale, the route is published again under a new
capability instance, and the earlier instance is withdrawn. Use the route whose
capability is available. Periodic polls do not republish it.

The operation result is the receipt. It has `status`, `kernel_outcome`,
`delivery`, `acknowledgement`, `readback_relation`, `reason` and
`compound_execution`, where they apply. It states no watt value, neither the
caller's nor the lowered one. The operation, the dispatch, the expected effect
and the readback comparison use the lowered value. The caller's request is not
modified. When a readback confirms or contradicts, the watts read back are in
the published readback observation.

An inverter limit is confirmed only when both the registers and the watts match.
It is contradicted only when both differ. Otherwise it stays acknowledged. A
storage limit is confirmed when both match and contradicted when the registers
differ.
