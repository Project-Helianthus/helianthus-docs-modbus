# Huawei Read Pacing and Production Acquisition V1

## Scope and evidence basis

This page is the read-pacing envelope for the three Huawei gateway paths and the
production acquisition cycle that a read-only provider follows over a supplied
session: how many connections and requests, the gap between requests, the
deadline and attempt bounds, the cycle and its order, per-child isolation,
retention and loss, and the rules for reading at a production site. The groups
that the cycle reads are on the
[monitoring contract](monitoring-readonly-v1.md), and the identity reads are on
the [SmartLogger observation](smartlogger-observed-inventory-v1.md), the
[EMMA observation](emma-observed-identity-v1.md), and the
[S-Dongle observation](sdongle-observed-identity-v1.md). The historical V1 name
implies no stability before Helianthus 1.0.

Read pacing is the transport's and follows the request interval the device's published interface states. Where the document states none, this page adds no pacing figure. On persistent dongle non-response the transport backs off, values show stale or unknown meanwhile, and reads resume without any approval. The registry companion for the providers is helianthus-modbusreg issue 349.

The evidence is the bounded read-only runs behind the three observation pages,
and the monitoring run per path that the monitoring contract describes. Each
run used one connection, one request in flight, a deadline of five seconds per
attempt, and at most four attempts per request. Timeouts, transport errors,
undecodable frames, and the exception codes 5, 6, and 11 were repeated, after 1,
2, and 4 s at the SmartLogger and the EMMA and after 5, 10, and 15 s at the
S-Dongle. Other exceptions were recorded and not repeated. The gap between requests
was 750 ms at the SmartLogger and the EMMA, and 5 s at the S-Dongle. The grades
are those of the monitoring contract: Proven needs a live observation, a fact
that only a document states is never Proven, and Unknown means that neither
source settles it.

| Path | Monitoring run | Connections | Wire attempts | Duration |
| --- | --- | --- | --- | --- |
| SmartLogger | 76 requests, 59 answered with data, 17 exceptions | 1 | 88, of which 12 are inventory pages beyond the first; no repeat | about 67 s |
| EMMA | 46 requests, 37 answered with data, 9 exceptions | 1 | 50, of which 4 are inventory pages beyond the first; no repeat | about 39 s |
| S-Dongle | 31 requests, 25 answered with data, 2 exceptions, 4 timeouts | 1 | 44 | about 369 s, 200 s of it the four unit 0 timeouts |

## Shared envelope

| ID | Statement | Grade |
| --- | --- | --- |
| PE-01 | Every request of each monitoring run was carried on one TCP connection, with one request in flight, and the gateway answered under that discipline on all three paths. | Proven |
| PE-02 | The consulted editions of the three gateway families each state a response deadline of five seconds. The longest reply observed in an answered run took about 1.9 s, at the S-Dongle child. | Proven (observed replies); documentary deadline |
| PE-03 | Apart from the first request of an S-Dongle connection (PD-01), every exception arrived as a reply within the same latency band as data replies, so an exception did not need the deadline to expire. | Proven |
| PE-04 | The consulted editions bound an FC03 read at 1 to 125 registers. The largest gateway group on the monitoring contract is 46 registers, a catalogue card read is at most 48, and the largest observed group answered with data is 33 (the SmartLogger AC group). | Proven (observed groups); documentary bound |
| PE-05 | The consulted gateway editions state a frame maximum of 256 bytes. The groups of the monitoring contract stay far below it, while the SmartLogger's inventory pages exceed it (SL-14), so the documented maximum does not bound a tolerant reader. | Proven |
| PE-06 | At the EMMA, a client that the gateway does not allow is accepted at the TCP level and reset or closed after each request (EM-56). | Hypothesis |
| PE-07 | The effect of a second client on the same gateway, such as the vendor's cloud service, and the shortest sustainable gap and cycle on any path. | Unknown |

The read bound and the frame maximum of the editions do not agree: a response to
a 125-register FC03 read takes 259 bytes with its MBAP header, more than the
256-byte maximum, while a 123-register response takes 255 bytes. The gateway
reference settles this with a client policy of its own, not a vendor statement,
by capping a read at 123 registers. This contract adopts that cap as its own
policy (rule 5). The largest read of the driver is 48 registers,
so the cap changes no read, and it does not bound the inventory pages, whose
tolerance is on the SmartLogger observation.

