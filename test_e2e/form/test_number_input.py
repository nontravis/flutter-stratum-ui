"""The browser reads a number input as one numeric text field, the Up key steps it, and typed letters never land.

Drives the `form/number_input` fixture: the field `Quantity`, which takes 0 to 10 in steps of 1 and
starts at 5, and a line `Value: <n>` that echoes the number the app holds. A user clicks the field,
clears it with select-all and Backspace, types `7`, and presses the Up key: the line reads `Value: 7`, then `Value: 8`, and the
field reads `8`. Typing a letter leaves the field at `8`. Tab then moves focus out of the field.

Flutter web puts a single-line field on an `<input>` whose `inputmode` is the keyboard the browser
hands the platform accessibility API and a phone's soft keyboard: `numeric` for a whole number.
The keys come from inside the browser, not from a physical keyboard. Before the first key the leg
proves the framework reads typed text (a positive control): a probe character must reach the field
and Backspace must take it away.
"""

from __future__ import annotations

from typing import Any

import pytest

from stratum_e2e.fixtures import open_fixture
from stratum_e2e.locate import NODE_NOT_FOUND
from stratum_e2e.waits import wait_until
from stratum_e2e.web import snapshot as web_snapshot
from stratum_e2e.web.session import accessibility_snapshot, field_text, focused_name, settle_frames

FIXTURE_ID = "form/number_input"
FIELD_LABEL = "Quantity"
VALUE_PREFIX = "Value:"
PROBE = "3"
_INPUT_SELECTOR = f'input[aria-label="{FIELD_LABEL}"]'


def _echo(page: Any) -> str | None:
    """Return the number after `Value:` on the fixture's echo line, or `None` when it is not on the page."""
    for text in web_snapshot.texts(accessibility_snapshot(page)):
        if text.startswith(VALUE_PREFIX):
            return text[len(VALUE_PREFIX):].strip()
    return None


@pytest.mark.web
@pytest.mark.level1
def test_up_key_steps_the_numeric_field_and_a_typed_letter_never_lands(
    driver: Any, platform: str, app_id: str
) -> None:
    page = driver
    open_fixture(page, platform, app_id, FIXTURE_ID)

    page.get_by_label(FIELD_LABEL, exact=True).click(timeout=1_000)
    settle_frames(page)
    assert page.locator(_INPUT_SELECTOR).count() == 1, (
        f"the field `{FIELD_LABEL}` is no `<input>`, so the browser reads it as no single-line field"
    )
    assert page.locator(_INPUT_SELECTOR).get_attribute("inputmode") == "numeric", (
        "the browser does not offer the numeric keyboard for the field"
    )

    page.keyboard.press("ControlOrMeta+A")
    page.keyboard.press("Backspace")
    wait_until(
        lambda: field_text(page, FIELD_LABEL) == "",
        "Backspace takes the field's number away",
        catch=NODE_NOT_FOUND,
    )
    page.keyboard.type(PROBE)
    wait_until(
        lambda: field_text(page, FIELD_LABEL) == PROBE and _echo(page) == PROBE,
        f"the framework reads the probe {PROBE!r} and the echo line follows",
        catch=NODE_NOT_FOUND,
    )

    page.keyboard.press("Backspace")
    page.keyboard.type("7")
    wait_until(
        lambda: field_text(page, FIELD_LABEL) == "7" and _echo(page) == "7",
        "the field holds 7 and the echo line reads 7",
        catch=NODE_NOT_FOUND,
    )

    page.keyboard.press("ArrowUp")
    wait_until(
        lambda: field_text(page, FIELD_LABEL) == "8" and _echo(page) == "8",
        "the Up key steps the number to 8",
        catch=NODE_NOT_FOUND,
    )
    assert focused_name(page) == FIELD_LABEL, "the Up key moved focus out of the field"

    page.keyboard.type("a")
    settle_frames(page)
    assert field_text(page, FIELD_LABEL) == "8", "a typed letter reached the field"

    page.keyboard.press("Tab")
    wait_until(
        lambda: focused_name(page) != FIELD_LABEL,
        "Tab moves focus out of the field",
        catch=NODE_NOT_FOUND,
    )
