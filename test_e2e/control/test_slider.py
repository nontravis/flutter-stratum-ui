"""One arrow key moves a slider by one step in the browser, and the app hears one change.

Drives the `control/slider` fixture: a slider named `Volume` at 40, on a scale of 0 to 100 in steps of
10, and the line `Volume changes: <n>`, which counts the changes the app heard. The browser has a slider
of its own behind it. When both take a key, the value still reads one step, as each starts from the
value last built, but the app hears two changes. The keys come from inside the browser, not from a
physical keyboard.
"""

from __future__ import annotations

from typing import Any

import pytest

from stratum_e2e.fixtures import open_fixture
from stratum_e2e.locate import by_id, label_of
from stratum_e2e.web.session import SLIDER_INPUT, settle_frames, slider_value_text

FIXTURE_ID = "control/slider"
CHANGES_ID = "control.slider.changes"
CHANGES_PREFIX = "Volume changes:"


@pytest.mark.web
@pytest.mark.level1
def test_one_arrow_key_is_one_step(driver: Any, platform: str, app_id: str) -> None:
    page = driver
    open_fixture(page, platform, app_id, FIXTURE_ID)
    page.locator(SLIDER_INPUT).focus()
    settle_frames(page)
    assert slider_value_text(page) == "40"

    keys = (("ArrowRight", "50"), ("ArrowLeft", "40"), ("ArrowUp", "50"), ("ArrowDown", "40"))
    for presses, (key, value) in enumerate(keys, start=1):
        page.keyboard.press(key)
        settle_frames(page)
        assert slider_value_text(page) == value, key
        assert label_of(by_id(page, platform, CHANGES_ID), platform) == f"{CHANGES_PREFIX} {presses}", key
