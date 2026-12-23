"""The browser reads a stepper as one text field holding its number, and the keys step it.

Drives the `form/stepper` fixture: the stepper that counts `guests` from 1 to 10 in steps of 1 and
starts at 2, and a line `Guests: <n>` that echoes the number the app holds. A user presses Tab, which
lands on the stepper as one stop, and reads its number `2` in the focused input. The Up key steps it to
`3`, End jumps to `10`, and Home to `1`; the line follows each. A second Tab leaves the stepper, so its
two buttons are no Tab stops.

Flutter web puts the stepper on one text-field `<input>` that carries the increase and decrease actions;
the engine gives the text-field role precedence over a slider. The leg reads the focused input's number
and the echo line. The unit in the spoken value (`2 guests`) is an engine gap: the engine never writes a
semantics value into the input, and the gap test holds it. The keys come from inside the browser, not
from a physical keyboard.
"""

from __future__ import annotations

from typing import Any

import pytest

from stratum_e2e.fixtures import open_fixture
from stratum_e2e.locate import NODE_NOT_FOUND
from stratum_e2e.waits import wait_until
from stratum_e2e.web import snapshot as web_snapshot
from stratum_e2e.web.session import READ_TIMEOUT_MS, accessibility_snapshot, settle_frames

FIXTURE_ID = "form/stepper"
UNIT = "guests"
VALUE_PREFIX = "Guests:"
_INPUT_SELECTOR = 'flt-semantics input[data-semantics-role="text-field"]'
GAP_REASON = "Flutter web 3.50 never writes a semantics text field's value into its input (flutter#194548)"


def _echo(page: Any) -> str | None:
    """Return the number after `Guests:` on the fixture's echo line, or `None` when it is not on the page."""
    for text in web_snapshot.texts(accessibility_snapshot(page)):
        if text.startswith(VALUE_PREFIX):
            return text[len(VALUE_PREFIX):].strip()
    return None


def _input_value(page: Any) -> str:
    return page.locator(_INPUT_SELECTOR).input_value(timeout=READ_TIMEOUT_MS)


def _input_has_focus(page: Any) -> bool:
    return page.locator(_INPUT_SELECTOR).evaluate("e => e === document.activeElement")


def _wait_for(page: Any, number: int) -> None:
    wait_until(
        lambda: _input_has_focus(page) and _input_value(page) == str(number) and _echo(page) == str(number),
        f"the focused input reads {number} and the echo line reads {number}",
        catch=NODE_NOT_FOUND,
    )


@pytest.mark.web
@pytest.mark.level1
def test_keys_step_the_number_in_its_text_field_and_the_buttons_take_no_tab_stop(
    driver: Any, platform: str, app_id: str
) -> None:
    page = driver
    open_fixture(page, platform, app_id, FIXTURE_ID)
    assert page.locator(_INPUT_SELECTOR).count() == 1, "the stepper is not one text field"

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


@pytest.mark.web
@pytest.mark.level1
def test_the_unfocused_field_reads_its_value_with_the_unit(
    driver: Any, platform: str, app_id: str
) -> None:
    page = driver
    open_fixture(page, platform, app_id, FIXTURE_ID)
    assert page.locator(_INPUT_SELECTOR).count() == 1, "the stepper is not one text field"
    assert _echo(page) == "2", "the fixture no longer starts at 2"

    # WORKAROUND: Flutter 3.50.1 web leaves a semantics text field's <input> empty until editing starts;
    # remove when the Flutter SDK floor carries flutter PR #195445, where this test fails.
    if _input_value(page) != f"2 {UNIT}":
        pytest.xfail(GAP_REASON)
    pytest.fail("the engine now writes the value; remove this WORKAROUND and assert it directly")