Contract rules that apply to every path:

1. **One connection.** A provider owns exactly one connection per endpoint and
   never opens a second. A reconnect closes the current connection first and
   starts a new connection generation.
2. **One request in flight.** The next request is written only after the reply
   to the current one, or its deadline, and then the path's gap.
3. **Deadline.** Each attempt has a deadline of five seconds, the value that the
   consulted editions state. A shorter deadline would have failed the S-Dongle
   child's monitoring reads.
4. **Attempts.** A timeout, a transport error, an undecodable frame, and the
   exception codes 5, 6, and 11 are failed attempts, repeated at most three
   times with the path's backoff: 1, 2, and 4 s at the SmartLogger and the EMMA,
   and 5, 10, and 15 s at the S-Dongle, as observed. Any other exception is a
   definitive reply: it is recorded, retained, and not repeated in the cycle. A
   connection reset or close after a written request is a failed attempt, never
   evidence of absence.
5. **Extent.** A read is exactly one group or identity read of the linked pages,
   or one read of the plan of the selected catalogue card.
   Groups are never merged into a longer read, and a refused group is never split
   into reads that the monitoring contract does not list. No FC03 read exceeds
   123 registers.

## SmartLogger pacing

| ID | Statement | Grade |
| --- | --- | --- |
| PS-01 | At a gap of 750 ms, 76 requests on one connection were answered on their first attempt, 59 with data and 17 with an exception. | Proven |
| PS-02 | The first request on the connection, the counter read at unit 0, was answered on its first attempt, so no settle time after connect was needed. FC03 replies took 15 to 85 ms. | Proven |
| PS-03 | A whole inventory enumeration with its counter bracket took 15 exchanges in under 11 s (SL-17). | Proven |
| PS-04 | Whether the counter moves when the listing changes (SL-03), the shortest gap the logger sustains, and its behavior under a concurrent client. | Unknown |

Issue 01 of the V300R025C10 edition requires an interval of at least 200 ms
between two consecutive query commands. Issue 02 of that edition, and Issue 02
of the V300R026C10 edition, state at least 100 ms between queries instead. The
V300R024C10SPC191 edition states no interval. The two statements of the
V300R025C10 edition are carried as they stand, and no issue number or date
selects one. The observed gap of 750 ms meets every one of them.

Contract for the SmartLogger path:

1. **Gap.** 750 ms, the observed gap. It is never shortened below that until an
   observation shows a shorter gap answered, and never below 200 ms, the
   stricter of the two intervals that the issues of the V300R025C10 edition
   state, which meets both.
2. **Cycle.** A recommended cycle of 60 s (Hypothesis: the maximum sustained
   cycle was not measured). A cycle reads the counter, the two logger plant
   groups, the groups of each listed and allowed inverter, and the two windows of
   each listed and allowlisted meter: 31 reads for the observed eight M3 series
   inverters and two meters, about 23 s at the gap. An inverter read with a
   catalogue card takes that card's whole plan. When the read time of a cycle
   would exceed three quarters of the cycle, the cycle is lengthened; the gap is
   never shortened.
3. **Guard.** Each cycle starts with the counter read at unit 0, as the
   guard-counter rule of the [gateway contract](gateway-readonly-v1.md) orders.
4. **Re-enumeration.** On a changed counter, the cycle sends no routed read, and
   the next cycle runs one enumeration under the full counter bracket and then
   the routed identity reads. At most one enumeration runs per cycle. After
   three consecutive cycles whose bracket is unstable, the endpoint is
   `listing_unstable` and waits ten cycles before it tries again (Hypothesis:
   the counter never moved in any observation).
5. **Identity.** Identity and the listing are read at start, after a reconnect,
   and after a counter change, never otherwise.

## EMMA pacing

| ID | Statement | Grade |
| --- | --- | --- |
| PM-01 | At a gap of 750 ms, 46 requests on one connection were answered on their first attempt, 37 with data and 9 with an exception. | Proven |
| PM-02 | The first request on a fresh connection was answered on its first attempt (EM-59). FC03 replies took 9 to 581 ms, and one exception reply in the identity run took about 0.7 s. | Proven |
| PM-03 | From a capture host routed through another network, the summary of a refused run reports a TCP connect latency of about two seconds. The record holds no per-connection timing. | Hypothesis |
| PM-04 | Four refused runs received no Modbus reply: 311 of their 320 attempts were reset or closed by the peer after the request was written, whatever the request and the unit, and the other nine timed out (EM-53, EM-54). | Proven |
| PM-05 | Which register, if any, guards an EMMA listing (EM-32). | Unknown |

