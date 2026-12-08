# Fronius SunSpec Observed Chain V1

One sanitized observation reported Common strings `Fronius`, `Symo GEN24 10.0`,
and `1.41.11-1`, with ordered model occurrences
`1/65, 113/60, 120/26, 121/30, 122/44, 160/88, 124/24, FFFF/0`.
It used FC03 holding-register reads, unit ID `1`, and PDU offset `40000` for
the SunSpec signature. This is a device-specific observation, not a default
transport configuration or product-family support statement.

The reported identity and ordered chain describe this observation. Current
reads follow the [Fronius SunSpec float contract](../fronius/sunspec-float-v1.md)
and accept the reported firmware as a native value.
