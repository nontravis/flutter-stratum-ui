"""One arrow key moves a slider by one step in the browser.

Drives the `control/slider` fixture: a slider named `Volume` at 40, on a scale of 0 to 100 in steps of
10. The browser has a slider of its own behind it, so a key both of them took would move it by 20. The
keys come from inside the browser, not from a physical keyboard.
"""

from __future__ import annotations

from typing import Any

import pytest

from stratum_e2e.fixtures import open_fixture
from stratum_e2e.web.session import SLIDER_INPUT, settle_frames, slider_value_text

FIXTURE_ID = "control/slider"


@pytest.mark.web
@pytest.mark.level1
def test_one_arrow_key_is_one_step(driver: Any, platform: str, app_id: str) -> None:
    page = driver
    open_fixture(page, platform, app_id, FIXTURE_ID)
    page.locator(SLIDER_INPUT).focus()
    settle_frames(page)
    assert slider_value_text(page) == "40"

    for key, value in (("ArrowRight", "50"), ("ArrowLeft", "40"), ("ArrowUp", "50"), ("ArrowDown", "40")):
        page.keyboard.press(key)
        settle_frames(page)
        assert slider_value_text(page) == value, key
