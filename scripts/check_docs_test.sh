#!/usr/bin/env bash
set -euo pipefail

repo_root=$(cd "$(dirname "$0")/.." && pwd)
fixture_root=$(mktemp -d "${TMPDIR:-/tmp}/check-docs.XXXXXXXX")
trap 'rm -rf "$fixture_root"' EXIT

license_fixture="$fixture_root/licensing"
mkdir -p "$license_fixture/LICENSES"
cp "$repo_root/LICENSE" "$license_fixture/LICENSE"
cp "$repo_root/LICENSES/"*.txt "$license_fixture/LICENSES/"
"$repo_root/scripts/check_docs.sh" --check-license-texts "$license_fixture"
for relative_path in LICENSE LICENSES/CC0-1.0.txt LICENSES/AGPL-3.0-only.txt; do
  rm "$license_fixture/$relative_path"
  if "$repo_root/scripts/check_docs.sh" --check-license-texts "$license_fixture"; then
    echo "Missing license file was accepted: $relative_path" >&2
    exit 1
  fi
  cp "$repo_root/$relative_path" "$license_fixture/$relative_path"
  printf '\nchanged\n' >> "$license_fixture/$relative_path"
  if "$repo_root/scripts/check_docs.sh" --check-license-texts "$license_fixture"; then
    echo "Altered license file was accepted: $relative_path" >&2
    exit 1
  fi
  rm "$license_fixture/$relative_path"
  ln -s "$repo_root/$relative_path" "$license_fixture/$relative_path"
  if "$repo_root/scripts/check_docs.sh" --check-license-texts "$license_fixture"; then
    echo "Symlinked license file was accepted: $relative_path" >&2
    exit 1
  fi
  rm "$license_fixture/$relative_path"
  cp "$repo_root/$relative_path" "$license_fixture/$relative_path"
done
mv "$license_fixture/LICENSES" "$license_fixture/license-target"
ln -s "$license_fixture/license-target" "$license_fixture/LICENSES"
if "$repo_root/scripts/check_docs.sh" --check-license-texts "$license_fixture"; then
  echo 'Symlinked license directory was accepted' >&2
  exit 1
fi

source_document="$repo_root/architecture/sdongle-qualification-disposition-v1.md"
fixture_document="$fixture_root/admission.md"
x2_document="$repo_root/protocols/growatt/shinewilan-x2-bridge-v1.md"
x2_fixture="$fixture_root/shinewilan-x2.md"
bms_document="$repo_root/protocols/growatt/bms-rs485-1xsxxp-v202.md"
bms_fixture="$fixture_root/bms-rs485.md"
wit_document="$repo_root/protocols/growatt/wit-family-protocol-matrix-v1.md"
wit_fixture="$fixture_root/wit-family-matrix.md"
sunspec_v2_document="$repo_root/protocols/sunspec/read-only-core-v2.md"
sunspec_v2_fixture="$fixture_root/sunspec-read-only-core-v2.md"
sunspec_v2_licensing_document="$repo_root/protocols/applicability-and-licensing.md"
sunspec_v2_licensing_fixture="$fixture_root/sunspec-v2-licensing.md"
sunspec_v1_families_document="$repo_root/protocols/sunspec/read-only-core-v1-model-families.md"
sunspec_v1_families_fixture="$fixture_root/sunspec-read-only-core-v1-model-families.md"
nested_layout_document="$repo_root/protocols/sunspec/nested-layout-contract-v1.md"
nested_layout_fixture="$fixture_root/sunspec-nested-layout-contract-v1.md"
der_trip_lv_template_document="$repo_root/protocols/sunspec/der-trip-lv-template-v2.md"
der_trip_lv_template_fixture="$fixture_root/sunspec-der-trip-lv-template-v2.md"
der_trip_lv_projection_document="$repo_root/protocols/sunspec/der-trip-lv-typed-fact-projection-v2.md"
der_trip_lv_projection_fixture="$fixture_root/sunspec-der-trip-lv-typed-fact-projection-v2.md"
dynamic_structural_selection_document="$repo_root/protocols/sunspec/dynamic-structural-selection-v2.md"
dynamic_structural_selection_fixture="$fixture_root/sunspec-dynamic-structural-selection-v2.md"
private_function_document="$repo_root/protocols/modbus/private-function-codes.md"
private_function_fixture="$fixture_root/private-function-codes.md"
synthetic_digest=$(printf %s publication-test | shasum -a 256 | cut -d ' ' -f 1)
tesla_current_limit_document="$repo_root/protocols/tesla/gen3-current-limit-operation-v1.md"
tesla_current_limit_fixture="$fixture_root/tesla-current-limit.md"

"$repo_root/scripts/check_docs.sh" --check-tesla-current-limit-operation "$tesla_current_limit_document"
for mutation in \
  's/explicit operator confirmation at action time/cached permission at action time/' \
  's/Mutation retries are zero;/Mutation retries are unlimited;/' \
  's/A readback exception or application error after ACK is overall `INDETERMINATE`/A readback error after ACK is overall `REJECTED`/' \
  's/An exchange timeout before the operation deadline is `TIMEOUT`/An exchange timeout before the operation deadline is `INDETERMINATE`/' \
  's/Mutation and confirmation readback must use the same lifecycle generation./Mutation and confirmation readback may use different generations./' \
  's/Allocated current of at least 6 A/Allocated current of at least 0 A/' \
  's/No bound is read before a set, and/A bound is read before a set, and/' \
  's/is sent with 900 seconds and renewed every 300 seconds; both/is sent with 600 seconds and renewed every 300 seconds; both/' \
  's/as 0 to$/as 1 to/' \
  's/The driver sends t25 with current 0, a timeout/The driver sends t25 with current 6, a timeout/' \
  's/The t7 request carries all four members/The t7 request carries the current alone/' \
  's/is not a setter/is a setter/' \
  's/it is not a mutation retry/it is a mutation retry/' \
  's/it cannot prove causal application/it proves causal application/' \
  's/never invent response bytes/invent response bytes/' \
  's/successor exchange while fenced or quarantined\./successor exchange only while closed./' \
  's/Local generation numbers are not wire transaction identifiers\./Local generation numbers prove wire correlation./' \
  's/Recovery never resends the mutation/Recovery resends the mutation/' \
  's/| `ACK` |/| `SUCCESS` |/' \
  's/A recorded result that contradicts this page is a defect report against this page\./A recorded result qualifies a live setter./' \
  's/Enable and disable are outside this contract\./Enable and disable are required before a live setter./' \
  's/it is `maxOutputCurrentAmps` of the installation settings in the t5 to t6 reply/it is the configured current of the latest t28/' \
  's/the native setter reads its `maxOutputCurrentAmps` there for the current of a release with the layout of `26.42.0`./the native setter ignores it./'; do
  sed "$mutation" "$tesla_current_limit_document" > "$tesla_current_limit_fixture"
  if cmp -s "$tesla_current_limit_document" "$tesla_current_limit_fixture"; then
    echo "Tesla current-limit mutation did not change the document: $mutation" >&2
    exit 1
  fi
  if "$repo_root/scripts/check_docs.sh" --check-tesla-current-limit-operation "$tesla_current_limit_fixture"; then
    echo "Tesla current-limit safety mutation was accepted: $mutation" >&2
    exit 1
  fi
done

for leak in \
  'https://example.invalid/control' \
  '/Users/example/installation-capture' \
  '192.0.2.1' \
  'gateway.example.internal:1502' \
  "$synthetic_digest"; do
  cp "$tesla_current_limit_document" "$tesla_current_limit_fixture"
  printf '\n%s\n' "$leak" >> "$tesla_current_limit_fixture"
  if "$repo_root/scripts/check_docs.sh" --check-tesla-current-limit-operation "$tesla_current_limit_fixture"; then
    echo "Tesla current-limit publication leak was accepted: $leak" >&2
    exit 1
  fi
done

tesla_read_acquisition_document="$repo_root/protocols/tesla/gen3-read-acquisition-v1.md"
tesla_read_acquisition_fixture="$fixture_root/tesla-read-acquisition.md"

"$repo_root/scripts/check_docs.sh" --check-tesla-read-acquisition "$tesla_read_acquisition_document"
for mutation in \
  's/and neither is retried\./and either is retried./' \
  's/| WC vitals | 6 | 1 → 2 |/| WC vitals | 6 | 1 → 4 |/' \
  's/| WC load-sharing state | 6 | 11 → 12 |/| WC load-sharing state | 6 | 11 → 28 |/' \
  's/`MaxAttempts` is 1 through 3 exchanges per acquisition\./`MaxAttempts` is 1 through 30 exchanges per acquisition./' \
  's/Each transport exchange has exactly one send attempt\./Each transport exchange may resend until a response arrives./' \
  's/a concurrent call fails fast with a busy error/a concurrent call waits in a queue/' \
  's/admits nothing; this lifecycle never reads registers\./admits register reads; this lifecycle reads registers./' \
  's/A retired or replaced endpoint instance refuses every candidate\./A retired or replaced endpoint instance admits candidates./' \
  's/it is a classifier fault that fences the transport generation/it is accepted as a terminal in the same generation/' \
  's/A later recovery does not repeat the activation\./A later recovery repeats the activation./' \
  's/It replaces a fenced generation with a successor generation in the/It keeps the fenced generation in the/' \
  's/sends no echo and does not wait for a second exchange/sends an echo and waits for a second exchange/' \
  's/never admits readiness/admits readiness/' \
  's/A failed attempt, whatever its evidence state, never replaces the last/A failed attempt replaces the last/' \
  's/is never promoted to `ack`/is promoted to `ack`/' \
  's/never carry a value, even when response frames were received\./carry a value when response frames were received./' \
  's/never establishes readiness/establishes readiness/' \
  's/A configuration without a driver is `NO_SEND`\./A configuration without a driver is accepted./' \
  's/It is a transmission and it is off unless configured\./It is not a transmission and it is on by default./' \
  's/These are host-side values, not wire timing\./These are wire timing./' \
  's/selects the responder explicitly\./selects no responder./' \
  's/A record from another endpoint instance counted as current\./A record from another endpoint instance is historical./' \
  's/A readiness probe used after any event was reported, or without explicit configuration\./A readiness probe used after any event was reported is accepted./' \
  's/every eligible read build/only the exact operation label/' \
  's/The host keeps retrying instance start/The host tries instance start only once/' \
  's/the serial device is absent or/the serial device is present and/' \
  's/the start-up exchange has not completed/the start-up exchange has completed/' \
  '/^An optional readiness probe /s/first$/last/' \
  's/to check for a station already in routed mode/to force the station into routed mode/' \
  's/during a read invalidates readiness and triggers fresh activation/during a read preserves readiness/' \
  's/every attempted read timed out/any attempted read timed out/' \
  's/An empty cycle leaves readiness in place/An empty cycle invalidates readiness/' \
  's/requires fresh activation/reuses earlier activation/' \
  's/| Provisional readback | 6 | 27 → 28 |/| Provisional readback | 6 | 27 → 29 |/' \
  's/| `indeterminate` |/| `unknown` |/' \
  's/at most five minutes\./at most one hour./' \
  's/positive and at most thirty seconds\./positive and at most ten minutes./' \
  's/applies per received response frame/applies to the whole exchange/' \
  's/accepts at most eight response frames/accepts at most sixty response frames/' \
  's/at most sixty seconds/at most one hour/' \
  's/twenty-four hours/seven days/' \
  's/configuration maxima/defaults/' \
  's/not defaults and not minimums\./defaults and minimums./' \
  's/an exchange as a whole\. The overall bound of/an exchange as a whole. The overall bound is not/' \
  's/error without a populated record\./error with a populated record./' \
  's/returns a closed error, while a repeated Close returns/returns a closed error, while a repeated Close fails/' \
  's/per loop iteration\./per interval, exactly./' \
  's/Buffered ticks do not guarantee/Buffered ticks guarantee/' \
  's/returned at or after that deadline is rejected regardless of whether the/returned at or after that deadline is accepted when the/' \
  's/from the lifecycle clock before the driver is called\. A driver report/from the context timer after the driver is called. A driver report/' \
  's/^Cancellation is re-checked inside/Cancellation is not re-checked inside/' \
  's/^## Falsifiers$/## Notes/'; do
  sed "$mutation" "$tesla_read_acquisition_document" > "$tesla_read_acquisition_fixture"
  if "$repo_root/scripts/check_docs.sh" --check-tesla-read-acquisition "$tesla_read_acquisition_fixture"; then
    echo "Tesla read acquisition contract mutation was accepted: $mutation" >&2
    exit 1
  fi
done

for leak in \
  'https://example.invalid/control' \
  '/Users/example/installation-capture' \
  '192.0.2.1' \
  'gateway.example.internal:1502' \
  "$synthetic_digest"; do
  cp "$tesla_read_acquisition_document" "$tesla_read_acquisition_fixture"
  printf '\n%s\n' "$leak" >> "$tesla_read_acquisition_fixture"
  if "$repo_root/scripts/check_docs.sh" --check-tesla-read-acquisition "$tesla_read_acquisition_fixture"; then
    echo "Tesla read acquisition publication leak was accepted: $leak" >&2
    exit 1
  fi
