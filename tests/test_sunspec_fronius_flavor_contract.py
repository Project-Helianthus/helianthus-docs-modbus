from __future__ import annotations

import re
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
CHAIN = ROOT / "architecture/protocol-routing-vendor-sunspec-model-chain-v1.md"
FLAVOR = ROOT / "architecture/protocol-routing-vendor-fronius-observed-flavor-v1.md"
SUNSPEC_README = ROOT / "architecture/protocol-routing-vendor-sunspec-overview.md"
MODBUS_README = ROOT / "architecture/protocol-routing-vendor-modbus-overview.md"

CAPABILITY_ID = "sunspec.inverter.three_phase.monitoring@1.0.0"
FLAVOR_ID = "sunspec.flavor.fronius.gen24.float.observed@1.0.0"
EXPECTED_FACTS = {
    "inverter.ac.current.total|A",
    "inverter.ac.current.phase_a|A",
    "inverter.ac.current.phase_b|A",
    "inverter.ac.current.phase_c|A",
    "inverter.ac.voltage.phase_a|V",
    "inverter.ac.voltage.phase_b|V",
    "inverter.ac.voltage.phase_c|V",
    "inverter.ac.power.active|W",
    "inverter.ac.frequency|Hz",
    "inverter.ac.energy_lifetime|Wh",
    "inverter.temperature.cabinet|C",
    "inverter.operating_state|none",
    "inverter.events.1|none",
    "inverter.events.2|none",
}


def text(path: Path) -> str:
    return path.read_text(encoding="utf-8")


def test_three_phase_monitoring_fact_set_and_source_selection_are_exact() -> None:
    contract = text(CHAIN)
    capability = contract[
        contract.index("## Capability Profile") : contract.index("## Vendor Flavor")
    ]

    assert CAPABILITY_ID in capability
    rows = re.findall(r"\| `([^`]+)` \| `([^`]+)` \|", capability)
    assert len(rows) == 14
    assert {f"{field}|{unit}" for field, unit in rows} == EXPECTED_FACTS
    assert "exactly one qualifying source occurrence" in capability
    assert re.search(r"(?:either )?`103/L50`\s+or `113/L60`", capability)
    assert "duplicate source occurrence" in capability
    assert "both encodings" in capability
    assert "ambiguous" in capability
    assert "unknown required enum symbol" in capability
    assert "unknown required bitfield bits" in capability
    assert "sunspec.phase1@1.0.0" in capability
    assert "must not widen" in capability.lower()


def test_capability_input_reasons_and_normalization_are_closed() -> None:
    contract = text(CHAIN)
    capability = contract[
        contract.index("## Capability Profile") : contract.index("## Vendor Flavor")
    ]
    normalized = " ".join(capability.split())

    for reason in (
        "INVALID_CHAIN",
        "AMBIGUOUS_SOURCE",
        "SOURCE_ABSENT",
        "SOURCE_UNSUPPORTED",
        "INVALID_REQUIRED_FACT",
        "ADMITTED",
    ):
        assert reason in capability

    assert "complete `SunSpecChainSnapshot`" in capability
    assert "exactly one consuming `FFFF/0` terminal" in normalized
    assert "before typed decoding" in normalized
    assert "original cloned typed `SunSpecValue`" in normalized
    grammar = r"0|-?[1-9][0-9]*(?:\.[0-9]*[1-9])?|-?0\.[0-9]*[1-9]"
    assert grammar in capability
    for example in (
        "`(12,-1)` and `(120,-2)` both produce `1.2`",
        "`(-5,0)` produces `-5`",
        "any zero coefficient produces `0`",
        "`1.25` produces `1.25`",
        "positive or negative zero produces `0`",
    ):
        assert example in normalized
    assert "Exponent notation" in normalized
    assert "leading zeroes on a nonzero integer part" in normalized
    assert "redundant trailing fractional zeroes are forbidden" in normalized
    assert "ascending bit order" in normalized
    assert "canonical unit string `none`" in normalized
    assert "zero known-bit mask" in normalized
    assert "only a zero value" in normalized


