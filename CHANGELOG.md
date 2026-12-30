# Changelog

## Unreleased

- The managed Modbus factory page states the proposed retained points of Growatt
  Protocol II and the Gen 3 charger (ModbusReg #804): the points and their native
  units, their identity and freshness, when a point has a number, no value or no
  observation, the firmware coverage of the charger and what has no point.
  Reading a point sends nothing. The evidence is offline and synthetic.
- The Growatt Protocol II pages give the run state symbols of word 0 with
  `namespace` and `token` apart (`idle`, `generating`, fault `present`), the
  identity sources of the PV system, inverter, DC inputs and phases, and the PV
  relations they support. The short token (ModbusReg #798) and the relations
  (gateway #2030) are proposed; the registry on main writes the whole symbol
  name as the token and states no relation.
- The multi-endpoint runtime page states the `sunspec` unit list of the
  gateway's endpoints document with and without the proposed change for gateway
  #1998 (gateway #2063). With the change an entry omits `units`, which reads unit
  1, or names 1 to 32 different units from 1 to 247; without it only an absent
  list or `[1]` is accepted.
- The managed Modbus factory page names the minimum revision of each contract and
  separates proposed ones from those on main. Proposed are the declared Huawei
  status reply that a host looks up before a connection (ModbusReg #794), the
  supplied identity evidence and the register points of Growatt Protocol II
  (ModbusReg #795), the unit conflict of a SunSpec read (ModbusReg #791), and 1
  to 32 `sunspec` units in the gateway's endpoints document (gateway #1998). The
  Growatt Protocol II page names the identity option and the register points, and
  states that a zero in word 141 is no valid status.
- The Modbus wire reference states which facts a reader retains for a Modbus TCP
  reply that does not match its read: the received transaction identifier, unit,
  and function with their presence, the connection generation, and the state of
  the transaction at receive time. The unit is compared only for a device behind
  a gateway or bridge, not for a server connected directly to TCP. Only a
  matching response satisfies the read, and a generic failed read does not
  establish a unit conflict.
- The managed Modbus factory page states the 30 s default read cycle of the
  Growatt battery, Growatt Protocol II and SunSpec RTU families, the binding of
  the older Wall Connector by labels, several SunSpec inverter units with the
  automatic choice of the 700 and 800 series, and `sunspec_rtu` and meter units
  as available, as ModbusReg #779, #781 and #780 define them. It and the
  multi-endpoint page state that the gateway's endpoints document takes only
  unit 1 for `sunspec`.
- The managed Modbus factory page states what a Modbus TCP endpoint publishes
  without a block, including Huawei and SunSpec battery and meter values and
  EMMA PV values, the slots and default freshness policies it uses, and the
  failure classes, causes and start retries, as ModbusReg #762, #769 and #775
  define them.
- The Growatt Protocol II pages state the configured profile that the driver
  uses for MAX, MID, and MAC: two FC04 reads of 125 words for input words 0
  through 249, the values it publishes, and the words it keeps raw. The matrix
  cites the document, version, and page of each field. Automatic matching stays
  without a result, because the document has no map of device types.
- The Wall Connector Gen 3 current limit is admitted on 24.44.3 and every later
  version, each using the layout of the highest documented version that is not
  above it. A caller can state a lifetime of 0 to 86399 s; a limit without one
  is sent with 900 s and renewed every 300 s. The release uses the documented
  removal form where there is one and the configured current elsewhere. No
  bound is read before a set; the status of the station goes to the caller. The
  stored maximum current is written with all four settings members.
- The Huawei pages state the plant, site, meter, and battery groups that the
  driver reads, with their offsets, counts, and use, and no longer call them
  planned or without a profile. The battery groups are offsets 37000 through
  37069 and 37741 through 37787, and the zero rule for a battery word is stated
  once. The Fronius applicability row and family page name the Fronius family:
  any chain that identifies it is read.
- The Wall Connector Gen 3 pages name the current that a release sends on each
  build. The mapping page states the charging power as
  `evse.ac.total_active_power` and the supply operation
  `evse.operation.set_supply`.
- The SUN2000 evidence input validator and provider port pages name package
  `huawei` and its import path.
- The managed Modbus factory page states the native read methods, the coupling
  of a battery to its inverter and the SunSpec power limit step, as ModbusReg
  #738, #741 and #737 define them.
- The managed Modbus factory page states what a connection-only endpoint
  publishes, its default freshness policies and resource anchors, and the Huawei
  transport event counts, as ModbusReg #733 defines them.
- Fronius SunSpec reads use the Common manufacturer and model, standard
  monitoring capability, and the supported wire chains across firmware builds.
  Historical qualification records describe hardware test results.

- S-Dongle offline route planning uses the observation's firmware admission
  at or above the documented floor `V200R022C10` when the remaining route
  evidence is complete.
- The Wall Connector Gen 3 mapping defines the three provisional readback
  forms on firmware 26.34.0 and 26.42.0. Configured current comes from the
  settings reply. A readback without the inhibit member confirms nothing
  during an active pause sent by the driver.
- The Wall Connector Gen 3 reader reports a terminal failure when a local
  Restart cannot reopen the serial device or complete activation. The host
  schedules a retry and returns the instance to `RUNNING` in a new generation
  once the serial device and charger are ready.
- SmartLogger production cycles read the AC and energy windows of each
  listed and allowlisted power meter. S-Dongle inverter cycles read the
  catalogue battery and inverter-side meter windows as optional groups.
- This repository now holds the Modbus, SunSpec and Fronius pages and the
  documentation checks that travel with them. The Modbus Trusted Revision
  workflow, its contract and its required check stay in helianthus-docs-ebus.
  SunSpec chain support is the support the SunSpec specification declares.
  An observed Fronius flavor is a tested_on_hardware record and bounds
  nothing. Models 125 through 145, DER Model 703 enter-service settings and
  DER curves 707, 708 and 709 are registers, decoded and callable by hand
  through MCP and GraphQL in the modbusreg namespace, with no SemReg element.
- The provisional setter of `evse.limit.allocated_current` admits t25 with a
  same-tag reply on 26.34.0 and 26.42.0. On 24.44.3 it requires separate
  qualification of t25 to t26 and t27 to t28. Only a matching t27 to t28
  readback confirms the applied state. The reader retries start while the
  serial device or charger is unavailable. A configured readiness read can
  find a charger already in routed mode. A start-up probe during a read or a
  polling cycle with only timeouts requires fresh activation. The
  semantic operation route's runtime intent owner supplies the authority
  evidence that binds target, operation, values, and validity interval. Live
  state-changing operations require explicit operator confirmation at action
  time. Allocated current of at least 6 A sends t25 with that current, a
  timeout of 900 seconds, and inhibit false. Allocated current 0 A pauses
  with current 6 A, the same timeout, and inhibit true. Current from 1 A
  through 5 A is refused before send. On 24.44.3 the native setter uses a
  current t28 as its upper bound. On 26.34.0 and 26.42.0 the native setter
  checks the installation current with t5 to t6 before t25. While a limit
  other than the release is in force, the same triple is re-sent every
  300 seconds. A renewal is the same native request, never a new
  semantic operation, and it is not a
  mutation retry. Release sends the configured current with a timeout of 900
  seconds and inhibit false, and then renewal stops. The read-path lifecycle
  admits the provisional readback as a planned read and the provisional set
  as its only mutation, and that mutation is never retried. The persistent
  settings write, enable, and disable are not setters. FC101 and FC102 stay
  outside.
- The SunSpec read-only model-family page and the V2 read-only page name the
  monitoring facts for the decoded inverter, DER observed-state, MPPT, storage,
  and meter models, and for the V2 AC measurement, storage capacity, DC port,
  and battery models. An absent point is omitted, an unimplemented scale factor
  leaves its value absent, and a module role stays unknown unless a public
  model definition states the label meaning. The facts are read-only and add
  no request beyond the chain read that already exists.
- The Wall Connector Gen3 current-limit page records its six closing rows as
  bench verification. Each row has a level, not verified on hardware or
  verified on hardware, and starts not verified on hardware. No
  implementation, publication, promotion or operation waits for a row. A
  recorded result that contradicts the page is a defect report against the
  page. A bench run is a state-changing action performed by a person who
  confirms it at action time. Enable and disable stay outside this contract.
  A missing reported maximum stays unknown, and the page still refuses a
  universal maximum.
- The Wall Connector Gen3 current-limit operation contract names six on-site
  observations required before a live current limit or a live pause. Every
  row stays Unknown. The page authorizes no transmission, and neither a t7
  observation nor a t25 observation qualifies that operation. An on-site run
  of those observations, when one is later made, needs operator confirmation
  at action time. This change does not authorize that run, transmits nothing,
  and publishes no new number.
- The Gen3 HSC read-path lifecycle drives activation as an exchange on an
  injected driver: the device greeting, the host echo of that greeting, then
  the confirmation or a refusal and a new greeting. Readiness requires the
  confirmation after a host echo of the immediately preceding greeting. An
  explicitly configured readiness probe may use the first configured read only
  after silence for the whole activation timeout. An epoch pins one generation
  of the current endpoint instance, and a record is current only for the live
  epoch, endpoint instance, and generation. The production endpoint has a
  separate opt-in activation echo exchange on the same single-flight,
  generation, and fence boundary. A frame addressed to another node does not
  disable the HSC exchange state. The observation hook stays a listener; the
  host answer belongs to that transport exchange and to a registry-supplied
  driver. The echo window, the retry count, and the host-side turnaround are
  not established and must be measured.
- The Wall Connector Gen3 HSC activation exchange is observed once after the
  charger gets power: the device greeting `TESLA` followed by NUL, the host
  echo of those same six bytes, then the confirmation `PASS` followed by NUL
  or `FAIL` followed by NUL and a new greeting. A listener that sends nothing
  never sees the confirmation, and a greeting the host sends at any other time
  is ignored. The echo window and the retry count are not established and must
  be measured. A later recovery does not repeat the activation: it keeps that
  epoch and pins the successor generation. The acquisition witness admits
  readiness only for the greeting, the echo of those six bytes, and `PASS`
  followed by NUL. Restart after that activation does not wait for a second
  exchange. The observation
  hook stays a non-transmitting listener and does not treat the confirmation
  as a silent success witness.
- The Fronius and OutBack implementation pages name the declaring modbusreg
  packages `fronius` and `outback` and their import paths, and name package
  `sunspec` for the SunSpec identifiers they use. The moved identifiers use
  their current spellings, such as `fronius.RetainedCommit`,
  `fronius.OfflineRequest`, `outback.NewDetachedRecord`,
  `outback.DiagnosticSupplier`, `sunspec.DecoderRegistry` and
  `sunspec.NewChainPlan`, and the links to the moved source files point to
  `fronius/`, `outback/` and `sunspec/`. Protocol content is unchanged; there
  is no alias, compatibility shim or migration step.
- The Huawei-family implementation pages (EMMA, LUNA2000, S-Dongle and
  SmartLogger) name the declaring modbusreg package `huawei` and its import
  path `github.com/Project-Helianthus/helianthus-modbusreg/huawei`, use the
  moved spellings `huawei.SDongleOfflineObservation` and
  `huawei.SmartLoggerOfflineInventoryInput`, and link the moved source files.
  The naming contract scope reads `huawei.SUN2000MonitoringProfile`. Protocol
  content is unchanged; there is no alias, compatibility shim or migration step.
- Breaking: the Huawei monitoring decoded state name changes from
  `device_status` to `status` in the coordinated consumer wave. Before 1.0
  there is no alias, duplicate field, compatibility shim or migration step.
  The accumulated energy name remains provisional pending profile-wide evidence.
  See the [naming contract](architecture/naming-contract.md).