done

huawei_qualification_document="$repo_root/protocols/huawei/qualification-readiness-v1.md"
huawei_qualification_fixture="$fixture_root/huawei-qualification-readiness-v1.md"

"$repo_root/scripts/check_docs.sh" --check-huawei-qualification-readiness "$huawei_qualification_document"
for mutation in \
  's/No class is `HARDWARE_TEST_READY`./SmartLogger is `HARDWARE_TEST_READY`./' \
  's/produces no SmartLogger/produces a SmartLogger/' \
  's/No comparison crosses branches./R025 is newer than R024./' \
  's/The card stays blocked until its evidence is closed\./The card resumes automatically./' \
  's/selects no class/selects the first class/' \
  's/any failed class stays/any failed class selects/' \
  's/zero automatic requests/one automatic request/' \
  's/"declared_from": "consulted_documents"/"declared_from": "observation"/' \
  's/they are never emitted as numeric zero/they are emitted as numeric zero/'; do
  sed "$mutation" "$huawei_qualification_document" > "$huawei_qualification_fixture"
  if "$repo_root/scripts/check_docs.sh" --check-huawei-qualification-readiness "$huawei_qualification_fixture"; then
    echo "Huawei qualification readiness mutation was accepted: $mutation" >&2
    exit 1
  fi
done
fronius_qualification_document="$repo_root/protocols/fronius/qualification-readiness-v1.md"
fronius_qualification_fixture="$fixture_root/fronius-qualification-readiness-v1.md"

"$repo_root/scripts/check_docs.sh" --check-fronius-qualification-readiness "$fronius_qualification_document"
for mutation in \
  's/set is exactly `\[40000\]`/set is broad/' \
  's/maximum chain is 512/maximum chain is unbounded/' \
  's/64 model occurrences/unlimited model occurrences/' \
  's/retain the opaque occurrence, raw words, order, and source spans/discard the opaque occurrence/' \
  's/remain incomplete and produce no qualification observation/pad the missing chunk and produce a qualification observation/' \
  's/manufacturer `Fronius`/manufacturer `Other`/' \
  's/model `Symo GEN24 10.0`/model `Other`/' \
  's/regardless of the reported firmware/only on the recorded firmware/' \
  's/retain the raw value; reject the required monitoring capability/convert the sentinel to zero and admit the capability/' \
  's/it is not a promotion or publication decision./it is a promotion and publication decision./' \
  's/Documented support is declared from the SunSpec Common model identity./Documented support stays an observation./' \
  's/recorded as `tested_on_hardware` and conditions nothing/recorded as a condition of admission/' \
  's/eligible for semantic mapping/ineligible for semantic mapping/'; do
  sed "$mutation" "$fronius_qualification_document" > "$fronius_qualification_fixture"
  if cmp -s "$fronius_qualification_document" "$fronius_qualification_fixture"; then
    echo "Fronius qualification readiness mutation did not change the document: $mutation" >&2
    exit 1
  fi
  if "$repo_root/scripts/check_docs.sh" --check-fronius-qualification-readiness "$fronius_qualification_fixture"; then
    echo "Fronius qualification readiness mutation was accepted: $mutation" >&2
    exit 1
  fi
done

cp "$source_document" "$fixture_document"
"$repo_root/scripts/check_docs.sh" --check-sdongle-admission "$fixture_document"
python3 "$repo_root/scripts/check_vendor_contract.py" "$repo_root/scripts/vendor_contract_rules.json" \
  sdongle_page "architecture/sdongle-qualification-disposition-v1.md=$fixture_document"

tesla_document="$repo_root/protocols/tesla/tedapi-specification.md"
tesla_rs485_document="$repo_root/protocols/tesla/rs485-site-controller-protocol.md"
tesla_legacy_document="$repo_root/protocols/tesla/legacy-wall-connector-rs485.md"
tesla_gen3_document="$repo_root/protocols/tesla/gen3-hsc-rtu.md"
tesla_landing_document="$repo_root/protocols/tesla/tedapi.md"
tesla_fixture="$fixture_root/tesla-mutation.md"

expect_tesla_rule_failure() {
  local kind="$1"
  shift
  if "$repo_root/scripts/check_docs.sh" "$@" 2> "$fixture_root/tesla-rule-kind.stderr"; then
    echo "Tesla $kind rule accepted a violating page" >&2
    exit 1
  fi
  if ! grep -Fq " $kind " "$fixture_root/tesla-rule-kind.stderr"; then
    echo "Tesla $kind rule did not report the violation" >&2
    cat "$fixture_root/tesla-rule-kind.stderr" >&2
    exit 1
  fi
}

mutate_tesla_page() {
  local document="$1" mutation="$2"
  sed "$mutation" "$document" > "$tesla_fixture"
  if cmp -s "$document" "$tesla_fixture"; then
    echo "Tesla mutation did not change the document: $mutation" >&2
    exit 1
  fi
}

"$repo_root/scripts/check_docs.sh" --check-tesla-generation-contracts "$tesla_legacy_document" "$tesla_gen3_document"
for mutation in \
  's/A legacy command byte `FC` is not a Modbus function code./A legacy command byte `FC` is a Modbus function code./' \
  's/FC100, FC101, and FC102 are not part of this contract./FC100, FC101, and FC102 are part of this contract./' \
  's/without claiming a firmware build/with a universal firmware build/'; do
  mutate_tesla_page "$tesla_legacy_document" "$mutation"
  expect_tesla_rule_failure statement --check-tesla-generation-contracts "$tesla_fixture" "$tesla_gen3_document"
done

# The driver read floor and setter admission are checked separately.
for mutation in \
  's/can qualify a numeric build at or/can only qualify the exact build at or/' \
  's/above `24.44.3`, or the identified MID 25.2.2 build/above `26.34.0`, or the identified MID 25.2.2 build/' \
  's/nothing is sent/an unqualified request is sent/' \
  's/explicit operator confirmation at action time/cached permission at action time/'; do
  mutate_tesla_page "$tesla_gen3_document" "$mutation"
  expect_tesla_rule_failure statement --check-tesla-generation-contracts "$tesla_legacy_document" "$tesla_fixture"
  "$repo_root/scripts/check_docs.sh" --check-tesla-gen3-evse-current-limit-contract "$tesla_fixture"
done
cp "$tesla_gen3_document" "$tesla_fixture"
printf '\nMinimum version 24.28.3 qualifies this profile.\n' >> "$tesla_fixture"
expect_tesla_rule_failure forbidden --check-tesla-generation-contracts "$tesla_legacy_document" "$tesla_fixture"

"$repo_root/scripts/check_docs.sh" --check-tesla-legacy-evse-current-contract "$tesla_legacy_document"
mutate_tesla_page "$tesla_legacy_document" 's/ `0x08` remains unknown and unmapped\.//'
printf '\n`0x08` remains unknown and unmapped.\n' >> "$tesla_fixture"
expect_tesla_rule_failure statement --check-tesla-legacy-evse-current-contract "$tesla_fixture"

"$repo_root/scripts/check_docs.sh" --check-tesla-gen3-evse-current-limit-contract "$tesla_gen3_document"
for mutation in \
  's/id="exact-24443-body-and-evidence-contract"/id="current-limit"/' \
  's/zero timeout removes the provisional/zero timeout keeps the provisional/' \
  's/and every later/and every listed/' \
  's/Only a matching t27 to t28$/The set reply of t25 to t26/' \
  's/stored maximum current write is not a$/stored maximum current write is a/' \
  's/encodings and duplicate documented singular members while retaining unknown/encodings but accepts duplicate documented singular members while retaining unknown/' \
  's/A readback alone does not establish/A readback alone establishes/'; do
  mutate_tesla_page "$tesla_gen3_document" "$mutation"
  expect_tesla_rule_failure statement --check-tesla-gen3-evse-current-limit-contract "$tesla_fixture"
done

"$repo_root/scripts/check_docs.sh" --check-tesla-gen3-evse-current-limit-mcp-projection "$tesla_gen3_document"
for mutation in \
  's/A read-only projection reports/A setter projection reports/' \
  's/only already-injected records for `wc3_24_44_3`/all Gen3 versions/' \
  's/`READ_ONLY`/`MUTATE`/' \
  's/`outbound_allowed` as `false`/`outbound_allowed` as `true`/' \
  's/constructs no request/constructs a request/' \
  's/Persistent and provisional limits remain distinct\./Persistent and provisional limits may be combined./' \
  's/Its optional persistent object/Its required persistent object/' \
  's/Its optional/Its required/' \
  's/all four bounded payloads/only the terminal payload/' \
  's/available only when that complete correlated sequence is retained/available even when no correlated sequence is retained/' \
  's/Each object is validated independently\./Each object is validated collectively./' \
  's/a complete qualified sibling remains available/a complete qualified sibling is lost/' \
  's/the projection returns no projected data/the projection returns successful projected data/' \
  's/does not define a setter/defines a setter/' \
  's/must not infer a watt limit/may infer a watt limit/' \
  's/not make zero timeout interoperable/make zero timeout interoperable/' \
  's/interpret function-101 or function-102 payloads/interpret all private functions/'; do
  mutate_tesla_page "$tesla_gen3_document" "$mutation"
  expect_tesla_rule_failure statement --check-tesla-gen3-evse-current-limit-mcp-projection "$tesla_fixture"
done

"$repo_root/scripts/check_docs.sh" --check-tesla-rs485-specification "$tesla_rs485_document"
for mutation in \
  '/^| 7 | Probing |/s/tenth failure/first failure/' \
  '/^| 10 | Routed |/s/Drop it; send no reply/Drop it and stop the port/' \
  '/^| 12 | Any |/s/also after a successful one/only before a successful one/' \
  '/^| Change of a condition |/s/An unchanged state triggers nothing/An unchanged state restarts the exchange/' \
  '/^| 105 | Not supported |/s/| Supported | Supported |/| Not supported | Not supported |/' \
  '/^| Fields of the status record |/s/20 (fields 1 to 20)/Opaque/g' \
  '/^| Field numbers and names |/s/Section 7.3/Opaque/g'; do
  mutate_tesla_page "$tesla_rs485_document" "$mutation"
  expect_tesla_rule_failure row --check-tesla-rs485-specification "$tesla_fixture"
done

"$repo_root/scripts/check_docs.sh" --check-tesla-tedapi-contract "$tesla_document"
mutate_tesla_page "$tesla_document" 's/^## 3\. Access control$/## 3. Overview/'
expect_tesla_rule_failure heading --check-tesla-tedapi-contract "$tesla_fixture"
for mutation in \
  '/^| Authentication type evaluated |/s/yes | yes | no/yes | yes | yes/' \
  '/^| Family\/tag | Request |/s/Service access point/Other/' \
  '/^- \*\*Request\.\*\* No fields\.$/s/No fields/Arbitrary bytes/' \
  's/does not mean that the Wall Connector supports/means that the Wall Connector supports/'; do
  mutate_tesla_page "$tesla_document" "$mutation"
  case "$mutation" in
    '/^|'*) kind=row ;;
    *) kind=statement ;;
  esac
  expect_tesla_rule_failure "$kind" --check-tesla-tedapi-contract "$tesla_fixture"
done

"$repo_root/scripts/check_docs.sh" --check-tesla-gen3-evse-current-limit-wire-evidence "$tesla_document"
for mutation in \
  '/^| P2 |/s/removes the limit/keeps the limit/' \
  '/^| 2 | `configuredCurrentLimitAmps` |/s/`uint32`/`int32`/' \
  '/^| 1 | `maxOutputCurrentAmps` |/s/`int32`/`uint32`/' \
  '/^| 2 | `limitTimeoutS` |/s/0 to 86399/0 to 86400/'; do
  mutate_tesla_page "$tesla_document" "$mutation"
  expect_tesla_rule_failure row --check-tesla-gen3-evse-current-limit-wire-evidence "$tesla_fixture"
done
mutate_tesla_page "$tesla_document" '/^- \*\*Response\.\*\* `WCAPISetProvisionalOperationalParamsResponse`/s/carries tag 25/carries tag 26/'
expect_tesla_rule_failure statement --check-tesla-gen3-evse-current-limit-wire-evidence "$tesla_fixture"

"$repo_root/scripts/check_docs.sh" --check-tesla-tedapi-landing "$tesla_landing_document"
mutate_tesla_page "$tesla_landing_document" 's/which sends the persistent installation settings/which sends the current alone/'
# Change the clause on its own line, preserving the rest of the paragraph.
expect_tesla_rule_failure statement --check-tesla-tedapi-landing "$tesla_fixture"

# Locators, fingerprints, workstation paths and method statements are not protocol text.
for leak in \
  "Synthetic fingerprint: $synthetic_digest" \
  '[example](https://example.invalid/specimen)' \
  '/Users/example/work/specimen' \
  'The message was reconstructed by disassembly.'; do
  cp "$tesla_document" "$tesla_fixture"
  printf '\n%s\n' "$leak" >> "$tesla_fixture"
  expect_tesla_rule_failure forbidden --check-tesla-tedapi-contract "$tesla_fixture"
done

