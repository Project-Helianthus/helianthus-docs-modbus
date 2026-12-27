# Modbus Phase-One Wire Reference V1

## License And Scope

This implementation-neutral reference is covered by
[the repository license policy](../../LICENSE), CC0-1.0. It summarizes the public wire facts
needed for FC03, FC04, FC2B/MEI0E, Modbus TCP, and Modbus RTU. It contains no
Helianthus scheduler, profile, qualification, gateway, or semantic policy.

[Evidence for an unmatched TCP reply](#evidence-for-an-unmatched-tcp-reply) also
defines terms that are local to a reader. It marks each of them as local. They
are not wire fields, and the upstream sources do not define them.

The normative upstream sources are:

1. [MODBUS Application Protocol Specification V1.1b3](https://www.modbus.org/file/secure/modbusprotocolspecification.pdf)
2. [MODBUS Messaging on TCP/IP Implementation Guide V1.0b](https://www.modbus.org/file/secure/messagingimplementationguide.pdf)
3. [MODBUS over Serial Line Specification and Implementation Guide V1.02](https://www.modbus.org/file/secure/modbusoverserial.pdf)

Those source documents are not redistributed here. If this summary conflicts
with an upstream source, the upstream source controls the wire protocol and
this reference requires correction.

## Common PDU

Multi-byte numerical PDU fields are encoded most-significant byte first. A
Modbus PDU is at most 253 bytes:

```text
request PDU   = function_code || request_data
response PDU  = function_code || response_data
exception PDU = (request_function_code | 0x80) || exception_code
```

An exception PDU is exactly two bytes. Its function byte is the requested
function with bit 7 set. The second byte is the exception code.

## FC03 And FC04

Read Holding Registers uses function `0x03`. Read Input Registers uses function
`0x04`. Their request layout is:

```text
function_code       1 byte
starting_address    2 bytes
quantity_registers  2 bytes
```

The quantity is in `1..125`. The 16-bit starting address is the zero-based PDU
address. The requested inclusive range must not wrap the 16-bit address space.

A successful response is:

```text
function_code  1 byte, equal to the request function
byte_count     1 byte, equal to 2 * requested quantity
register_data  byte_count bytes
```

Each register occupies two bytes in most-significant-byte-first order. FC03 and
FC04 are different functions and different logical tables even when their
numeric address and returned words are equal.

## FC2B/MEI0E Read Device Identification

### Request

The request PDU is exactly:

```text
function_code       1 byte = 0x2B
mei_type            1 byte = 0x0E
read_device_id_code 1 byte = 0x01, 0x02, 0x03, or 0x04
object_id           1 byte
```

The access codes are:

| Code | Access |
| --- | --- |
| `0x01` | basic stream |
| `0x02` | regular stream |
| `0x03` | extended stream |
| `0x04` | one specific object |

The first transaction of a stream traversal requests object `0x00`. Each
continuation requests the exact `next_object_id` from the preceding response.
Individual access uses the requested object's identifier directly.

### Objects

| Range | Category |
| --- | --- |
| `0x00` | VendorName, mandatory basic object |
| `0x01` | ProductCode, mandatory basic object |
| `0x02` | MajorMinorRevision, mandatory basic object |
| `0x03` | VendorUrl, optional regular object |
| `0x04` | ProductName, optional regular object |
| `0x05` | ModelName, optional regular object |
| `0x06` | UserApplicationName, optional regular object |
| `0x07..0x7F` | reserved |
| `0x80..0xFF` | extended product-dependent objects |

Object values are length-delimited byte strings on the wire.

### Response

A successful response begins with:

```text
function_code       1 byte = 0x2B
mei_type            1 byte = 0x0E
read_device_id_code 1 byte = echoed request code
conformity_level    1 byte = 0x01, 0x02, 0x03, 0x81, 0x82, or 0x83
more_follows        1 byte = 0x00 or 0xFF
next_object_id      1 byte
number_of_objects   1 byte
```

It is followed by exactly `number_of_objects` tuples:

```text
object_id      1 byte
object_length  1 byte
object_value   object_length bytes
```

The low seven bits of conformity identify basic, regular, or extended
conformity. Bit 7 reports individual-access capability.

For individual access, exactly one object is returned, its identifier equals
the requested identifier, individual-access capability is reported,
`more_follows` is zero, and `next_object_id` is zero. An unknown individual
object returns exception code `0x02`.

For stream access, objects are returned in identifier order. A response too
large for one PDU is segmented. `more_follows == 0xFF` supplies the next cursor;
`more_follows == 0x00` has `next_object_id == 0x00`. An illegal Read Device ID
code returns exception code `0x03`. A device asked for a higher category than
its conformity responds according to its actual conformity.

For stream access, an object identifier unknown to the server is handled as a
request for object `0x00`, restarting at the beginning. Clients therefore need
bounded progress detection when following continuation cursors.

The maximum value bytes for a single object in a legal response is 244: the
253-byte PDU maximum minus the seven-byte response header and two-byte object
tuple header.

## Modbus TCP ADU

A Modbus TCP ADU is at most 260 bytes:

```text
transaction_id  2 bytes
protocol_id     2 bytes = 0
length          2 bytes = bytes following this field
unit_id         1 byte
pdu             length - 1 bytes
```

`length` includes the unit identifier and PDU and is in `2..254`. TCP is a byte
stream: the MBAP length delimits an ADU, independently of socket-read
boundaries. The server copies the request transaction identifier into the
response. The identifier pairs concurrent transactions on one connection.

### Evidence for an unmatched TCP reply

A reader can receive a complete, well-formed ADU that does not answer its read.
This section states what such a frame establishes and which facts a reader must
retain to show it. The retained facts are diagnostic evidence. They are not a
result of the read.

#### Retained facts

Byte positions count from zero at the start of the ADU.

| Fact | Origin | Meaning |
| --- | --- | --- |
| Received transaction identifier | Wire, ADU bytes 0 and 1 | The value in the received frame, `0x0000..0xFFFF`. |
| Received unit | Wire, ADU byte 6 | The `unit_id` in the received frame. |
| Received function | Wire, ADU byte 7 | The first PDU byte, with bit 7 as received. |
| Presence of each received field | Local | Whether the field was received at all. |
| Requested unit and function | Local copy of the sent request | The values that the received unit and function are compared with. They are known only when the reader has a record of the transaction. |
| Unit significance | Local knowledge of how the server is addressed | Whether the unit selects a device behind a gateway or bridge, as defined under [Correlation](#correlation). |
| Connection generation | Local | Which TCP connection of the reader delivered the frame. Each new connection is a new generation. |
| Transaction state at receive time | Local | `active`, `retired`, or `unknown`, as defined below. |

Zero is a valid transaction identifier and a possible unit value. A received
`0x0000` is therefore present with the value zero. It differs from an absent
identifier, and a reader must not use zero to mean that no frame was received.

The transaction state belongs to one identifier on one connection generation:

| State | Meaning |
| --- | --- |
| `active` | The reader sent a request with this identifier on this connection and still waits for its response. |
| `retired` | The reader sent such a request and no longer waits: the request was completed, timed out, or was abandoned, or its connection was replaced. The reader still has the record. |
| `unknown` | The reader has no record of such a request on this connection. It either never sent one or no longer has the record, and the state does not say which. |

The state is the one that applied when the frame arrived, before the frame was
processed. A later change does not alter it. If a reader ends a read because of
a frame, the evidence for that frame keeps the state that its own identifier had
on arrival. For example, a frame that cited the live transaction keeps `active`,
and a frame that cited an unrecorded identifier keeps `unknown`.

#### Correlation

A received frame is correlated with a read only when all of these hold:

1. The frame arrived on the connection generation that carried the request.
2. Its transaction identifier is present and names the `active` transaction of
   that read.
3. Its unit equals the requested unit, when the unit is significant.
4. Its function equals the requested function, or that function with bit 7 set.

The TCP/IP implementation guide makes the unit significant only for some
servers:

- For a device behind a gateway or bridge, the unit identifies the device, and
  condition 3 applies.
- For a server connected directly to TCP, the connection identifies the server.
  The received unit is not significant and is not compared. For example, a
  request with unit `0xFF` and a reply with unit `0x00` are correlated when the
  other conditions hold.

A reader that does not know which form applies cannot treat a different unit as
a match or as an established unit conflict. It retains both values as evidence.

The transaction identifier, unit, and function are protocol fields. The unit
significance, the generation, the state, and the decision to accept or refuse a
frame are local.

Only a correlated normal response with a valid layout for the requested
quantity satisfies the read. A correlated exception response ends the read with
its exception code and supplies no register data.

#### Cases

The examples use one FC03 read of one register at address `0x0000` from unit
`0x01` behind a gateway, sent with transaction identifier `0x0000`. The unit is
therefore significant:

```text
request            00 00  00 00  00 06  01  03 00 00 00 01
matching response  00 00  00 00  00 05  01  03 02 00 2A
wrong unit         00 00  00 00  00 05  02  03 02 00 2A
unknown            00 07  00 00  00 05  01  03 02 00 2A
wrong function     00 00  00 00  00 05  01  04 02 00 2A
```

The old-generation and abandoned-request frames have the same bytes as the
matching response. Only the local facts separate them from it.

| Case | Received transaction identifier | State at receive time | Generation | Received unit | Received function | What is established | Satisfies the read |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Matching response | present, `0x0000` | `active` | current | `0x01` | `0x03` | A correlated response. | Yes |
| Live transaction, wrong unit | present, `0x0000` | `active` | current | `0x02` | `0x03` | A unit conflict: the frame cites the live transaction and another unit. | No |
| Unknown transaction | present, `0x0007` | `unknown` | current | `0x01` | `0x03` | A frame arrived that cites no recorded transaction. | No |
| Old generation | present, `0x0000` | `retired` or `unknown` | earlier | `0x01` | `0x03` | A frame arrived on an earlier connection. An equal identifier on the current connection is another transaction. | No |
| Abandoned request | present, `0x0000` | `retired` | current | `0x01` | `0x03` | A frame arrived for a request that the reader no longer waits for. | No |
| Live transaction, wrong function | present, `0x0000` | `active` | current | `0x01` | `0x04` | The frame cites the live transaction and another function. | No |
| Missing reply | absent | none, no frame arrived | none, no frame arrived | absent | absent | No response arrived before the reader stopped waiting. | No |

#### Limits of the evidence

A unit conflict needs a received frame on the current generation, an `active`
transaction, a significant unit, and a received unit that differs from the
requested unit. For a server connected directly to TCP, a different unit is not
a unit conflict. A generic failed read, such as a timeout, a closed connection,
or an error without these facts, cannot establish a unit conflict. With an
`unknown` transaction there is no requested unit to compare. With a `retired`
one, a different unit does not concern a live read.

A unit conflict does not establish which device produced the frame, why the
unit differs, or whether the requested unit is reachable. The origin of the
register data in the frame is therefore undetermined. They can come from the
requested unit, the cited unit, or another source. A reader must not report them
as values of any unit.

An unmatched frame supplies no result to any read. Whether the reader ends the
live read at once or continues to wait is a local choice that this reference
does not set. If the transaction stays `active`, a later matching response can
still satisfy the read.

The identifier has 16 bits, so a reader can use a value again on one connection.
If a late response to the earlier request then arrives with the same unit and
function, these facts cannot separate it from a response to the new request.

## Modbus RTU ADU

An RTU ADU is at most 256 bytes:

```text
unit_address  1 byte
pdu           at most 253 bytes
crc16         2 bytes, low-order CRC byte first
```

Individually addressable units are `1..247`. Address `0` is broadcast;
`248..255` are reserved.

CRC is CRC-16/Modbus over `unit_address || pdu`: initial register `0xFFFF`,
reflected polynomial `0xA001`, least-significant bit processed first, and no
final XOR. The low-order CRC byte is transmitted first.

An RTU frame is one continuous character stream. Frames are separated by at
least 3.5 character times. A gap greater than 1.5 character times within a
frame makes that frame incomplete. At baud rates above 19,200, the serial-line
guide recommends fixed timers of 750 microseconds for t1.5 and 1,750
microseconds for t3.5.
