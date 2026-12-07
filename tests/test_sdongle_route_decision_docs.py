from pathlib import Path

import pytest


ROOT = Path(__file__).resolve().parents[1]


@pytest.mark.parametrize(
    "page",
    [
        "sdongle-route-decision-implementation.md",
        "sdongle-offline-provider-cycle.md",
    ],
)
def test_route_planning_uses_observation_firmware_admission(page):
    text = (ROOT / "architecture" / page).read_text(encoding="utf-8")
    prose = " ".join(text.split())
    assert (
        "For S-DongleA-05, S-DongleB-03 and S-DongleB-06, any build at or above "
        "`V200R022C10` that the observation admits can be planned when the "
        "remaining route evidence is complete."
    ) in prose
    assert "documentary tuple" not in prose
    assert "documentary-only" not in prose