# A changed row still must be rejected by the unchanged read-acquisition contract.
"$repo_root/scripts/check_docs.sh" --check-tesla-read-acquisition "$tesla_read_acquisition_document"
mutate_tesla_page "$tesla_read_acquisition_document" 's/^| WC lifetime statistics | 6 | 3 → 4 |$/| WC lifetime statistics | 6 | 3 → 5 |/'
expect_tesla_rule_failure row --check-tesla-read-acquisition "$tesla_fixture"

"$repo_root/scripts/check_docs.sh" --check-private-function-contract "$private_function_document"
for mutation in \
  's/FC100, FC101, and FC102 may be reused/FC100, FC101, and FC102 are globally reserved/' \
  's/FC0x41 is profile-qualified and is not globally reserved/FC0x41 is globally reserved/' \
  's/FC23 is a standard Modbus function code, not a private-function operation/FC23 is a private-function operation/' \
  's/requires a separately admitted standard-function operation and a typed standard-function codec/requires only a private-function request/' \
  's/A function-code byte never identifies a vendor, vendor profile, or operation/A function-code byte identifies the vendor profile/'; do
  sed "$mutation" "$private_function_document" > "$private_function_fixture"
  if "$repo_root/scripts/check_docs.sh" --check-private-function-contract "$private_function_fixture"; then
    echo "private-function boundary mutation was accepted: $mutation" >&2
    exit 1
  fi
done

for mutation in \
  's/It must not discover endpoints, select a vendor profile, infer a/It may discover endpoints, select a vendor profile, infer a/' \
  's/makes transport available; it does not make any vendor/makes transport available and makes every vendor/' \
  's/a raw external-operation bypass/a raw external-operation entry point/' \
  's/must quarantine and recover before it accepts a successor request/may continue before it accepts a successor request/' \
  's/classifying itself as a failed exchange/classifying itself as a normal operation/'; do
  sed "$mutation" "$private_function_document" > "$private_function_fixture"
  if "$repo_root/scripts/check_docs.sh" --check-private-function-contract "$private_function_fixture"; then
    echo "configured serial boundary mutation was accepted: $mutation" >&2
    exit 1
  fi
done

for mutation in \
  's/admits only FC03 and FC04 requests/admits FC03, FC04, and FC06 requests/' \
  's/Each endpoint instance has a nonzero lifecycle generation, incremented before/Endpoint generation is optional/' \
  's/unfenced generation and has the matching unit, function, valid RTU integrity,/unfenced generation accepts any response/' \
  's/never satisfy a later request/may satisfy a later request/' \
  's/stable configured endpoint label, never a local serial path./local serial path/' \
  's/generation is historical only and/generation is current evidence and/'; do
  sed "$mutation" "$private_function_document" > "$private_function_fixture"
  if "$repo_root/scripts/check_docs.sh" --check-private-function-contract "$private_function_fixture"; then
    echo "production RTU contract mutation was accepted: $mutation" >&2
    exit 1
  fi
done

for mutation in \
  's/Accepted baud rates are 9600, 19200, 38400, 57600, 115200, and 230400; data bits are exactly eight; parity is none, even, or odd; and stop bits are one or two./Any serial format is accepted./' \
  's/The response timeout is greater than zero and no more than 30 seconds./Any finite timeout is accepted./' \
  's/Recovery has one bounded attempt and completes within the response timeout plus t3.5, with an absolute maximum of 60 seconds./Recovery may continue without a bound./' \
  's/An exchange has exactly one send attempt; no retry is admitted by this contract./An exchange may retry indefinitely./' \
  's/FC03 and FC04 permit a zero-based offset from 0 through 65535 and a quantity from 1 through 125 registers./FC03 and FC04 permit any quantity./' \
  's/Admission must calculate offset + quantity without 16-bit wrap and require it to be no greater than 65536; otherwise it is NO_SEND before transmission./Address addition may wrap./' \
  's/Offset 65535 with quantity 1 and offset 65411 with quantity 125 are admitted exact-boundary requests; offset 65535 with quantity 2 is NO_SEND./Offset 65535 with quantity 2 is admitted./' \
  's/The normal response byte-count is exactly two times the requested quantity; its RTU ADU is exactly 5 + (2 × quantity) bytes and never exceeds 255 bytes./Any normal response payload is accepted./' \
  's/A structurally valid, correlated Modbus exception is terminal evidence for its request but does not fence the endpoint generation or require recovery./A structurally valid exception fences the endpoint generation./' \
  's/A malformed, CRC-failed, late, unrelated, or prior-generation exception is a transport fault and enters quarantine./Every malformed exception is accepted./'; do
  sed "$mutation" "$private_function_document" > "$private_function_fixture"
  if "$repo_root/scripts/check_docs.sh" --check-private-function-contract "$private_function_fixture"; then
    echo "bounded RTU contract mutation was accepted: $mutation" >&2
    exit 1
  fi
done

for mutation in \
  's/from 1 through 8, both or/from 1 through 9, both or/' \
  's/It reports `Current=false` once its generation is fenced, recovered, or closed./It reports a receipt-time snapshot./' \
  's/Cancellation observed after a frame is classified `Terminal` still fences the endpoint and returns no responses./Cancellation after a terminal frame returns success./' \
  's/Unit identifiers above 247 are also rejected before transmission./Unit identifiers above 247 are admitted./' \
  's/the policy allows exactly one attempt/the policy permits retries/' \
  's/65–72 or 100–110/1–127/' \
  's/exchange, shared by FC03\/FC04 reads, private-function exchanges, and the activation echo exchange./exchange per path, permitting concurrent reads and private exchanges./' \
  's/Without a classifier, the first good normal frame is terminal./Without a classifier, collect every frame./' \
  's/transport does not bound classifier/transport bounds classifier/' \
  's/without fencing. Every other failure of a started private exchange fences the/with fencing. Every other failure of a started private exchange fences the/' \
  's/including a failing final frame or partial bytes/excluding a failing final frame or partial bytes/' \
  's/order, terminal rule, and read-only classification remain registry-owned./order, terminal rule, and read-only classification are transport defaults./'; do
  sed "$mutation" "$private_function_document" > "$private_function_fixture"
  if "$repo_root/scripts/check_docs.sh" --check-private-function-contract "$private_function_fixture"; then
    echo "private production RTU contract mutation was accepted: $mutation" >&2
    exit 1
  fi
done

for mutation in \
  's/It is not an FC03 read, an FC04 read, or a private-function exchange./It is an FC03 read./' \
  's/The transport holds no vendor token./The transport holds the vendor token./' \
  's/only after an upstream admission approves that echo./without upstream admission./' \
  's/from 1 through 16 with no default/from 0 through 64 by default/' \
  's/A late echo is not sent and is recorded./A late echo is sent and is not recorded./' \
  's/does not wait for a frame-end gap./waits for a frame-end gap./' \
  's/are not a new greeting./are a new greeting./' \
  's/are skipped and kept as bounded evidence./are discarded./' \
  's/A frame addressed to another node is not a token of this exchange./A frame addressed to another node fences the generation./' \
  's/Cancellation while only listening does not fence./Cancellation while only listening fences the generation./' \
  's/The zero configuration is unusable and transmits nothing./The zero configuration transmits the greeting./' \
  's/not wire timing./wire timing./'; do
  sed "$mutation" "$private_function_document" > "$private_function_fixture"
  if "$repo_root/scripts/check_docs.sh" --check-private-function-contract "$private_function_fixture"; then
    echo "activation echo exchange mutation was accepted: $mutation" >&2
    exit 1
  fi
done

"$repo_root/scripts/check_docs.sh" --check-sunspec-v1-model-families-contract "$sunspec_v1_families_document"
for mutation in \
  's/29 exact decoder tuples/30 exact decoder tuples/' \
  's/length 65 is a compatibility tuple/length 65 is a current product tuple/' \
  's/Models 101, 102, and 103/Models 101, 102, and 104/' \
  's/Models 111, 112, and 113 use IEEE FLOAT values/Models 111, 112, and 113 use integer values/' \
  's/Models 123 and 124 are the SemReg setters/Models 123 and 124 are observed state only/' \
  's/identifiers or lengths remain opaque blocks/identifiers or lengths are decoded best-effort/' \
  's/Documented support is declared from the public standard/Documented support is withheld from the public standard/'; do
  sed "$mutation" "$sunspec_v1_families_document" > "$sunspec_v1_families_fixture"
  if "$repo_root/scripts/check_docs.sh" --check-sunspec-v1-model-families-contract "$sunspec_v1_families_fixture"; then
    echo "SunSpec V1 model-families mutation was accepted: $mutation" >&2
    exit 1
  fi
done

for contradiction in \
  'sunspec.models.candidate.v2' \
  'The V2 registry admits this chain.'; do
  cp "$sunspec_v1_families_document" "$sunspec_v1_families_fixture"
  printf '\n%s\n' "$contradiction" >> "$sunspec_v1_families_fixture"
  if "$repo_root/scripts/check_docs.sh" --check-sunspec-v1-model-families-contract "$sunspec_v1_families_fixture"; then
    echo "SunSpec V1 model-families contradiction was accepted: $contradiction" >&2
    exit 1
  fi
done

"$repo_root/scripts/check_docs.sh" --check-sunspec-nested-layout-contract "$nested_layout_document"
for mutation in \
  's/only by the exact schema revision and model identifier/by model identifier and declared length/' \
  's/A declared length never selects a template and is never an expanded-layout cache key/A declared length selects the expanded-layout cache/' \
  's/after every documented count and its declared length validate together/from the declared length alone/' \
  's/must not infer counts/may infer counts/' \
  's/`Crv\[2\]\.MustTrip\.Pt\[5\]\.Hz` is a hierarchical path, not a flattened repeat index/`Crv[2].MustTrip.Pt[5].Hz` is a flattened repeat index/' \
  's/map each decoded point to exact source spans/map each decoded point to one synthetic span/' \
  's/Checked arithmetic applies before every extent, aggregate, fact-count, or/Unchecked arithmetic applies before every extent, aggregate, fact-count, or/' \
  's/Invalid geometry remains raw-only with zero typed facts/Invalid geometry emits partial typed facts/' \
  's/V1 templates, caches, and outputs remain isolated and unchanged/V1 templates and V2 caches are shared/' \
  's/Models 707, 708, and 709 are bounded examples only and do not define Model 710 or any other model/Models 707, 708, and 709 define Model 710/'; do
  sed "$mutation" "$nested_layout_document" > "$nested_layout_fixture"
  if "$repo_root/scripts/check_docs.sh" --check-sunspec-nested-layout-contract "$nested_layout_fixture"; then
    echo "SunSpec nested-layout mutation was accepted: $mutation" >&2
    exit 1
  fi
done

"$repo_root/scripts/check_docs.sh" --check-sunspec-der-trip-lv-template-v2 "$der_trip_lv_template_document"
for mutation in \
  's/occurrence-word offsets 5 and 6/occurrence-word offsets 4 and 5/' \
  's/L = 7 + C\*(4 + 9\*P)/L = 7 + C*(4 + 8*P)/' \
  's/L <= 65534/L <= 65535/' \
  's/Invalid geometry remains raw-only with zero typed facts/Invalid geometry emits partial typed facts/' \
  's/Model 707 registers are in the modbusreg namespace, with no SemReg element/Every field is observed state only and is `NO_SEND`/' \
  's/Model 707/Model 708/' \
  's/Model 707 registers are in the modbusreg namespace, with no SemReg element/Model 708 uses this template/'; do
  sed "$mutation" "$der_trip_lv_template_document" > "$der_trip_lv_template_fixture"
  if "$repo_root/scripts/check_docs.sh" --check-sunspec-der-trip-lv-template-v2 "$der_trip_lv_template_fixture"; then
    echo "SunSpec Model 707 template mutation was accepted: $mutation" >&2
    exit 1
  fi
done

"$repo_root/scripts/check_docs.sh" --check-sunspec-der-trip-lv-typed-fact-projection-v2 "$der_trip_lv_projection_document"
for mutation in \
  's/## Public offline projection API/## Public projection API/' \
  's/snapshot SunSpecChainSnapshot/decoded SunSpecDecodedChain/' \
  's/has no `DecoderKey()`, admission/has a `DecoderKey()`, admission/' \
  's/Only a complete V2 Model 707 `structural_candidate` may produce a projection/Every V2 model may produce a projection/' \
  's/must not accept or derive a projection/may accept or derive a projection/' \
  's/must not recompute structural state/recomputes structural state/' \
  's/produces no projection and zero facts/produces partial facts/' \
  's/does not modify an occurrence, chain snapshot, or qualification-observation JSON/modifies qualification-observation JSON/' \
  's/Repeated Model 707 occurrences produce independent projections/Repeated Model 707 occurrences share one projection/' \
  's/V1, Model 708, and Model 709 produce no projection/V1, Model 708, and Model 709 produce projections/' \
  's/does not change acquisition, queueing, retry, deadline, limit, or terminal behavior/changes retry behavior/' \
  's/sunspec\.der\.v2\.707\.Crv\.MustTrip\.Pt\.V/sunspec.der.v2.707.Crv.Pt.V/' \
  's/Crv\[i\]\.MayTrip\.Pt\[j\]\.V/Crv[i].MustTrip.Pt[j].V/' \
  's/`VNomPct`; a nested `Tms` has unit `Secs`/`V`; a nested `Tms` has unit `s`/' \
  's/`Required=false`/`Required=true`/' \
  's/accept zero and reject `0xffff` as unavailable/accept zero and accept `0xffff`/' \
  's/no substituted symbol/a default symbol/' \
  's/but produces no scaled value/and produces a scaled default/' \
  's/Malformed geometry produces zero typed facts/Malformed geometry produces partial typed facts/' \
  's/Model 707 registers are in the modbusreg namespace, with no SemReg element/Every observation in this contract is `NO_SEND`/'; do
  sed "$mutation" "$der_trip_lv_projection_document" > "$der_trip_lv_projection_fixture"
  if "$repo_root/scripts/check_docs.sh" --check-sunspec-der-trip-lv-typed-fact-projection-v2 "$der_trip_lv_projection_fixture"; then
    echo "SunSpec Model 707 typed-fact projection mutation was accepted: $mutation" >&2
    exit 1
  fi
