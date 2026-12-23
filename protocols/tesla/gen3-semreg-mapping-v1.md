# Tesla Gen3 SemReg mapping

## Operations

`evse.operation.set_allocated_current` has capability
`evse.capability.set_allocated_current` on `evse.service.connector` and effect
`evse.effect.set_allocated_current` on the connector subject for the quantity
case. The driver admits the t25 request with a same-tag reply on `26.34.0` and
`26.42.0`. On `24.44.3` it requires both `provisional_set_qualified` for
t25 to t26 and `provisional_readback_qualified` for t27 to t28. Every other
build is refused. Only a matching t27 to t28 readback in the same lifecycle
generation confirms the applied state.
See the [current-limit operation contract](gen3-current-limit-operation-v1.md)
for native admission and outcomes.

The same operation takes boolean `false` for `evse.limit.allocated_current_enabled` without a numeric argument on release, with `evse.effect.release_allocated_current` on the same connector. Release sends only the documented triple with a valid nonzero configured current, then stops renewal and requires the matching release t28 before publishing false. Missing, zero or invalid configured current sends no release t25 and yields no confirmed release. A numeric set at the configured maximum is still a renewed set and 0 A still pauses.

On `24.44.3` the configured current of a release is the configured current of the latest t28 in the same lifecycle generation.
On `26.34.0` and `26.42.0` it is `maxOutputCurrentAmps` of the installation settings in the t5 to t6 reply (TEDAPI Specification §§6.4.3 and 6.6.2), which the native setter reads before t25; the current of the t28 is not used.
Where a `24.44.3` generation has no current t28, the t27 to t28 read runs first.
Without a usable value on any of these builds no t25 is sent and the renewal of a limit in force continues.

The driver sets 6 A as its minimum nonzero set: 1 A through 5 A is refused and 0 A requests a pause. The t25 native scalar is integer amperes. Require an exactly representable whole-ampere value with no truncation or rounding, and reject 6.5 A before any read or mutation.

On `24.44.3` the native setter uses a current t28 to bound a pause.
The pause encodes 6 A with inhibit and therefore needs a usable same-generation t28 configured bound of at least 6 A before t25.
A cached 5 A bound yields no request, and a bound of 5 A first learned by the prerequisite t27 sends no t25.

The 6 A floor and the 0 A pause follow IEC 61851-1 Annex A, where 6 A is the lowest charging current a charger can signal.

For a positive set, the mapping's bound is the configured current
of the latest t28 in the same lifecycle generation. A value refused before a
read is needed sends nothing. Where the generation has no t28, the t27 to t28
limit read may run first, and a value above the limit then read sends no t25.
The mapping also reads t28 again if the retained record is no longer current.
On `26.34.0` and `26.42.0` the native setter also checks the maximum
installation current from t5 to t6 before t25. That check applies to the
encoded 6 A for a pause. The t25 mutation is never retried. The t27 to t28 read keeps the bounded read acquisition rules of the [read acquisition contract](gen3-read-acquisition-v1.md). A recovered read cannot replay t25 or complete a mutation from a superseded generation.

An explicitly called set or withdrawal whose capability is independently qualified and whose profile, version, generation and dispatch checks pass is admitted without explicit operator confirmation at action time. Separate operator approval stays only for an agent or test acting on a real installation. The operations are also decoded and callable by hand through MCP and GraphQL in the modbusreg namespace. Consumers write the SemReg elements through the semantic operation route.

### Supply operation

The charger serves `evse.operation.set_supply`, with capability `evse.capability.set_supply` on `evse.service.evse` and the argument `evse.status.supply`.
It uses the native requests and the build admission of the allocated current.
The two operations share one limit in force: that of the latest request.

- `evse.status.supply.disabled` sends the pause. It takes no current, minimum or end time.
- `evse.status.supply.charging_enabled` with `evse.limit.allocated_current` sends the set of this current in whole amperes, rounded down.
- `evse.status.supply.charging_enabled` without a current sends the release.

A rounded current below 6 A, including 0 A, or above the configured current of the latest t28 is refused before send.
On `26.34.0` and `26.42.0` the native setter also holds it to the installation maximum of the t5 to t6 reply.
An `evse.limit.minimum_charge_current` above the current that would be sent is refused.
On `26.34.0` and `26.42.0` a release refuses a minimum above 6 A, because the station maximum is read only with the send.
Discharging is not offered: `evse.status.supply.discharging_enabled`, `evse.limit.discharging_enabled_until` and `evse.limit.maximum_discharge_current` are refused.
Every other supply state is refused.

`evse.limit.charging_enabled_until` gives the end time of the permission as a UTC time after the present time.
The end time holds once the t25 of its request was possibly transmitted and the station did not reject it, confirmed or not.
At the end time the renewal of the current ends and the driver sends the pause.
A pause for which no t25 was sent, for example while a read holds the endpoint, is tried again after one second.
A possibly transmitted t25 is not repeated.
A later request of either operation that sends a t25 which the station does not reject replaces the end time.
The end time is not kept across a host restart, and stopping the driver drops it.
The limit then has the 900-second timeout of the native request (TEDAPI Specification §7.1.1 specifies its expiry on `26.34.0`).