def test_fronius_read_uses_common_identity_and_supported_wire_chains() -> None:
    page = ROOT / "protocols/fronius/sunspec-float-v1.md"
    document = text(page)
    applicability = " ".join(
        document.split("## Applicability", 1)[1].split("## Read-only result", 1)[0].split()
    )
    assert (
        "Common Model 1 must contain manufacturer `Fronius`, model `Symo GEN24 10.0`."
        in applicability
    )
    assert "regardless of the reported firmware" in applicability
    assert "an admitted standard three-phase monitoring capability" in applicability
    assert "one Model `113/L60` source" in applicability
    assert "sequence with Model 123 omitted" in document
    assert FLAVOR_ID not in document
    assert "1.41.11-1" not in document


def test_fronius_qualification_card_requires_unit_identifier_one() -> None:
    page = ROOT / "protocols/fronius/qualification-readiness-v1.md"
    card = text(page).split("## Qualification card", 1)[1].split("\n## ", 1)[0]
    assert "reads to Unit Identifier 1 beginning at PDU offset 40000." in " ".join(card.split())


def test_flavor_mismatch_outcomes_are_fail_closed_and_indexed() -> None:
    flavor = text(FLAVOR)
    chain = text(CHAIN)
    assert "historical qualification record" in flavor
    for reason in (
        "CAPABILITY_NOT_ADMITTED",
        "COMMON_IDENTITY_MISMATCH",
        "FIRMWARE_MISMATCH",
        "CHAIN_MISMATCH",
        "AMBIGUOUS_SOURCE",
    ):
        assert reason in flavor

    assert "fronius-observed-flavor-v1.md" in text(SUNSPEC_README)
    assert "fronius-observed-flavor-v1.md" in text(MODBUS_README)
    assert "fronius-observed-flavor-v1.md" in chain
    assert "not an active\nFronius flavor" not in chain


def test_fronius_flavor_reason_precedence_and_identity_inputs_are_exact() -> None:
    flavor = text(FLAVOR)
    normalized = " ".join(flavor.split())

    ordered = [
        "a capability `AMBIGUOUS_SOURCE` maps first",
        "every other non-admitted capability maps to",
        "Common manufacturer/model mismatch maps to",
        "version mismatch maps to",
        "ordered-chain mismatch maps to",
        "otherwise the result is",
    ]
    positions = [normalized.index(value) for value in ordered]
    assert positions == sorted(positions)
    assert "exactly Common `Mn`, `Md`, and `Vr`" in normalized
    assert "without trimming, case folding, prefixing" in normalized
    assert "Common `SN`, `Opt`, and `DA`" in normalized
    assert "are not flavor matching inputs" in normalized
    assert "cannot be supplied separately to this evaluator" in normalized


def test_r3_flavor_explicitly_supersedes_only_historical_empty_vendor_logic() -> None:
    evidence = text(ROOT / "docs/platform/fronius-sunspec-evidence-v1.md")
    boundaries = text(ROOT / "docs/platform/modbus-multivendor-boundaries.md")
    normalized = " ".join(evidence.split())

    assert "At M3-03, the terminal conclusion was **`STANDARD_ONLY`**." in normalized
    assert "exact historical M3-03 completion record" in normalized
    assert "not a current inventory of later R3 code" in normalized
    assert "supersede only that historical empty-vendor-logic boundary" in normalized
    assert "Project-Helianthus/helianthus-ebusgateway#807" in normalized
    assert "general detector hypothesis remains forbidden from production use" in normalized
    assert "is not implemented by the R3 flavor evaluator" in normalized
    assert "cannot activate or publish a device" in normalized
    assert "historical terminal M3-03" in boundaries
    assert "only after that capability is admitted from the same verified snapshot" in " ".join(
        boundaries.split()
    )


def test_observed_flavors_are_recorded_levels_and_bound_nothing() -> None:
    sentence = "is a `tested_on_hardware` record of one model and bounds nothing"
    for path in (
        FLAVOR,
        ROOT / "architecture/protocol-routing-vendor-fronius-observed-flavor-v1-1.md",
        ROOT / "architecture/protocol-routing-vendor-fronius-observed-flavor-v1-2.md",
        SUNSPEC_README,
    ):
        assert sentence in " ".join(text(path).split()), path.name