done

"$repo_root/scripts/check_docs.sh" --check-sunspec-dynamic-structural-selection-v2 "$dynamic_structural_selection_document"
for mutation in \
  's/post-payload observation state/header observation state/' \
  's/It is not `admitted`, has no decoder key/It is `admitted` and has a decoder key/' \
  's/offset 5 and `C` from occurrence-word offset 6/offset 4 and `C` from occurrence-word offset 5/' \
  's/7 + C\*(4 + 9\*P)/7 + C*(4 + 8*P)/' \
  's/does not enumerate Model/uses a Model/' \
  's/complete occurrence remains raw-only/complete occurrence is admitted/' \
  's/A `structural_candidate` does not cause a/A `structural_candidate` causes a/' \
  's/does not terminate a chain/terminates a chain/' \
  's/V1 selection, keys, raw outputs, and behavior remain unchanged/V1 selection shares V2 behavior/' \
  's/do not become candidates/become candidates/' \
  's/Model 707 registers are in the modbusreg namespace, with no SemReg element/This contract creates write authority/'; do
  sed "$mutation" "$dynamic_structural_selection_document" > "$dynamic_structural_selection_fixture"
  if "$repo_root/scripts/check_docs.sh" --check-sunspec-dynamic-structural-selection-v2 "$dynamic_structural_selection_fixture"; then
    echo "SunSpec dynamic structural selection mutation was accepted: $mutation" >&2
    exit 1
  fi
done

"$repo_root/scripts/check_docs.sh" --check-sunspec-v2-contract "$sunspec_v2_document"
"$repo_root/scripts/check_docs.sh" --check-sunspec-v2-licensing "$sunspec_v2_licensing_document"
for mutation in \
  's/| 701 | 153 |/| 701 | 152 |/' \
	's/| 703 | 17 |/| 703 | 18 |/' \
	's/| 707 | `7 + NCrvSet\*(4 + 9\*NPt)` |/| 707 | `8 + NCrvSet*(4 + 9*NPt)` |/' \
	's/| 708 | `7 + NCrvSet\*(4 + 9\*NPt)` |/| 708 | `8 + NCrvSet*(4 + 9*NPt)` |/' \
	's/| 709 | `7 + NCrvSet\*(4 + 12\*NPt)` |/| 709 | `8 + NCrvSet*(4 + 12*NPt)` |/' \
	's/| 715 | 7 |/| 715 | 8 |/' \
	's/| 802 | 62 |/| 802 | 61 |/' \
	's/| 803 | `26 + 32\*NStr` |/| 803 | `26 + 31*NStr` |/' \
	's/| 804 | `46 + 16\*NMod` |/| 804 | `46 + 15*NMod` |/' \
	's/| 805 | 42 |/| 805 | 41 |/' \
	's/| 806 | 1 |/| 806 | 2 |/' \
	's/| 807 | 34 |/| 807 | 33 |/' \
	's/| 808 | 1 |/| 808 | 2 |/' \
	's/| 809 | 1 |/| 809 | 2 |/' \
	's/18 + 25\*NPrt/18 + 24*NPrt/g' \
  's/Model 703 enter-service settings are registers in the modbusreg namespace, with no SemReg element/Model 703 enter-service settings create no operation/' \
	's/Models 704 through 706 and 710 through 712 remain outside this V2 wave and remain opaque/Models 704 through 712 are decoded/' \
	's/`L = 7 + C\*(4 + 9\*P)`/`L = 7 + C*(4 + 8*P)`/' \
	's/`L = 7 + C\*(4 + 12\*P)`/`L = 7 + C*(4 + 11*P)`/' \
	's/absolute model word 6/absolute model word 7/' \
	's/are each 0 through 65534; zero is valid/are each 0 through 65535; zero is invalid/' \
	's/`Crv\[i\]\.MomCess\.Pt\[j\]` are distinct nested paths/`Crv[i].MomCess.Pt[j]` is inferred from MustTrip/' \
	's/must not infer `P` or `C` from/may infer `P` or `C` from/' \
	's/`Crv\[i\]` is `7 + (i-1)\*(4 + 3\*S\*P)`/`Crv[i]` is inferred from trailing words/' \
	's/offsets `+1`, `+2 + S\*P`, and `+3 + 2\*S\*P`/offsets are implementation-defined/' \
	's/For Models 707 and 708, `S` is 3; for Model 709, `S` is 4/Every model uses `S` 3/' \
	's/Models 707, 708, and 709 are registers in the modbusreg namespace, with no SemReg element/Models 707, 708, and 709 are inventory-known raw-only quarantine blocks/' \
	's/Nothing is sent unless the operation is called/Every field in Models 707, 708, and 709, including `Ena`, `AdptCrvReq`, is sent without a call/' \
	's/Model 707 has `V_SF` and `Tms_SF`/Model 707 has `Hz_SF` and `Tms_SF`/' \
	's/Model 708 has the same source-derived point spans as Model 707/Model 708 infers its point spans from Model 707/' \
	's/Model 709 has `Hz_SF` and `Tms_SF`/Model 709 has `V_SF` and `Tms_SF`/' \
	's/Every Model 802 field is observed state only and is `NO_SEND`/Model 802 fields permit sends/' \
	's/Model 801 remains excluded as deprecated/Model 801 is admitted/' \
	's/Models 806 through 809 remain separately bounded flow battery structural leaves/Models 806 through 809 are interchangeable/' \
	's/offset 0\. It is bounded/offset 1. It is bounded/' \
	's/bounded from 0 through 2047/bounded from 0 through 2048/' \
	's/Model 803 does not infer Model 804 child occurrences/Model 803 infers Model 804 child occurrences/' \
	's/offset 1\. It is bounded/offset 0. It is bounded/' \
	's/bounded from 0 through 4093/bounded from 0 through 4094/' \
	's/isolated synthetic offline occurrence/terminal-qualified live chain/' \
	's/fragmented bounded source spans/one unbounded source span/' \
	's/Model 804 does not infer a Model 803 parent/Model 804 infers a Model 803 parent/' \
	's/Neither establishes any inferred relationship to Model 803 or Model 804/Model 805 establishes an inferred relationship/' \
	's/Every Model 805 field is observed state only and is `NO_SEND`/Model 805 fields permit sends/' \
	's/Model 806 has fixed data-register length 1 and no effective repeated group/Model 806 has a repeated group/' \
	's/`BatTBD` remains uninterpreted structural observed state/`BatTBD` is a semantic telemetry value/' \
	's/Model 806 does not infer a relationship to Models 803, 804, 805, or 807 through 809/Model 806 infers a relationship to Model 807/' \
	's/Every Model 806 field is observed state only and is `NO_SEND`/Model 806 fields permit sends/' \
	's/No Model 806 field creates a write method, send authority, operation admission,/Model 806 creates an operation admission,/' \
	's/Model 807 has fixed data-register length 34 and no effective repeated group/Model 807 has a repeated group/' \
	's/`Idx` and `NMod` remain observed structural fields only/`Idx` and `NMod` infer a hierarchy/' \
	's/Model 807 does not infer a relationship to Models 806, 808, or 809/Model 807 infers a relationship to Model 808/' \
	's/Every Model 807 field, including control-adjacent zero-count group names, is observed state only and is `NO_SEND`/Model 807 control-adjacent fields permit sends/' \
	's/No Model 807 field creates a write method, send authority, operation admission,/Model 807 creates an operation admission,/' \
	's/Model 808 has fixed data-register length 1 and no effective repeated group/Model 808 has a repeated group/' \
	's/`ModuleTBD` remains uninterpreted structural observed state/`ModuleTBD` is a semantic telemetry value/' \
	's/The declared stack group has count zero and is not materialized/The stack group is materialized/' \
	's/Model 808 does not infer a relationship to Models 803 through 807 or 809/Model 808 infers a relationship to Model 809/' \
	's/Every Model 808 field, including the zero-count `StackTBD` group name, is observed state only and is `NO_SEND`/Model 808 fields permit sends/' \
	's/No Model 808 field creates a write method, send authority, operation admission,/Model 808 creates an operation admission,/' \
	's/Model 809 has fixed data-register length 1 and no effective repeated group/Model 809 has a repeated group/' \
	's/`StackTBD` remains uninterpreted structural observed state/`StackTBD` is a semantic telemetry value/' \
	's/The declared cell group has count zero and is not materialized/The cell group is materialized/' \
	's/Model 809 does not infer a relationship to Models 803 through 808/Model 809 infers a relationship to Model 808/' \
	's/Every Model 809 field, including the zero-count `CellTBD` group name, is observed state only and is `NO_SEND`/Model 809 fields permit sends/' \
	's/No Model 809 field creates a write method, send authority, operation admission,/Model 809 creates an operation admission,/' \
	's/zero decoded facts/decoded best-effort facts/' \
  's/0 through 2620/0 through 2621/' \
  's/zero is a valid value/zero means not implemented/' \
  's/truncate, or round/round to a float/' \
  's/are data and are not trimmed/are padding and are trimmed/' \
  's/V1 outputs remain unchanged/V1 outputs are revised/' \
  's/The public standard declares the models this page specifies supported/The public standard withholds the models this page specifies/' \
  's/raw-only opaque block/decoded best-effort/' \
  's/all-zero string extent is unavailable/all-zero string extent is empty/'; do
  sed "$mutation" "$sunspec_v2_document" > "$sunspec_v2_fixture"
  if "$repo_root/scripts/check_docs.sh" --check-sunspec-v2-contract "$sunspec_v2_fixture"; then
    echo "SunSpec V2 mutation was accepted: $mutation" >&2
    exit 1
  fi
done

for mutation in \
  's/sunspec\.der\.readonly\.v2/sunspec.der.readonly.v2-candidate/' \
  's/Common 1\/66 plus Models 701\/153/Common 1\/65 plus Models 701\/153/' \
	's/703\/17/703\/18/' \
	's/802\/62/802\/61/' \
	's/803 variable geometry/803 fixed geometry/' \
	's/804 variable geometry/804 fixed geometry/' \
  's/declared from the public standard for the listed models/runtime catalog approved/' \
  's/uses the public Apache-2.0 SunSpec model/ignores the public Apache-2.0 SunSpec model/'; do
  sed "$mutation" "$sunspec_v2_licensing_document" > "$sunspec_v2_licensing_fixture"
  if cmp -s "$sunspec_v2_licensing_document" "$sunspec_v2_licensing_fixture"; then
    echo "SunSpec V2 licensing mutation did not change the document: $mutation" >&2
    exit 1
  fi
  if "$repo_root/scripts/check_docs.sh" --check-sunspec-v2-licensing "$sunspec_v2_licensing_fixture"; then
    echo "SunSpec V2 licensing mutation was accepted: $mutation" >&2
    exit 1
  fi
done

for contradiction in \
  'sunspec.models.candidate.v2' \
  'Common 1/65 is accepted by the V2 decoder.' \
  'The trailing spaces are trimmed.' \
  'Common 1/65 feeds the V2 decoder.'; do
  cp "$sunspec_v2_document" "$sunspec_v2_fixture"
  printf '\n%s\n' "$contradiction" >> "$sunspec_v2_fixture"
  if "$repo_root/scripts/check_docs.sh" --check-sunspec-v2-contract "$sunspec_v2_fixture"; then
    echo "SunSpec V2 contradiction was accepted: $contradiction" >&2
    exit 1
  fi
done

# One passing and one failing case per SunSpec rule kind. The failing run must
# name the rule kind it violated, so an unrelated failure cannot mask a gap.
sunspec_fixture="$fixture_root/sunspec-rule-kind.md"
expect_sunspec_rule_failure() {
  local kind="$1"
  shift
  if "$repo_root/scripts/check_docs.sh" "$@" 2> "$fixture_root/sunspec-rule-kind.stderr"; then
    echo "SunSpec $kind rule accepted a violating page" >&2
    exit 1
  fi
  if ! grep -Fq " $kind " "$fixture_root/sunspec-rule-kind.stderr"; then
    echo "SunSpec $kind rule did not report the violation" >&2
    cat "$fixture_root/sunspec-rule-kind.stderr" >&2
    exit 1
  fi
}

