"""The browser reads a stepper as one adjustable value that says its unit, and the keys step it.

Drives the `form/stepper` fixture: the stepper that counts `guests` from 1 to 10 in steps of 1 and
starts at 2, and a line `Guests: <n>` that echoes the number the app holds. A user presses Tab, which
lands on the stepper as one stop, and reads its value `2 guests`. The Up key steps it to `3 guests`,
End jumps to `10 guests`, and Home to `1 guests`; the line follows each. A second Tab leaves the
stepper, so its two buttons are no Tab stops.

Flutter web puts an adjustable node on an `<input role="slider">`, and hands the platform
accessibility API its spoken value as `aria-valuetext`; the ARIA snapshot prints only the input's
number, so the leg reads the attribute. The keys come from inside the browser, not from a physical
keyboard.
"""

from __future__ import annotations

from typing import Any

import pytest

from stratum_e2e.fixtures import open_fixture
from stratum_e2e.locate import NODE_NOT_FOUND
from stratum_e2e.waits import wait_until
from stratum_e2e.web import snapshot as web_snapshot
from stratum_e2e.web.session import accessibility_snapshot, settle_frames, slider_value_text

FIXTURE_ID = "form/stepper"
UNIT = "guests"
VALUE_PREFIX = "Guests:"


def _echo(page: Any) -> str | None:
    """Return the number after `Guests:` on the fixture's echo line, or `None` when it is not on the page."""
    for text in web_snapshot.texts(accessibility_snapshot(page)):
        if text.startswith(VALUE_PREFIX):
            return text[len(VALUE_PREFIX):].strip()
    return None


def _wait_for(page: Any, number: int) -> None:
    wait_until(
        lambda: slider_value_text(page) == f"{number} {UNIT}" and _echo(page) == str(number),
        f"the value reads {number} {UNIT} and the echo line reads {number}",
        catch=NODE_NOT_FOUND,
    )


@pytest.mark.web
@pytest.mark.level1
def test_keys_step_the_adjustable_value_and_its_spoken_value_names_the_unit(
    driver: Any, platform: str, app_id: str
) -> None:
    page = driver
    open_fixture(page, platform, app_id, FIXTURE_ID)

    page.keyboard.press("Tab")
    settle_frames(page)
    _wait_for(page, 2)

    page.keyboard.press("ArrowUp")
    _wait_for(page, 3)

    page.keyboard.press("End")
    _wait_for(page, 10)

    page.keyboard.press("Home")
    _wait_for(page, 1)

    page.keyboard.press("Tab")
    settle_frames(page)
    page.keyboard.press("ArrowUp")
    settle_frames(page)
    assert _echo(page) == "1", "a key pressed after Tab left the stepper still stepped it"
