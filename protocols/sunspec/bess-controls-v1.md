# SunSpec BESS controls

This contract covers native write access for Models 802, 803, and 804 at the
[V2 schema revision](read-only-core-v2.md#schema-revision). `RW` is declared
access. It does not establish device implementation, hardware qualification,
or operation admission. The [V2 read projection](read-only-core-v2.md) treats
these points as observations with `NO_SEND`.

## Native addressing

`H` is the Modbus register offset of the model ID word in the selected model
occurrence. The length word `L` is at `H + 1`. Payload offset `p` maps to
`H + 2 + p`. `L` counts payload registers. One register is 16 bits.

Select the exact model occurrence in the device's chain. Use its declared
length and count fields to verify the point span. An unavailable count,
inconsistent length, or truncated block leaves the span unresolved. A model
ID, an occurrence ordinal and a repeated-group ordinal describe different
parts of the selection. The address formulas are relative to the selected
occurrence and define no fixed device address.

## Model 802

The fixed payload has 62 registers and no repeats. The full span including the
header is 64 registers. `SoC_SF` is a `sunssf` at payload offset 54 (`H + 56`).
The reserve points express percent of nominal energy capacity (`%WHRtg`).
Their native value is the raw word multiplied by `10^SoC_SF`.

| Point | Payload offset | Register offset | Registers | Type | Access | Scale | Unit | Declared values and meaning |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `SocRsvMax` | 7 | `H + 9` | 1 | `uint16` | RW | `SoC_SF` | `%WHRtg` | Upper reserve setpoint. |
| `SoCRsvMin` | 8 | `H + 10` | 1 | `uint16` | RW | `SoC_SF` | `%WHRtg` | Lower reserve setpoint. |
| `CtrlHb` | 17 | `H + 19` | 1 | `uint16` | RW | None | None | Controller heartbeat counter. It advances every second and periodically returns to zero. |
| `AlmRst` | 18 | `H + 20` | 1 | `uint16` | RW | None | None | `1` requests a latched-alarm reset. The battery is expected to return the point to `0` when the reset completes. |
| `SetOp` | 48 | `H + 50` | 1 | `enum16` | RW | None | None | `1` = `CONNECT` (initialize the bank and close contactors for enabled strings), `2` = `DISCONNECT` (open contactors for all strings). |
| `SetInvState` | 49 | `H + 51` | 1 | `enum16` | RW | None | None | Reports inverter state to the battery. `1` = `INVERTER_STOPPED`, `2` = `INVERTER_STANDBY`, `3` = `INVERTER_STARTED`. |

`ReqInvState` is the battery's request to the inverter. `SetInvState` informs
the battery of inverter state changes.

## Model 803

The fixed payload is 26 registers. `NStr` is a `uint16` at payload offset 0
(`H + 2`) and gives the number of 32-register string repeats. The payload
length is `26 + 32*NStr`. The nominal length of 58 corresponds to one repeat.

Use the one-based ordinal `i` of the string repeat within this occurrence,
`1 <= i <= NStr`. Its payload base `B` is `26 + 32*(i - 1)`. A repeat offset
`r` maps to payload offset `B + r` and register offset `H + 2 + B + r`.
There is no selectable repeat when `NStr` is zero. There are no writable
points in the fixed block.

| Point | Repeat offset | Payload offset | Register offset | Registers | Type | Access | Scale | Unit | Declared values and meaning |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `StrSetEna` | 28 | `B + 28` | `H + 56 + 32*(i - 1)` | 1 | `enum16` | RW | None | None | `1` = `ENABLE_STRING`, `2` = `DISABLE_STRING`. |
| `StrSetCon` | 29 | `B + 29` | `H + 57 + 32*(i - 1)` | 1 | `enum16` | RW | None | None | `1` = `CONNECT_STRING`, `2` = `DISCONNECT_STRING`. |

Both points are expected to return to `0` on completion.

## Model 804

The fixed payload is 46 registers. `Idx` is a `uint16` at payload offset 0
(`H + 2`) and reports a one-based string index within the bank. `NMod` is a
`uint16` at payload offset 1 (`H + 3`) and gives the number of 16-register
module repeats. The payload length is `46 + 16*NMod`. The nominal length of
62 corresponds to one repeat. The module repeats start at payload offset 46
and declare no writable points.

Both writable points belong to the fixed block of the selected Model 804
occurrence. Their offsets are independent of `Idx` and `NMod`. The relation
between `Idx` and any Model 803 occurrence or repeat is unknown. The V2
projection infers no such relation.

| Point | Payload offset | Register offset | Registers | Type | Access | Scale | Unit | Declared values and meaning |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `SetEna` | 34 | `H + 36` | 1 | `enum16` | RW | None | None | Enables or disables the string. The command values are unknown. |
| `SetCon` | 35 | `H + 37` | 1 | `enum16` | RW | None | None | `1` = `CONNECT_STRING`, `2` = `DISCONNECT_STRING`. |

Both points are expected to return to `0` on completion. `SetEna` has no
declared command symbols or values. The `StrSetEna` values from Model 803
therefore provide no encoding for `SetEna`.

## Interpretation limits

`AlmRst`, `StrSetEna`, `StrSetCon`, `SetEna`, and `SetCon` describe zero as a
return value on completion. Zero has no declared command meaning for these
points. A zero observation alone leaves the effect of a particular request
unknown. The string status words `StrSt` in Model 803 and `St` in Model 804
separately report enabled state at bit 0 and contactor status at bit 1.

The definitions leave the allowed reserve setpoint ranges and their ordering
constraints unknown. They give no heartbeat reset interval, missed-heartbeat
threshold, or effect of heartbeat loss. Device prerequisites and interlocks,
write ordering, persistence, completion timing, and failure and effect
confirmation rules are also unspecified. The [register-write contract](../modbus/register-write-v1.md)
defines transport acknowledgement and qualified readback separately.