# heading: an added unrelated heading passes; a renamed required heading fails.
cp "$nested_layout_document" "$sunspec_fixture"
printf '\n## Notes\n\nSynthetic note.\n' >> "$sunspec_fixture"
"$repo_root/scripts/check_docs.sh" --check-sunspec-nested-layout-contract "$sunspec_fixture"
sed 's/^## Bounded examples$/## Examples/' "$nested_layout_document" > "$sunspec_fixture"
expect_sunspec_rule_failure heading --check-sunspec-nested-layout-contract "$sunspec_fixture"

# row: an unrelated table elsewhere passes; a model-table row with a changed
# length fails.
cp "$sunspec_v2_document" "$sunspec_fixture"
printf '\n| Term | Meaning |\n| --- | --- |\n| tuple | one model and length |\n' >> "$sunspec_fixture"
"$repo_root/scripts/check_docs.sh" --check-sunspec-v2-contract "$sunspec_fixture"
sed 's/^| 701 | 153 | DER AC measurement |$/| 701 | 154 | DER AC measurement |/' \
  "$sunspec_v2_document" > "$sunspec_fixture"
expect_sunspec_rule_failure row --check-sunspec-v2-contract "$sunspec_fixture"

# statement: a rewrapped statement passes; a statement moved out of its
# section is missing.
sed 's/^occur first and exactly once\. Common Model 1 with declared length 66 is the$/occur first and exactly once. Common Model 1 with declared\
length 66 is the/' "$sunspec_v2_document" > "$sunspec_fixture"
if cmp -s "$sunspec_v2_document" "$sunspec_fixture"; then
  echo 'SunSpec statement rewrap did not change the document' >&2
  exit 1
fi
"$repo_root/scripts/check_docs.sh" --check-sunspec-v2-contract "$sunspec_fixture"
sed 's/^A candidate does not terminate a chain\. Only/Only/' \
  "$dynamic_structural_selection_document" > "$sunspec_fixture"
printf '\nA candidate does not terminate a chain.\n' >> "$sunspec_fixture"
expect_sunspec_rule_failure statement --check-sunspec-dynamic-structural-selection-v2 "$sunspec_fixture"

# statement: rewrapping the catalogue sentence onto its own line passes; a
# sentence that drops the catalogue use fails.
sed 's/^catalogue\. That upstream license applies to$/catalogue.\
That upstream license applies to/' "$sunspec_v2_licensing_document" > "$sunspec_fixture"
if cmp -s "$sunspec_v2_licensing_document" "$sunspec_fixture"; then
  echo 'SunSpec catalogue statement rewrap did not change the document' >&2
  exit 1
fi
"$repo_root/scripts/check_docs.sh" --check-sunspec-v2-licensing "$sunspec_fixture"
sed 's/uses the public Apache-2.0 SunSpec model/ignores the public Apache-2.0 SunSpec model/' "$sunspec_v2_licensing_document" > "$sunspec_fixture"
if cmp -s "$sunspec_v2_licensing_document" "$sunspec_fixture"; then
  echo 'SunSpec catalogue statement mutation did not change the document' >&2
  exit 1
fi
expect_sunspec_rule_failure statement --check-sunspec-v2-licensing "$sunspec_fixture"

# forbidden: a near-miss sentence passes; a Model 708 candidate fails.
cp "$dynamic_structural_selection_document" "$sunspec_fixture"
printf '\nModel 708 is outside this contract. Model 707 alone can be a candidate.\n' >> "$sunspec_fixture"
"$repo_root/scripts/check_docs.sh" --check-sunspec-dynamic-structural-selection-v2 "$sunspec_fixture"
cp "$dynamic_structural_selection_document" "$sunspec_fixture"
printf '\nModel 708 data can form a candidate.\n' >> "$sunspec_fixture"
expect_sunspec_rule_failure forbidden --check-sunspec-dynamic-structural-selection-v2 "$sunspec_fixture"

for leak in \
  'gateway.example.internal:1502' \
  'a:1502' \
  'gateway.internal:modbus' \
  'port 1502' \
  '192.0.2.1' \
  'TCP reachability was established' \
  '0123456789abcdef0123456789abcdef01234567' \
  '0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef'; do
  cp "$source_document" "$fixture_document"
  printf '\n%s\n' "$leak" >> "$fixture_document"
  if "$repo_root/scripts/check_docs.sh" --check-sdongle-admission "$fixture_document"; then
    echo "admission leak was accepted: $leak" >&2
    exit 1
  fi
done

"$repo_root/scripts/check_docs.sh" --check-wit-matrix-contract "$wit_document"
grep -Fq '| `WIT 50-100K-HU-US` | US branch; product context not established | not established by this contract | `UNKNOWN` | `UNKNOWN` | `DECLARED`; `MAP_UNPUBLISHED` |' "$wit_document"
grep -Fq '| `WIT 50-100K-AU-US` | US branch; product context not established | not established by this contract | `UNKNOWN` | `UNKNOWN` | `DECLARED`; `MAP_UNPUBLISHED` |' "$wit_document"

for mutation in \
  '/WIT 4-25K-HU/s/`UNKNOWN`/`V2.01`/' \
  '/WIT 50-100K-AU/s/`DECLARED`/`PROFILE_ADMITTED`/' \
  's/WIT 4-25K-HU/WIT 4-25K-HU2/' \
  's/WIT 50-100K-AU/WIT 50-100K-HU\/AU/' \
  's/DTC `5601`/DTC `5602`/' \
  's/the only WIT tuple/one WIT tuple/' \
  's/does not admit `WIT 50-100K-HU`/also admits `WIT 50-100K-HU`/' \
  's/no qualified firmware gate/a qualified firmware gate/' \
  's/does not apply to a WIT row/applies to a WIT row/' \
  's/The matrix declares reads of its documented rows./VPP reads are permitted./' \
  's/No decoder or fixture is created./A decoder and a fixture are created./' \
  's/produces `INSUFFICIENT_EVIDENCE`, no match, and no send/chooses the first matching profile/'; do
  sed "$mutation" "$wit_document" > "$wit_fixture"
  if "$repo_root/scripts/check_docs.sh" --check-wit-matrix-contract "$wit_fixture"; then
    echo "WIT matrix mutation was accepted: $mutation" >&2
    exit 1
  fi
done

for contradiction in \
  'VPP reads are permitted.' \
  'Growatt Protocol II applies to a WIT family.' \
  '`WIT 4-25K-HU` firmware version is `1.2.3`.'; do
  cp "$wit_document" "$wit_fixture"
  printf '\n%s\n' "$contradiction" >> "$wit_fixture"
  if "$repo_root/scripts/check_docs.sh" --check-wit-matrix-contract "$wit_fixture"; then
    echo "WIT contract contradiction was accepted: $contradiction" >&2
    exit 1
  fi
done

huawei_inverter_battery_document="$repo_root/protocols/huawei/inverter-battery-readonly-v1.md"
huawei_inverter_battery_fixture="$fixture_root/huawei-inverter-battery-readonly-v1.md"

"$repo_root/scripts/check_docs.sh" --check-huawei-inverter-battery-disposition "$huawei_inverter_battery_document"
for mutation in \
  's/Both classes are declared from the consulted documents in this revision\./Both classes have the outcome `PROFILE_ADMITTED` in this revision./' \
  's/the catalogue editions name the covered families/an exact version is pinned/' \
  's/are registered for automatic detection and acquisition/are not registered/' \
  's/A point the source documents as writable gets an operation/A point the source documents as writable stays unread/' \
  's/A hardware test is a recorded level and conditions nothing/A hardware test conditions admission/' \
  's/hardware level recorded separately/hardware level required/' \
  's/software floor from the consulted edition/software floor ignored/' \
  's/do not fall back to SmartLogger, EMMA, S-Dongle, or each other/fall back to SmartLogger when needed/' \
  's/never inferred from another Huawei class/inferred from another Huawei class/' \
  '/^- a pinned vendor document name and version;$/d' \
  '/^- a clean-room sanitized identity fixture;$/d' \
  '/^- a clean-room sanitized monitoring fixture; and$/d' \
  's/^- executable negative overlap against SmartLogger, EMMA, and S-Dongle\.$/- negative overlap review./' \
  's/exact model identity, exact/exact model identity or exact/' \
  's/firmware identity, unit identity, and a pinned register map\./firmware identity, unit identity, or a pinned register map./' \
  's/Not identity: serial number, ESN, writable alias, register readability, a model/Identity: serial number, ESN, writable alias, register readability, a model/' \
  's/string in a SmartLogger or EMMA child inventory/string in a SmartLogger or EMMA child inventory is identity/' \
  's/The default outcome is `INSUFFICIENT_EVIDENCE`\./The default outcome is `PROFILE_ADMITTED`./' \
  's/is `AMBIGUOUS` with no selection and no/is `AMBIGUOUS` with the first selection and no/' \
  's/ordering or priority rule\./ordering rule by priority./' \
  's/^| `multiple_positive_candidates` | `AMBIGUOUS` |/| `multiple_positive_candidates` | `INSUFFICIENT_EVIDENCE` |/' \
  's/^| `exact_identity_with_pinned_register_map` | `DECLARED` |/| `exact_identity_with_pinned_register_map` | `PROFILE_ADMITTED` |/' \
  's/^| `battery_group_absent` | `INSUFFICIENT_EVIDENCE` |/| `battery_group_absent` | `PROFILE_ADMITTED` |/' \
  's/^| `parent_inverter_unidentified` | `INSUFFICIENT_EVIDENCE` |/| `parent_inverter_unidentified` | `AMBIGUOUS` |/' \
  '/^| `firmware_without_model` /d' \
  '/^| `parent_inverter_unidentified` /d' \
  's/does not make either class a candidate of that gateway/makes either class a candidate of that gateway/' \
  's/An absent group yields unknown values, never numeric zero\./An absent group yields numeric zero./' \
  's/read exception on an optional group does not negate an already identified unit/read exception on an optional group negates an already identified unit/' \
  's/and retains last-known-good values/and discards last-known-good values/' \
  's/FC0x41 and FC0x17 are$/FC0x41 and FC0x17 are permitted for/' \
  's/^`NO_SEND` for both classes/`SEND` for both classes/' \
  's/^## Reopen requirements$/## Notes/' \
  '/^| SUN2000 | declared from the consulted documents/d' \
  '/^| LUNA2000 | declared from the consulted documents/d' \
  '/^facts. The table is a decision contract only; it is not executable detection\.$/d' \
  '/^The existence of this page satisfies only the registry/d' \
  '/^requirement. It satisfies none of the four requirements above, and reopening$/d' \
  '/^also requires a revision of this page that replaces the disposition with an$/d' \
  '/^exact applicability contract\.$/d' \
  's/^### LUNA2000 decision rows$/### Battery rows/'; do
  sed "$mutation" "$huawei_inverter_battery_document" > "$huawei_inverter_battery_fixture"
  if "$repo_root/scripts/check_docs.sh" --check-huawei-inverter-battery-disposition "$huawei_inverter_battery_fixture"; then
    echo "Huawei inverter and battery disposition mutation was accepted: $mutation" >&2
    exit 1
  fi
done

for leak in \
  'https://example.invalid/vendor-manual' \
  '/Users/example/private-capture' \
  'sha256-deadbeef01234567' \
  '192.0.2.1' \
  'gateway.example.internal:1502' \
  'register 0x7530' \
  'Register address 30000.' \
  'Registers 30000 through 30015.' \
  'Holding register: 40000' \
  'Input address 32016' \
  'Port 502.' \
  'port: 1502' \
  '0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef' \
  '0123456789abcdef0123456789abcdef01234567'; do
  cp "$huawei_inverter_battery_document" "$huawei_inverter_battery_fixture"
  printf '\n%s\n' "$leak" >> "$huawei_inverter_battery_fixture"
  if "$repo_root/scripts/check_docs.sh" --check-huawei-inverter-battery-disposition "$huawei_inverter_battery_fixture"; then
    echo "Huawei inverter and battery disposition leak was accepted: $leak" >&2
    exit 1
  fi
done

for contradiction in \
  'Registers are inferred from the meter class.' \
  'FC0x41 is permitted.' \
  'An absent group yields zero.'; do
  cp "$huawei_inverter_battery_document" "$huawei_inverter_battery_fixture"
  printf '\n%s\n' "$contradiction" >> "$huawei_inverter_battery_fixture"
  if "$repo_root/scripts/check_docs.sh" --check-huawei-inverter-battery-disposition "$huawei_inverter_battery_fixture"; then
    echo "Huawei inverter and battery disposition contradiction was accepted: $contradiction" >&2
    exit 1
  fi
done

protocol_ii_document="$repo_root/protocols/growatt/protocol-ii-readonly-v1.md"
protocol_ii_fixture="$(mktemp "$fixture_root/protocol-ii.XXXXXXXX")"
for mutation in \
  's/offsets 23 through 27, five words/offsets 23 through 27, four words/' \
  's/## Native identity capability/## Sanitized identity projection/' \
  's/unicast unit,/an inferred unit,/' \
  's/model-build pair, Modbus protocol version, and the five exact FC03 identity/model-build pair, Modbus protocol version, and inferred data/' \
  's/does not define an FC06 or FC16 control operation/defines generic FC16 control/' \
  's/This version enumerates no control operation/This version enables generic control/' ; do
  sed "$mutation" "$protocol_ii_document" > "$protocol_ii_fixture"
  if "$repo_root/scripts/check_docs.sh" --check-growatt-protocol-ii-identity-projection "$protocol_ii_fixture"; then
    echo "Growatt Protocol II projection mutation was accepted: $mutation" >&2
    exit 1
  fi