`evse.status.supply` follows the readback, not the request.
A t28 that reports an inhibit reads `disabled`.
The driver states `charging_enabled` once the t28 that follows an acknowledged set or release reports no pause, and later reads without a pause keep it.
A read without a pause after `disabled` leaves no supply value until a set or release reads back.
A t28 whose inhibit state is unknown changes nothing: on `24.44.3` a reply without `inhibitCharging`, and on `26.34.0` and `26.42.0` such a reply while a pause sent by the driver is in force.
A supply command is confirmed by a t28 that matches the sent request, and contradicted by one that reports the other inhibit state.

## Field rules

Persistent `MaxOutputCurrentAmps` maps to `evse.limit.configured_current` on the charger. Provisional `LimitCurrentMaxAmps` maps to `evse.limit.allocated_current` on the connector. The native provisional triple is retained as the device reports it, also while charging is inhibited. An inhibited readback is mapped to 0 A at the connector, never to the 6 A the native triple carries in a pause. With inhibit false, a present nonzero current maps as reported while it has a current native allocation. A default limit without an active allocation is not a provisional allocation.

For a qualified managed mutation with a known nonzero timeout, use the actual
set reply receipt plus the requested duration as a conservative driver
cutoff. This is not a station timing guarantee. A later t28 can qualify
the value without renewing that lifetime. On 26.34.0 a t28 timeout is remaining
seconds, not the requested duration (TEDAPI §7.1.1). Do not start a fresh
timeout when remaining seconds arrive.
A t28 received 70 s after a 60 s provisional set withholds the current allocation and retains the expiry fact.
At or after expiry withhold the current allocation, retain the expiry fact,
and preserve the native evidence.

A known nonzero current with an unresolved zero timeout retains the native unresolved-expiry disposition without inventing a deadline. A returned zero current with inhibit false leaves `evse.limit.allocated_current` unknown and keeps the zero in native evidence. These zero dispositions apply when the exact profile has no qualified zero semantics; they do not reinterpret the specified 26.34.0 removal behavior or authorize a zero-timeout send. Configured current is read wherever the exact qualified profile gives that field the required meaning. The t28 configured-current field contributes by its receipt in the same epoch. A present nonzero configured-current field supplies amperes. A newer t28 with field 2 explicitly zero supersedes an earlier persistent t8 as unknown and retains the raw zero and evidence without publishing a numeric limit. A t28 omitting field 2 supplies no update and the earlier still-current t8 remains the candidate. Units are ampere. The injected read-only projection is the non-sending getter. The operations above are separate from it.

On `26.34.0` and `26.42.0`, the [TEDAPI Specification](tedapi-specification.md#6411-627--628-wcapigetprovisionaloperationalparamsrequest--wcapigetprovisionaloperationalparamsresponse)
(§§6.4.10–6.4.11 and 7.1.3) defines three forms of the provisional parameters in
a 6/28 reply. Outside an active pause sent by the driver, the driver reads an
absent `inhibitCharging` member as false when the limit is present. It retains
member presence and values as received.

- **Limit alone.** The reply carries the default limit. The driver clears any
  earlier provisional allocation and publishes no allocated current.
- **Limit and timeout.** The reply carries a timed limit. The driver publishes
  the reported nonzero current while the allocation is current and applies the
  expiry rules above.
- **Limit and `inhibitCharging=true` after a factory reset.** The driver
  publishes 0 A at the connector and disabled supply at the charger.

While a pause sent by the driver is in force, a reply without `inhibitCharging`
confirms nothing and updates only the native readback. The TEDAPI Specification
(§7.1.3) leaves the reply while a request-set inhibit is active unspecified.

On both builds, the second member of 6/28, `configuredCurrentLimitAmps`, has
unspecified meaning (TEDAPI Specification §§6.4.11 and 7.8). It stays native and
supplies no `evse.limit.configured_current`. The settings reply (6/8) supplies
configured current from `MaxOutputCurrentAmps` with the receipt of that reply.

`WCVitals.instantaneousPowerWatts` (field 22, [TEDAPI Specification](tedapi-specification.md#661-wcvitals) §6.6.1) maps to `evse.ac.total_active_power` on the charger resource, in watts, positive while energy flows into the vehicle.
The driver publishes the number as read, without rounding; the specification states no meaning for a negative value.
The member is a wrapper, whose absence means no value (TEDAPI Specification §1.4).
A later vitals reply without the member takes the value away, and an absent value is never published as 0.
A number that is not finite, or that needs more than 18 decimal places, gives no value.
A reply without the `vitals` member changes nothing.
The driver reads typed vitals, and so this value, on `26.34.0` and `26.42.0`.
`instantaneousLineCurrent` stays native because the message names no phase.

## Relations

`evse.relation.connector_phase` is a gate rule where the pages document per-phase values, `evse.relation.connector_session` is a gate rule where the pages document a session per connector, and `evse.relation.evse_meter` is configuration for the charger's own energy counter. Phase values are phase dimensions of the connector. A session episode requires a documented native session start.

The TEDAPI message specification (§6.6.1) does not assign per-phase connector
measurements or a session start to `WCVitals`. Without those native facts the
phase and session relations are unknown, not absent. The meter relation
requires configuration of the charger’s own energy counter, not identification
of a separate meter from an energy value. A relation the pages do not support
is unknown with a reason naming the missing statement.