Contract for the EMMA path:

1. **Connect.** A connect attempt is allowed the same five seconds as a request,
   so a routed host's slower connect is not a failure (Hypothesis, PM-03).
2. **Gap and cycle.** 750 ms and a recommended cycle of 60 s. A cycle reads the
   three EMMA unit 0 site groups, the five built-in sensor groups, and then the
   plan of each listed and allowed inverter. A catalogue card plan with battery
   groups is 43 to 51 reads, so two such inverters need more than 60 s at the gap
   and the cycle is lengthened; the gap is never shortened.
3. **No guard.** The listing is read at start and after each reconnect only, and
   the gateway contract's rule that an unbracketed listing stays unconfirmed
   applies. A listing re-read that fails withholds every child of the endpoint
   for that cycle.
4. **Refusal signature.** When every request of a cycle ends with a reset or
   close after the write, the endpoint is `INSUFFICIENT_EVIDENCE` for the cycle,
   the provider waits at least one cycle, doubling the wait up to ten cycles, and
   it never scans or falls back. The operator checks the gateway's client
   allowlist.

## S-Dongle pacing

| ID | Statement | Grade |
| --- | --- | --- |
| PD-01 | In four sessions out of four, the first request on the connection was unanswered at its five-second deadline, and its repeat on the same connection was answered within tens of milliseconds. The fourth session is the meter run of the monitoring contract. Every later request to units 1 and 100 was answered on its first attempt. | Proven |
| PD-02 | The first request on a fresh connection goes unanswered once, whatever the request. | Hypothesis |
| PD-03 | At a gap of 5 s, the gateway unit's reads took 11 to 29 ms, the child's identity reads 13 to 47 ms, and the child's monitoring groups 17 to 1881 ms, with a median of about 0.36 s. | Proven |
| PD-04 | Unit 0 never answered: no data and no exception on any of four attempts per request (SD-30). | Proven |
| PD-05 | The consulted S-Dongle editions name the third word of the search-sequence read (FC03 offset 37410, quantity 3, at unit 100) a device change sequence number. It read the same value before and after the probes of one run (SD-07). Whether it changes when the child set changes is Unknown. | Proven (equal reads); change behavior Unknown |
| PD-06 | Whether a gap shorter than 5 s is sustained. | Unknown |

The consulted S-Dongle editions list values for the first word of that read,
and the observed value 4 is not among them. The read is used here only for its
third word and for the search state, never to decode the first word.

Contract for the S-Dongle path:

1. **First request.** The first request of each connection generation is the
   search-sequence read at unit 100. It may take one extra attempt on the same
   connection, and its first timeout is not counted as a failure (Hypothesis,
   PD-02).
2. **Guard.** Each cycle starts with that read. When the state word is 0 and the
   change sequence word equals the value bound when the child was identified,
   the cycle reads the child. When either differs, or the read fails, no child
   read is sent in that cycle and the children are identified again at their
   units in the next cycle (Hypothesis, PD-05).
3. **Gap and deadline.** 5 s between requests, the observed gap, and the
   five-second deadline, which leaves margin over the child's longest observed
   reply of about 1.9 s.
4. **Cycle.** A recommended cycle of 60 s. A cycle reads the guard, the two
   unit 100 plant groups, and at each configured child its four inverter groups,
   the battery groups of its catalogue card, and the four meter windows. With the
   battery groups this takes more than 60 s at the gap, so the cycle is
   lengthened; the gap is never shortened.
5. **Units.** Unit 100 and the configured child units are addressed. Unit 0 and
   every other unit are never addressed; unit 0 costs about 50 s per request for
   no reply.

## Production acquisition cycle

The order within a cycle is fixed, and it is the same on every path: the
gateway guard, then the gateway's own groups, then the children in ascending
unit order, and within a child its groups in the order of the monitoring
contract.