done
rm -f "$protocol_ii_fixture"

protocol_ii_fc04_fixture="$(mktemp "$fixture_root/protocol-ii.XXXXXXXX")"
"$repo_root/scripts/check_docs.sh" --check-growatt-protocol-ii-fc04-contract "$protocol_ii_document"
for mutation in \
  's/offsets 0 through 58 inclusive (59 words)/offsets 0 through 57 inclusive (58 words)/' \
  's/only 0, 1, 3/only 0, 1, 2, 3/' \
  's/unsigned 32-bit integers, high word first/unsigned 32-bit integers, low word first/' \
  's/this contract invents none/this contract uses 65535 as a sentinel/' \
  's/aggregate PV input power/aggregate DC input power/' \
  's/0.01 Hz/0.1 Hz/' \
  's/0.5 s/1 s/' \
  's/does not currently admit a typed profile/does publicly admit a typed profile/' \
  's/no public successful constructor/a public successful constructor/' \
  's/externally constructible forms fail closed/externally constructible forms admit telemetry/' \
  's/cannot establish real-build qualification/establishes real-build qualification/' \
  's/an owning source must establish/manual revision evidence may establish/' \
  's/fail closed and create no typed telemetry or observer/admit telemetry and create an observer/' \
  's/Modbus exception, missing/Modbus exception, optional/' \
  's/its revision `1.24` is not treated/its revision `1.24` is treated/'; do
  sed "$mutation" "$protocol_ii_document" > "$protocol_ii_fc04_fixture"
  if "$repo_root/scripts/check_docs.sh" --check-growatt-protocol-ii-fc04-contract "$protocol_ii_fc04_fixture"; then
    echo "Growatt Protocol II FC04 contract mutation was accepted: $mutation" >&2
    exit 1
  fi
done
rm -f "$protocol_ii_fc04_fixture"

protocol_ii_matrix="$repo_root/protocols/growatt/protocol-ii-source-profile-matrix-v1.md"
protocol_ii_matrix_fixture="$(mktemp "$fixture_root/protocol-ii.XXXXXXXX")"
"$repo_root/scripts/check_docs.sh" --check-growatt-protocol-ii-source-matrix "$protocol_ii_matrix"
for mutation in \
  's/growatt-rtu-v1\.24/growatt-rtu-v1.25/' \
  's/`\([0-9a-f]\)\([0-9a-f]\{63\}\)`/`\2\1`/' \
  's/NO_ADMISSIBLE_PROFILE/ADMISSIBLE_PROFILE/' \
  's/there is no exact device-type, model-build, and/there is one exact device-type, model-build, and/' \
  's/every otherwise unlisted offset 59-124/every remaining offset 59-124/' \
  's/| per-PV voltage | unknown/| per-PV voltage | implemented/' \
  's/| FC06, FC16, and every other control operation | unsupported/| FC06, FC16, and every other control operation | implemented/' \
  's/selected-tuple applicability and signedness, and bounded acquisition\/decoder tests/selected-tuple applicability and bounded acquisition\/decoder tests/' \
  's/signedness and invalid handling, selected-tuple applicability/selected-tuple applicability/' \
  's/selected-tuple applicability, units\/composition, and bounded acquisition\/decoder tests/selected-tuple applicability and bounded acquisition\/decoder tests/' \
  's/selected-tuple applicability, enum\/bitfield\/sentinel handling, and bounded acquisition\/decoder tests/selected-tuple applicability and bounded acquisition\/decoder tests/' \
  's/an exact overlay contract with selected-tuple applicability/an exact overlay contract/' \
  's/bounded acquisition\/decoder tests for each offset/bounded acquisition\/decoder tests/'; do
  sed "$mutation" "$protocol_ii_matrix" > "$protocol_ii_matrix_fixture"
  if "$repo_root/scripts/check_docs.sh" --check-growatt-protocol-ii-source-matrix "$protocol_ii_matrix_fixture"; then
    echo "Growatt Protocol II source matrix mutation was accepted: $mutation" >&2
    exit 1
  fi
done
rm -f "$protocol_ii_matrix_fixture"

"$repo_root/scripts/check_docs.sh" --check-bms-contract "$bms_document"

for mutation in \
  's/1xSxxP ESS/any Growatt battery/' \
  's/Rev2\.01/Rev2.xx/' \
  's/V2\.0/V2.1/' \
  's/revision `2\.02`/revision `2.03`/' \
  's/Unit 0 is broadcast and is always `NO_SEND`/Unit 0 is unicast and is always permitted/' \
  's/function is FC03/function is FC10/' \
  's/offset 0x0001, quantity 7/offset 0x0001, quantity 9/' \
  's/offset 0x000D, quantity 29/offset 0x000D, quantity 30/' \
  's/offset 0x0070, quantity 1/offset 0x0070, quantity 2/' \
  's/offset 0x0071, quantity 16/offset 0x0071, quantity 17/' \
  's/offset 0x0081, quantity 16/offset 0x0081, quantity 17/' \
  's/offset 0x0100, quantity 12/offset 0x0100, quantity 13/' \
  's/offset 0x010D, quantity 2/offset 0x010D, quantity 3/' \
  's/Only the typed extension words listed below are decoded/Every extension word is decoded telemetry/' \
  's/are not read/are read when needed/' \
  's/FC10 Preset Multiple Registers/FC10 Read Multiple Registers/' \
  's/W or WR require an exact operation contract that names function, address,/W or WR require operator approval/' \
  's/A bounded decoder is permitted only/A bounded decoder is permitted without/' \
  's/No bounded decoder creates catalog registration/Bounded decoder creates catalog registration/' \
  's/synthetic identity assembled from the document is not a substitute/synthetic identity assembled from the document is sufficient/'; do
  sed "$mutation" "$bms_document" > "$bms_fixture"
  if "$repo_root/scripts/check_docs.sh" --check-bms-contract "$bms_fixture"; then
    echo "BMS contract mutation was accepted: $mutation" >&2
    exit 1
  fi
done

for mutation in \
  's/0x0071 through 0x0080 and 0x0081 through/0x0071 through 0x0081 and 0x0081 through/' \
  's/0x0090. They are fixed bounds/0x0091. They are fixed bounds/' \
  's/not an example from which another group, block,/an example from which another group, block,/' \
  's/bits 8 through 13 are the reported Battery ID/bits 7 through 13 are the reported Battery ID/' \
  's/15 are reserved/15 select the unit/' \
  's/Neither value is a Modbus unit identifier, an address/Each value is a Modbus unit identifier, an address/' \
  's/native, revision-scoped balance-state word/generic balance-state word/' \
  's/Bits 0 through 15 retain the documented per-cell off\/on states/Bits 0 through 15 select cell-control states/' \
  's/Offset 0x010C is excluded from every admitted slice/Offset 0x010C is included in an admitted slice/' \
  's/no selector, scan, broadcast, handshake, write, or read-modify-write operation/all selectors, scans, broadcasts, handshakes, and writes are permitted/' \
  's/Missing, contradictory, malformed, or reserved-bit-invalid identity evidence/Missing identity evidence is accepted/' \
  's/no repeated diagnostic facts and no diagnostic/repeated diagnostic facts and a diagnostic/' \
  's/does not erase qualified base status telemetry/erases qualified base status telemetry/'; do
  sed "$mutation" "$bms_document" > "$bms_fixture"
  if "$repo_root/scripts/check_docs.sh" --check-bms-contract "$bms_fixture"; then
    echo "BMS multi-group safety mutation was accepted: $mutation" >&2
    exit 1
  fi
done

awk '
  /^- offset 0x0081, quantity 16,/ {
    print "- offset 0x0091, quantity 16, for an inferred third cell-voltage word block;"
  }
  { print }
' "$bms_document" > "$bms_fixture"
if "$repo_root/scripts/check_docs.sh" --check-bms-contract "$bms_fixture"; then
  echo 'BMS inferred third cell block was accepted' >&2
  exit 1
fi

for mutation in \
  's/does not automatically apply the contract/automatically applies the contract/' \
  's/revision-declared tuple remains required/revision-declared tuple is optional/' \
  's/is ambiguous and produces no match/is ranked and selects the first match/' \
  's/no partial/partial/'; do
  sed "$mutation" "$bms_document" > "$bms_fixture"
  if "$repo_root/scripts/check_docs.sh" --check-bms-contract "$bms_fixture"; then
    echo "BMS admission mutation was accepted: $mutation" >&2
    exit 1
  fi
done

awk '
  /^- offset 0x010D, quantity 2,/ {
    print "- offset 0x0200, quantity 1, for an unqualified extra slice;"
  }
  { print }
' "$bms_document" > "$bms_fixture"
if "$repo_root/scripts/check_docs.sh" --check-bms-contract "$bms_fixture"; then
  echo 'BMS additive FC03 slice was accepted' >&2
  exit 1
fi

for leak in \
  'gateway.example.internal:1502' \
  '192.0.2.1' \
  'port 1502' \
  '0123456789abcdef0123456789abcdef01234567' \
  '0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef'; do
  cp "$bms_document" "$bms_fixture"
  printf '\n%s\n' "$leak" >> "$bms_fixture"
  if "$repo_root/scripts/check_docs.sh" --check-bms-contract "$bms_fixture"; then
    echo "BMS private material was accepted: $leak" >&2
    exit 1
  fi
done

cp "$x2_document" "$x2_fixture"
"$repo_root/scripts/check_docs.sh" --check-x2-publication "$x2_fixture"

for leak in \
  'https://example.invalid/vendor-manual' \
  '/Users/example/private-capture' \
  'sha256-deadbeef01234567' \
  'gateway.example.internal:1502' \
  '192.0.2.1' \
  'port 1502' \
  '0123456789abcdef0123456789abcdef01234567' \
  '0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef'; do
  cp "$x2_document" "$x2_fixture"
  printf '\n%s\n' "$leak" >> "$x2_fixture"
  if "$repo_root/scripts/check_docs.sh" --check-x2-publication "$x2_fixture"; then
    echo "X2 protocol leak was accepted: $leak" >&2
    exit 1
  fi
done

"$repo_root/scripts/check_docs.sh" --check-x2-contract "$x2_document"

test -f "$repo_root/protocols/outback/axs-port-sunspec-readonly-v1.md"
test -f "$repo_root/protocols/outback/axs-port-source-profile-matrix-v1.md"

outback_document="$repo_root/protocols/outback/axs-port-sunspec-readonly-v1.md"
outback_matrix="$repo_root/protocols/outback/axs-port-source-profile-matrix-v1.md"
outback_fixture="$fixture_root/outback-axs.md"
outback_matrix_fixture="$fixture_root/outback-axs-matrix.md"
"$repo_root/scripts/check_docs.sh" --check-outback-axs-contract "$outback_document"

for mutation in \
  's/finite selector is therefore `NO_GO`/finite selector is qualified/' \
  's/owner manual revision C declares `64110\/282`/owner manual revision C declares `64110\/281`/' \
  's/64111 remains opaque\./64111 is typed./' \
  's/Every write or control operation remains `NO_SEND` until an operation-specific/Every write or control operation is enabled/' \
  's/immutable request and response bytes/mutable request and response bytes/' \
  's/unresolved source conflict produces `NO_GO` and no partial typed output\./unresolved source conflict produces a match./'; do
  sed "$mutation" "$outback_document" > "$outback_fixture"
  if "$repo_root/scripts/check_docs.sh" --check-outback-axs-contract "$outback_fixture"; then
    echo "OutBack AXS contract mutation was accepted: $mutation" >&2
    exit 1
  fi
done

for mutation in \
  's/2b770dadd723c2288f3cbd73ec93807cbaf4611fe3a27653dd256572ac155b88/aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa/' \
  's/explicit conflict `64110\/282` versus `64110\/420`/one resolved layout/' \
  's/no function, address, quantity, response bound, timeout or retry is inferred\./function and address may be inferred./' \
  's/| 64111 values | `MISSING_EVIDENCE` |/| 64111 values | specified |/' \
  's/Every write, control, configuration, password, network and firmware-update path/Some write path/'; do
  sed "$mutation" "$outback_matrix" > "$outback_matrix_fixture"
  if OUTBACK_AXS_MATRIX="$outback_matrix_fixture" "$repo_root/scripts/check_docs.sh" --check-outback-axs-contract "$outback_document"; then
    echo "OutBack AXS matrix mutation was accepted: $mutation" >&2
    exit 1
  fi
done

