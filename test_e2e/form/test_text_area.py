"""The browser reads a text area as one multiline text field, Enter adds a line, and Tab leaves it.

Drives the `form/text_area` fixture: the multiline text field `Message` and a line
`Lines: <n>` that counts the lines of its text as the framework holds them. A user clicks the
field, types `one`, presses Enter, and types `two`: the field reads `one` and `two` on two
lines, the line reads `Lines: 2`, and the field is still the focused node, so Enter never left
it or submitted anything. Tab then moves focus out of the field.

Flutter web puts a multiline field's label on a `<textarea>`; a single-line field gets an
`<input>`, so the element's tag is the role the browser hands the platform accessibility API.
The keys come from inside the browser, not from a physical keyboard. Before the first key the
leg proves the framework reads typed text (a positive control): a probe character must reach
the field and Backspace must take it away.
"""

from __future__ import annotations

from typing import Any

import pytest

from stratum_e2e.fixtures import open_fixture
from stratum_e2e.locate import NODE_NOT_FOUND
from stratum_e2e.waits import wait_until
from stratum_e2e.web import snapshot as web_snapshot
from stratum_e2e.web.session import accessibility_snapshot, field_text, focused_name, settle_frames

FIXTURE_ID = "form/text_area"
FIELD_LABEL = "Message"
LINES_PREFIX = "Lines:"
PROBE = "x"
FIRST_LINE = "one"
SECOND_LINE = "two"
_TEXTAREA_SELECTOR = f'textarea[aria-label="{FIELD_LABEL}"]'


def _lines(page: Any) -> str | None:
    """Return the number after `Lines:` on the fixture's count line, or `None` when it is not on the page."""
    for text in web_snapshot.texts(accessibility_snapshot(page)):
        if text.startswith(LINES_PREFIX):
            return text[len(LINES_PREFIX):].strip()
    return None


@pytest.mark.web
@pytest.mark.level1
def test_enter_adds_a_line_to_the_multiline_field_and_tab_leaves_it(
    driver: Any, platform: str, app_id: str
) -> None:
    page = driver
    open_fixture(page, platform, app_id, FIXTURE_ID)

    page.get_by_label(FIELD_LABEL, exact=True).click(timeout=1_000)
    settle_frames(page)
    assert page.locator(_TEXTAREA_SELECTOR).count() == 1, (
        f"the field `{FIELD_LABEL}` is no `<textarea>`, so the browser reads it as a single-line field"
    )

    page.keyboard.type(PROBE)
    wait_until(
        lambda: field_text(page, FIELD_LABEL) == PROBE,
        f"the framework reads the probe {PROBE!r}",
        catch=NODE_NOT_FOUND,
    )
    page.keyboard.press("Backspace")
    wait_until(
        lambda: field_text(page, FIELD_LABEL) == "",
        "Backspace takes the probe away",
        catch=NODE_NOT_FOUND,
    )

    page.keyboard.type(FIRST_LINE)
    page.keyboard.press("Enter")
    page.keyboard.type(SECOND_LINE)
    wait_until(
        lambda: field_text(page, FIELD_LABEL) == f"{FIRST_LINE}\n{SECOND_LINE}" and _lines(page) == "2",
        f"the field holds {FIRST_LINE!r} and {SECOND_LINE!r} on two lines and the count line reads 2",
        catch=NODE_NOT_FOUND,
    )
    assert focused_name(page) == FIELD_LABEL, "Enter moved focus out of the field"

    page.keyboard.press("Tab")
    wait_until(
        lambda: focused_name(page) != FIELD_LABEL,
        "Tab moves focus out of the field",
        catch=NODE_NOT_FOUND,
    )