| Path | Cycle order |
| --- | --- |
| SmartLogger | Counter at unit 0, then logger plant groups at unit 0. Read listed and allowlisted children after the gateway guard and gateway groups, in ascending child-unit order. For an inverter, read the groups of its profile or catalogue card. For a `PowerMeter` child, read FC03 at 32260 (33 words), followed by 32335 (30 words). |
| EMMA | site energy, site power, state of charge, and the built-in sensor groups at unit 0; at each listed and allowed inverter, the groups of its catalogue card, or the status, string, and energy groups where no card row covers it |
| S-Dongle | Search-sequence guard at unit 100, then plant power and plant active power at unit 100, then the status, string, power, and energy groups at each configured and qualified inverter. Each inverter also receives optional reads for the catalogue battery windows and the meter windows at 37100 (1 word), 37101 (24 words), 37125 (1 word), and 37126 (13 words). |

The groups, their offsets, and their counts are on the [monitoring
contract](monitoring-readonly-v1.md). The providers hold the order
([SmartLogger](https://github.com/Project-Helianthus/helianthus-modbusreg/blob/main/huawei/huawei_smartlogger_readonly_provider.go),
[EMMA](https://github.com/Project-Helianthus/helianthus-modbusreg/blob/main/huawei/huawei_emma_readonly_provider.go),
[S-Dongle](https://github.com/Project-Helianthus/helianthus-modbusreg/blob/main/huawei/huawei_sdongle_readonly_provider.go)). S-Dongle inverter
battery and meter window refusals follow the
[optional-group rules](inverter-battery-readonly-v1.md#optional-groups).

**Per-child isolation.** A failed required read, by timeout, exception, or a
malformed reply, withholds that child for the cycle only. Both SmartLogger
meter windows are required for that child to be current. A child failure never
fails a sibling or the gateway, never triggers a re-enumeration, a scan, or a
sibling repeat, and repeated failures back off that child alone. A failure of the
gateway guard or of the listing withholds every child of the endpoint for the
cycle, as the routing rules of the [gateway contract](gateway-readonly-v1.md)
state.

**Retention.** Each group's last complete reading is retained with the time of
the read that carried it, its unit, its connection generation, and its routed
identity or validated SmartLogger listing entry. A group either decodes whole
or contributes nothing for the cycle: no field is taken from a partial or
malformed reply, and a failed group keeps its last complete reading with its
original age. A fact's
freshness is the age of the reading that carried it, never the age of the
cycle. A reconnect starts a new connection generation, and no child reading is
taken in it before re-establishing the route. An inverter requires a fresh
identity read. A SmartLogger meter requires a validated listing and an
allowlisted routed unit.

**Loss.** What is not published is named, not hidden: a refused group, such as
the power group on the M3 series, the words of a group that the monitoring
contract does not consume, the groups of a child that no catalogue row covers,
and a battery zero that is no value under the [battery
rule](monitoring-readonly-v1.md#battery-rule). A consumer sees each of them as
Unknown, never as zero, empty, or false.

## Production-site rules

1. **Read only.** A provider sends FC03 reads of the groups of the monitoring
   contract and of the selected catalogue card and the identity reads of the
   observation pages, and nothing else.
   Device identification (FC2B with MEI 0x0e) is sent only for identity, at
   start and after a reconnect or a guard change. FC06, FC10, FC0x41, and FC0x17
   are never sent.
2. **Units.** Child reads go only to units in the intersection of the validated
   listing and the operator allowlist on the SmartLogger and EMMA paths, and
   only to configured and qualified inverter units on the S-Dongle path.
   The provider reads SmartLogger meter units only when the validated listing
   labels them `PowerMeter` and the operator allowlists them. PLC and backup-box
   units are withheld. The provider does not scan or probe other units.
3. **Provider reads.** The reads of the providers, which rule 1 names, need no
   approval at a site. Any other read needs the operator's approval at action
   time, and it is an observation, not production.
4. **Budget.** A cycle sends at most four wire attempts per read it plans, and a
   cycle that exhausts its budget ends, keeping what it has retained. No cycle
   starts while the previous one is still running.
5. **Concurrency.** A provider does not compete with another client. A gateway
   that refuses the connection, resets it, or stops answering is backed off for
   at least one cycle, doubling the wait up to ten cycles, and it is never
   reached through a second connection.
6. **Time of day.** Every monitoring read was taken in daylight at one operating
   point. A timeout or an exception at night is a failed or refused read, not a
   device state, and no value is assumed for standby.
7. **Identity fencing.** A changed identity at a child or at the gateway fences
   the earlier readings: they stay history with their original age, and no
   reading migrates to the new identity.
8. **Public artifacts.** No capture, endpoint, address, serial number, or value
   read at a site appears in a public artifact. Fixtures are synthetic.

## Documents consulted

| Document title | Document version | Document date | Used for |
| --- | --- | --- | --- |
| SmartLogger V300R024C10SPC191 ModBus Interface Definitions | Issue 52 | 2025-06-06 | the response deadline, the frame maximum, the read quantity bound, and the absence of an interval rule |
| SmartLogger V300R025C10 ModBus Interface Definitions | Issue 01 | 2025-12-22 | the minimum interval between query commands (p. 7), the response deadline, the frame maximum, and the read quantity bound |
| SmartLogger V300R025C10 ModBus Interface Definitions | Issue 02 | 2026-10-09 | the minimum interval of 100 ms between queries carried next to Issue 01 (p. 7) |
| SmartLogger V300R026C10 ModBus Interface Definitions | Issue 02 | 2026-10-09 | the minimum interval of 100 ms between queries carried next to Issue 01 of the V300R025C10 edition (p. 7) |
| SmartHEMS V100R024C00 MODBUS Interface Definitions | Issue 01 | 2024-07-15 | the response deadline, the frame maximum, and the read quantity bound on the EMMA path |
| SmartHEMS V100R025C00SPC102 MODBUS Interface Definitions | Issue V100R025C00SPC102 | 2025-08-14 | the response deadline, the frame maximum, and the read quantity bound on the EMMA path |
| SDongle V200R025C00SPC120 MODBUS Interface Definitions | Issue 01 | 2025-12-23 | the response deadline, the frame maximum, the read quantity bound, and the change sequence word of PD-05 |
| SDongle V200R022CC10 MODBUS Interface Definitions | Issue 02 | 2023-04-20 | the response deadline, the frame maximum, the read quantity bound, and the change sequence word of PD-05 |
| SUN2000MC V200R023C00 Modbus Interface Definitions | Issue 01 | 2023-03-17 | the read quantity bound for the inverter groups |
| Huawei gateway Modbus reference | reference baseline 2026-10-26.1 | 2026-10-26 | locating the interval statements of the three SmartLogger issues above; the frame arithmetic and its client policy of a 123-register cap on a read, which rule 5 adopts |

The observations behind the graded rows are the runs described in the scope
section. No value, table, label, or text of the documents is reproduced here.

**Copyright note.** The information on this page that is derived from the
SmartLogger and SUN2000MC documents listed above is attributed to Huawei
Technologies Co., Ltd., which retains the copyright in those documents. This
page states that information in its own words and does not reproduce the
documents. The CC0-1.0 dedication of this page covers its own expression only
and does not relicense those documents.

**Copyright note.** The information on this page that is derived from the
SmartHEMS and SDongle documents listed above is attributed to Huawei Digital
Power Technologies Co., Ltd., which retains the copyright in those documents.
This page states that information in its own words and does not reproduce the
documents. The CC0-1.0 dedication of this page covers its own expression only
and does not relicense those documents.

**Reference note.** The facts that the Documents consulted section attributes
to the Huawei gateway Modbus reference were taken through that independent
documentary work, whose contributors dedicate its original writing under
CC0-1.0. The vendor documents it cites keep their rights, as the copyright note
states. This page restates those facts in its own words and carries over none
of the reference's engineer-review or operational-authorization clauses.

## Open questions

1. What is the shortest gap and the longest sustained cycle on each path, and
   how does a concurrent client, such as the vendor's cloud service, change them
   (PE-07)?
2. Does the SmartLogger counter or the S-Dongle change sequence word move when
   the child set changes (PS-04, PD-05)? Neither has been seen to move.
3. Is the S-Dongle's first-request non-response a property of every fresh
   connection (PD-02), and does a settle time before the first request avoid it?
4. What guards an EMMA listing (PM-05)?
5. Does a provider at the stated gap and cycle stay answered over hours, in
   standby and at night? Every run lasted minutes and was taken in daylight.