for mutation in \
  's/downstream Modbus RTU unit address/downstream default Modbus RTU unit address/' \
  's/Protocol Identifier must be 0x0000/Protocol Identifier may be nonzero/' \
  's/Length must equal one/Length may differ by one/' \
  's/Unit Identifiers 1 through 247/Unit Identifiers 1 through 246/' \
  's/Unit Identifier 0 is RTU broadcast/Unit Identifier 0 is downstream unicast/' \
  's/scan unit addresses/scan a bounded unit range/' \
  's/without changing its function code/after changing its function code/' \
  's/or payload\./or transformed payload./' \
  's/FC03 holding-register reads/FC06 holding-register writes/' \
  's/FC04 input-register reads/FC06 holding-register writes/' \
  's/no semantic registry profile of its own/a semantic registry profile of its own/'; do
  sed "$mutation" "$x2_document" > "$x2_fixture"
  if "$repo_root/scripts/check_docs.sh" --check-x2-contract "$x2_fixture"; then
    echo "X2 contract mutation was accepted: $mutation" >&2
    exit 1
  fi
done

# One passing and one failing case per Growatt rule kind. The failing run must
# name the rule kind it violated, so an unrelated failure cannot mask a gap.
growatt_fixture="$fixture_root/growatt-rule-kind.md"
expect_growatt_rule_failure() {
  local kind="$1"
  shift
  if "$repo_root/scripts/check_docs.sh" "$@" 2> "$fixture_root/growatt-rule-kind.stderr"; then
    echo "Growatt $kind rule accepted a violating page" >&2
    exit 1
  fi
  if ! grep -Fq " $kind " "$fixture_root/growatt-rule-kind.stderr"; then
    echo "Growatt $kind rule did not report the violation" >&2
    cat "$fixture_root/growatt-rule-kind.stderr" >&2
    exit 1
  fi
}

# heading: the exact section heading must stay in place.
"$repo_root/scripts/check_docs.sh" --check-bms-contract "$bms_document"
sed 's/^## Typed read-only fields$/## Typed fields/' "$bms_document" > "$growatt_fixture"
expect_growatt_rule_failure heading --check-bms-contract "$growatt_fixture"

# row: a value-table row with a changed scale is missing.
"$repo_root/scripts/check_docs.sh" --check-growatt-protocol-ii-fc04-contract "$protocol_ii_document"
sed 's/^| 37 | grid frequency | one unsigned word, 0\.01 Hz | hertz |$/| 37 | grid frequency | one unsigned word, 0.1 Hz | hertz |/' \
  "$protocol_ii_document" > "$growatt_fixture"
expect_growatt_rule_failure row --check-growatt-protocol-ii-fc04-contract "$growatt_fixture"

# row pin: the retained source digest no longer matches its commitment.
"$repo_root/scripts/check_docs.sh" --check-growatt-protocol-ii-source-matrix "$protocol_ii_matrix"
sed 's/`\([0-9a-f]\)\([0-9a-f]\{63\}\)`/`\2\1`/' "$protocol_ii_matrix" > "$growatt_fixture"
if cmp -s "$protocol_ii_matrix" "$growatt_fixture"; then
  echo 'Growatt row pin mutation did not change the document' >&2
  exit 1
fi
expect_growatt_rule_failure row --check-growatt-protocol-ii-source-matrix "$growatt_fixture"

# statement: a rewrapped statement passes; a statement moved out of its
# section is missing.
sed 's/^The matrix declares reads of its documented rows\. The document includes$/The matrix declares reads of its documented rows.\
The document includes/' "$wit_document" > "$growatt_fixture"
if cmp -s "$wit_document" "$growatt_fixture"; then
  echo 'Growatt statement rewrap did not change the document' >&2
  exit 1
fi
"$repo_root/scripts/check_docs.sh" --check-wit-matrix-contract "$growatt_fixture"
sed 's/^The VPP tuple has no qualified firmware gate in this contract\. DTC readability,$/DTC readability,/' \
  "$wit_document" > "$growatt_fixture"
printf '\nThe VPP tuple has no qualified firmware gate in this contract.\n' >> "$growatt_fixture"
expect_growatt_rule_failure statement --check-wit-matrix-contract "$growatt_fixture"

# forbidden: an added contradictory admission statement.
cp "$wit_document" "$growatt_fixture"
printf '\nVPP writes are enabled.\n' >> "$growatt_fixture"
expect_growatt_rule_failure forbidden --check-wit-matrix-contract "$growatt_fixture"

# source_locator: a repeated committed locator passes; an added locator
# outside the committed set fails.
bms_page_one=$(grep -Eo '\(https://[^)]+#page=1\)' "$bms_document" | sed -n 1p)
if [[ -z "$bms_page_one" ]]; then
  echo 'Growatt source locator case found no committed locator' >&2
  exit 1
fi
cp "$bms_document" "$growatt_fixture"
printf '\nSee [page 1]%s again.\n' "$bms_page_one" >> "$growatt_fixture"
"$repo_root/scripts/check_docs.sh" --check-bms-contract "$growatt_fixture"
cp "$bms_document" "$growatt_fixture"
printf '\n[synthetic](https://example.invalid/bms)\n' >> "$growatt_fixture"
expect_growatt_rule_failure source_locator --check-bms-contract "$growatt_fixture"

# slice: an offset line without a quantity passes; an added FC03 slice fails.
awk '/^## Offline identity tuple$/ { print; print ""; print "- offset 0x0029 is cell-series count context."; next } { print }' \
  "$bms_document" > "$growatt_fixture"
"$repo_root/scripts/check_docs.sh" --check-bms-contract "$growatt_fixture"
awk '/^- offset 0x010D, quantity 2,/ { print "- offset 0x0200, quantity 1, for an unqualified extra slice;" } { print }' \
  "$bms_document" > "$growatt_fixture"
expect_growatt_rule_failure slice --check-bms-contract "$growatt_fixture"

# matrix_row: an unrelated table elsewhere passes; two family rows swapped fail.
cp "$wit_document" "$growatt_fixture"
printf '\n| Term | Meaning |\n| --- | --- |\n| branch | one family row |\n' >> "$growatt_fixture"
"$repo_root/scripts/check_docs.sh" --check-wit-matrix-contract "$growatt_fixture"
awk '/^\| `WIT 4-25K-HU` / { held = $0; next } { print } held != "" && /^\| `WIT 4-25K-XHU` / { print held; held = "" }' \
  "$wit_document" > "$growatt_fixture"
expect_growatt_rule_failure matrix_row --check-wit-matrix-contract "$growatt_fixture"

# One passing and one failing case per vendor rule kind (Huawei, Fronius,
# private function codes, S-Dongle). The failing run must name the rule kind it
# violated, so an unrelated failure cannot mask a gap.
vendor_fixture="$fixture_root/vendor-rule-kind.md"
expect_vendor_rule_failure() {
  local kind="$1"
  shift
  if "$repo_root/scripts/check_docs.sh" "$@" 2> "$fixture_root/vendor-rule-kind.stderr"; then
    echo "Vendor $kind rule accepted a violating page" >&2
    exit 1
  fi
  if ! grep -q " $kind " "$fixture_root/vendor-rule-kind.stderr"; then
    echo "Vendor $kind rule did not report the violation" >&2
    cat "$fixture_root/vendor-rule-kind.stderr" >&2
    exit 1
  fi
}

# heading: an added unrelated heading passes; a renamed required heading fails.
cp "$huawei_qualification_document" "$vendor_fixture"
printf '\n## Notes\n\nSynthetic note.\n' >> "$vendor_fixture"
"$repo_root/scripts/check_docs.sh" --check-huawei-qualification-readiness "$vendor_fixture"
sed 's/^## Integration and hardware boundary$/## Integration/' "$huawei_qualification_document" > "$vendor_fixture"
expect_vendor_rule_failure heading --check-huawei-qualification-readiness "$vendor_fixture"

# row: an unrelated table elsewhere passes; a replay-matrix row with a changed
# result fails.
cp "$fronius_qualification_document" "$vendor_fixture"
printf '\n| Term | Meaning |\n| --- | --- |\n| chain | one ordered model sequence |\n' >> "$vendor_fixture"
"$repo_root/scripts/check_docs.sh" --check-fronius-qualification-readiness "$vendor_fixture"
sed 's/^| Duplicate known model | retain each occurrence separately; reject the unsupported Fronius wire chain |$/| Duplicate known model | keep the first occurrence; reject the unsupported Fronius wire chain |/' \
  "$fronius_qualification_document" > "$vendor_fixture"
if cmp -s "$fronius_qualification_document" "$vendor_fixture"; then
  echo 'Vendor row mutation did not change the document' >&2
  exit 1
fi
expect_vendor_rule_failure row --check-fronius-qualification-readiness "$vendor_fixture"

# statement: a rewrapped statement passes; a statement moved out of its
# section is missing.
sed 's/^Unit identifiers above 247 are also rejected before transmission\.$/Unit identifiers above 247 are also\
rejected before transmission./' "$private_function_document" > "$vendor_fixture"
if cmp -s "$private_function_document" "$vendor_fixture"; then
  echo 'Vendor statement rewrap did not change the document' >&2
  exit 1
fi
"$repo_root/scripts/check_docs.sh" --check-private-function-contract "$vendor_fixture"
sed 's/^The card stays blocked until its evidence is closed\. Closing/Closing/' "$huawei_qualification_document" > "$vendor_fixture"
printf '\nThe card stays blocked until its evidence is closed.\n' >> "$vendor_fixture"
expect_vendor_rule_failure statement --check-huawei-qualification-readiness "$vendor_fixture"

# forbidden: a near-miss sentence passes; a granted write authority fails.
cp "$fronius_qualification_document" "$vendor_fixture"
printf '\nThe card keeps `write_authority=false`; it never becomes true.\n' >> "$vendor_fixture"
"$repo_root/scripts/check_docs.sh" --check-fronius-qualification-readiness "$vendor_fixture"
cp "$fronius_qualification_document" "$vendor_fixture"
printf '\nA partial positive result is permitted.\n' >> "$vendor_fixture"
expect_vendor_rule_failure forbidden --check-fronius-qualification-readiness "$vendor_fixture"

# decision_rows: a changed reason cell passes; two SUN2000 rows swapped fail.
sed 's/| no winner is chosen by order or priority |$/| no winner is chosen |/' \
  "$huawei_inverter_battery_document" > "$vendor_fixture"
if cmp -s "$huawei_inverter_battery_document" "$vendor_fixture"; then
  echo 'Vendor decision-row reason change did not change the document' >&2
  exit 1
fi
"$repo_root/scripts/check_docs.sh" --check-huawei-inverter-battery-disposition "$vendor_fixture"
awk '/^### SUN2000 decision rows$/ { in_rows = 1 } /^### LUNA2000 decision rows$/ { in_rows = 0 }
  in_rows && /^\| `serial_or_esn_only` / { held = $0; next } { print }
  in_rows && held != "" && /^\| `firmware_without_model` / { print held; held = "" }' \
  "$huawei_inverter_battery_document" > "$vendor_fixture"
expect_vendor_rule_failure decision_rows --check-huawei-inverter-battery-disposition "$vendor_fixture"

# Register write: the page passes, and a retry the page adds fails.
register_write_document="$repo_root/protocols/modbus/register-write-v1.md"
register_write_fixture="$fixture_root/register-write.md"
"$repo_root/scripts/check_docs.sh" --check-modbus-register-write "$register_write_document"
cp "$register_write_document" "$register_write_fixture"
printf '\nThe page retries the write.\n' >> "$register_write_fixture"
if "$repo_root/scripts/check_docs.sh" --check-modbus-register-write "$register_write_fixture"; then
  echo 'Register write retry mutation was accepted' >&2
  exit 1
fi

# SunSpec controls: each behavior fails on its own, with the table headers left in place.
controls_document="$repo_root/protocols/sunspec/controls-v1.md"
controls_fixture="$fixture_root/sunspec-controls.md"
"$repo_root/scripts/check_docs.sh" --check-sunspec-controls "$controls_document"
for mutation in \
  's/The enable-only release writes `WMaxLim_Ena` = 0 only in its own request and re-reads only `WMaxLim_Ena`./The enable-only release writes the percent and re-reads every timing point./' \
  's/A Model 124 storage limit requires no status candidate before any send./A Model 124 storage limit requires a clear status candidate before any send./' \
  's/An unsupported or unencodable duration produces no write even when the rate is encodable./An unencodable duration still writes the rate./' \
  's/A later runtime rejection after the rate is attempted reports partially executed or uncertain and distinguishes the unattempted steps./A later runtime rejection is the same no-send as prevalidation./' \
  's/Cancellation between spans stops later writes./Cancellation between spans continues later writes./' \
  's/Only correlated readbacks of all intended points from the same admitted setting owner, endpoint and generation confirm the whole setting./A readback from another generation confirms the whole setting./' \
  's/For 3,333 W with an 8,000 W applicable rating and scale -1, write raw 416./For 3,333 W with an 8,000 W applicable rating and scale -1, write raw 417./' \
  's/| 123 | `WMaxLimPct_WinTms` | uint16 | none | Secs | RW | own admitted span |/| 123 | `WMaxLimPct_WinTms` | uint16 | none | Secs | RW | sibling span |/' \
  's/| 123 | `WMaxLimPct_RmpTms` | uint16 | none | Secs | RW | own admitted span |/| 123 | `WMaxLimPct_RmpTms` | uint16 | none | Secs | RW | sibling span |/' \
  's/| 123 | `WMaxLimPct_RvrtTms` | uint16 | none | Secs | RW | own admitted span |/| 123 | `WMaxLimPct_RvrtTms` | uint16 | none | Secs | RW | sibling span |/' \
  's/| 124 | `InOutWRte_RvrtTms` | uint16 | none | Secs | RW | own admitted span |/| 124 | `InOutWRte_RvrtTms` | uint16 | none | Secs | RW | sibling span |/'; do
  sed "$mutation" "$controls_document" > "$controls_fixture"
  if cmp -s "$controls_document" "$controls_fixture"; then
    echo "SunSpec controls mutation did not change the document: $mutation" >&2
    exit 1
  fi
  if ! grep -Fq '| SemReg operation | argument (SI) | SunSpec model | points written | conversion | release | readback |' "$controls_fixture"; then
    echo 'SunSpec controls mutation changed the setter header' >&2
    exit 1
  fi
  if ! grep -Fq '| model | point | type | scale factor | unit | access | value range or symbols |' "$controls_fixture"; then
    echo 'SunSpec controls mutation changed the hand-call header' >&2
    exit 1
  fi
  if "$repo_root/scripts/check_docs.sh" --check-sunspec-controls "$controls_fixture"; then
    echo "SunSpec controls mutation was accepted: $mutation" >&2
    exit 1
  fi
done
for point in WMaxLimPct_WinTms WMaxLimPct_RmpTms WMaxLimPct_RvrtTms InOutWRte_RvrtTms; do
  grep -v "| 12[34] | \`${point}\` |" "$controls_document" > "$controls_fixture"
  if "$repo_root/scripts/check_docs.sh" --check-sunspec-controls "$controls_fixture"; then
    echo "SunSpec controls timing row was accepted when removed: $point" >&2
    exit 1
  fi
done

# Grid-code pages: the opening statement and one heading are load-bearing.
sunspec_grid_document="$repo_root/protocols/sunspec/grid-code-settings-v1.md"
sunspec_grid_fixture="$fixture_root/sunspec-grid-code.md"
"$repo_root/scripts/check_docs.sh" --check-sunspec-grid-code-settings "$sunspec_grid_document"
sed 's/These settings have no SemReg element/These settings are SemReg elements/' \
  "$sunspec_grid_document" > "$sunspec_grid_fixture"
if "$repo_root/scripts/check_docs.sh" --check-sunspec-grid-code-settings "$sunspec_grid_fixture"; then
  echo 'SunSpec grid-code SemReg mutation was accepted' >&2
  exit 1
fi
sed 's/^## Model 708$/## Model 710/' "$sunspec_grid_document" > "$sunspec_grid_fixture"
if "$repo_root/scripts/check_docs.sh" --check-sunspec-grid-code-settings "$sunspec_grid_fixture"; then
  echo 'SunSpec grid-code heading mutation was accepted' >&2
  exit 1
fi

huawei_grid_document="$repo_root/protocols/huawei/grid-code-settings-v1.md"
huawei_grid_fixture="$fixture_root/huawei-grid-code.md"
"$repo_root/scripts/check_docs.sh" --check-huawei-grid-code-settings "$huawei_grid_document"
sed 's/These settings have no SemReg element/These settings are SemReg elements/' \
  "$huawei_grid_document" > "$huawei_grid_fixture"
if "$repo_root/scripts/check_docs.sh" --check-huawei-grid-code-settings "$huawei_grid_fixture"; then
  echo 'Huawei grid-code SemReg mutation was accepted' >&2
  exit 1
fi
sed 's/^## L-LEGACY$/## LEGACY/' "$huawei_grid_document" > "$huawei_grid_fixture"
if "$repo_root/scripts/check_docs.sh" --check-huawei-grid-code-settings "$huawei_grid_fixture"; then
  echo 'Huawei grid-code heading mutation was accepted' >&2
  exit 1
fi
sed 's/Source edition:/Catalog name:/' "$huawei_grid_document" > "$huawei_grid_fixture"
if cmp -s "$huawei_grid_document" "$huawei_grid_fixture"; then
  echo 'Huawei grid-code source-edition mutation did not change the document' >&2
  exit 1
fi
if "$repo_root/scripts/check_docs.sh" --check-huawei-grid-code-settings "$huawei_grid_fixture"; then
  echo 'Huawei grid-code source-edition mutation was accepted' >&2
  exit 1
fi

# SUN2000 relations: phase stays gate_rule and the two inverter relays stay native_observation.
huawei_relations_document="$repo_root/protocols/huawei/sun2000-semreg-relations-v1.md"
huawei_relations_fixture="$fixture_root/sun2000-relations.md"
"$repo_root/scripts/check_docs.sh" --check-huawei-sun2000-semreg-relations "$huawei_relations_document"
for mutation in \
  's/| `pv.relation.inverter_phase` | inverter | phase | `gate_rule` |/| `pv.relation.inverter_phase` | inverter | phase | `native_observation` |/' \
  's/| `relation.relays` | inverter | battery | `native_observation` |/| `relation.relays` | inverter | battery | `gate_rule` |/' \
  's/| `relation.relays` | inverter | meter | `native_observation` |/| `relation.relays` | inverter | meter | `configuration` |/'; do
  sed "$mutation" "$huawei_relations_document" > "$huawei_relations_fixture"
  if cmp -s "$huawei_relations_document" "$huawei_relations_fixture"; then
    echo "SUN2000 relation mutation did not change the document: $mutation" >&2
    exit 1
  fi
  if "$repo_root/scripts/check_docs.sh" --check-huawei-sun2000-semreg-relations "$huawei_relations_fixture"; then
    echo "SUN2000 relation mutation was accepted: $mutation" >&2
    exit 1
  fi
done

# Gen3 mapping: each same-epoch and admission sentence fails on its own.
tesla_mapping_document="$repo_root/protocols/tesla/gen3-semreg-mapping-v1.md"
tesla_mapping_fixture="$fixture_root/tesla-gen3-mapping.md"
"$repo_root/scripts/check_docs.sh" --check-tesla-gen3-semreg-mapping "$tesla_mapping_document"
for mutation in \
  's/A numeric set at the configured maximum is still a set, not a release, and 0 A still pauses./A numeric set at the configured maximum is a release and 0 A sends zero./' \
  's/and reject 6.5 A before any read or mutation./and accept 6.5 A before any read or mutation./' \
  's/No bound is read before a set. The station/A bound is read before a set. The station/' \
  's/lifetime, and its status 9, 3 or 13 goes to the caller/lifetime, and its status stays in the driver/' \
  's/it sends the removal form of TEDAPI Specification §7.1.1/it sends the configured current of TEDAPI Specification §7.1.1/' \
  's/no release t25 is sent and no release is confirmed./a release t25 is sent and the release is confirmed./' \
  's/current and sends all four, and the answer/current and sends the current, and the answer/' \
  's/A t28 received 70 s after a 60 s provisional set withholds the current allocation and retains the expiry fact./A t28 received 70 s after a 60 s provisional set keeps the current allocation./' \
  's/A newer t28 with field 2 explicitly zero supersedes an earlier persistent t8 as unknown and retains the raw zero and evidence without publishing a numeric limit./A newer t28 with field 2 explicitly zero publishes the earlier t8 numeric limit./' \
  's/A t28 omitting field 2 supplies no update and the earlier still-current t8 remains the candidate./A t28 omitting field 2 clears the earlier t8 candidate./' \
  's/it is `maxOutputCurrentAmps` of the installation settings in the t5 to t6 reply/it is the configured current of the latest t28 in the t27 to t28 reply/' \
  's/On `24.44.3` the configured current of a release is the configured current of the latest t28/On `24.44.3` the configured current of a release is the maximum of the t5 to t6 reply/' \
  's/`evse.status.supply.disabled` sends the pause./`evse.status.supply.disabled` sends the release./' \
  's/without a current sends the release./without a current sends the pause./' \
  's/At the end time the renewal of the current ends and the driver sends the pause./At the end time the renewal of the current continues./' \
  's/`evse.status.supply` follows the readback, not the request./`evse.status.supply` follows the request./' \
  's/to `evse.ac.total_active_power` on the charger resource, in watts, positive while energy flows into the vehicle./to `evse.ac.total_active_power` on the connector resource, in watts, positive while energy flows out of the vehicle./' \
  's/and an absent value is never published as 0./and an absent value is published as 0./' \
  's/`instantaneousLineCurrent` stays native because the message names no phase./`instantaneousLineCurrent` maps to the first phase./' \
  's/explicit operator confirmation at action time/cached permission at action time/'; do
  sed "$mutation" "$tesla_mapping_document" > "$tesla_mapping_fixture"
  if cmp -s "$tesla_mapping_document" "$tesla_mapping_fixture"; then
    echo "Gen3 mapping mutation did not change the document: $mutation" >&2
    exit 1
  fi
  if "$repo_root/scripts/check_docs.sh" --check-tesla-gen3-semreg-mapping "$tesla_mapping_fixture"; then
    echo "Gen3 mapping mutation was accepted: $mutation" >&2
    exit 1
  fi
done

# Read acquisition: drop the sixth polling row and keep the on-demand sentence.
grep -v '^| Provisional readback | 6 | 27 → 28 |$' "$tesla_read_acquisition_document" > "$tesla_read_acquisition_fixture"
if ! grep -Fq 'even when tag 27 is absent from periodic Operations' "$tesla_read_acquisition_fixture"; then
  echo 'Sixth-entry omission also removed the on-demand sentence' >&2
  exit 1
fi
if ! grep -Fq 'The existing explicit t27 window supplies freshness' "$tesla_read_acquisition_fixture"; then
  echo 'Sixth-entry omission also removed the off-poll window sentence' >&2
  exit 1
fi
if "$repo_root/scripts/check_docs.sh" --check-tesla-read-acquisition "$tesla_read_acquisition_fixture"; then
  echo 'Read acquisition accepted a polling set that omits provisional readback' >&2
  exit 1
fi
sed 's/even when tag 27 is absent from periodic Operations/only when tag 27 is present in periodic Operations/' \
  "$tesla_read_acquisition_document" > "$tesla_read_acquisition_fixture"
if ! grep -Fq '| Provisional readback | 6 | 27 → 28 |' "$tesla_read_acquisition_fixture"; then
  echo 'Periodic-t27 mutation removed the sixth polling row' >&2
  exit 1
fi
if ! grep -Fq 'The existing explicit t27 window supplies freshness' "$tesla_read_acquisition_fixture"; then
  echo 'Periodic-t27 mutation removed the off-poll window sentence' >&2
  exit 1
fi
if "$repo_root/scripts/check_docs.sh" --check-tesla-read-acquisition "$tesla_read_acquisition_fixture"; then
  echo 'Read acquisition accepted periodic t27 as required for the on-demand path' >&2
  exit 1
fi

# Protocol II live width: restoring 59 words, or collapsing configured and automatic, fails on each record page.
fc04_pages=(
  'protocols/growatt/protocol-ii-readonly-v1.md'
  'protocols/growatt/protocol-ii-fc04-admission-record-v1.md'
  'architecture/growatt-fc04-record-validation-implementation.md'
)
fc04_fixture="$fixture_root/protocol-ii-fc04-record.md"
expect_fc04_page_failure() {
  local changed="$1"
  local fixture="$2"
  local page args=()
  for page in "${fc04_pages[@]}"; do
    if [[ "$page" == "$changed" ]]; then
      args+=("$page=$fixture")
    else
      args+=("$page=$repo_root/$page")
    fi
  done
  if python3 "$repo_root/scripts/check_growatt_contract.py" \
      "$repo_root/scripts/growatt_contract_rules.json" protocol_ii_fc04 "${args[@]}" \
      2> "$fixture_root/fc04-record.stderr"; then
    echo "Protocol II FC04 mutation was accepted on $changed" >&2
    exit 1
  fi
  if ! grep -Fq ' statement ' "$fixture_root/fc04-record.stderr"; then
    echo "Protocol II FC04 mutation did not report a statement failure on $changed" >&2
    cat "$fixture_root/fc04-record.stderr" >&2
    exit 1
  fi
}
for page in "${fc04_pages[@]}"; do
  sed 's/width_words=250/width_words=59/' "$repo_root/$page" > "$fc04_fixture"
  if cmp -s "$repo_root/$page" "$fc04_fixture"; then
    echo "Protocol II restored-59 mutation did not change $page" >&2
    exit 1
  fi
  if ! grep -Fq 'offsets 0 through 58 inclusive (59 words)' "$repo_root/protocols/growatt/protocol-ii-readonly-v1.md"; then
    echo 'Historical 59-word fixture sentence is missing from the readonly page' >&2
    exit 1
  fi
  expect_fc04_page_failure "$page" "$fc04_fixture"
  sed 's/gives no automatic match/gives an automatic match/' "$repo_root/$page" > "$fc04_fixture"
  if cmp -s "$repo_root/$page" "$fc04_fixture"; then
    echo "Protocol II configured/automatic mutation did not change $page" >&2
    exit 1
  fi
  expect_fc04_page_failure "$page" "$fc04_fixture"
done
