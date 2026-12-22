"""The browser reads an inline editable text as a text field, Enter commits an edit, and Esc cancels it.

Drives the `form/inline_editable_text` fixture: the text field `Board name`, which starts as
`Roadmap`, and a line `Name: <text>` that echoes the text the app holds. A user finds focus already
on the field, and presses Enter, which starts editing; the user moves the caret right, types ` 2`, and
presses Enter: the line reads `Name: Roadmap 2`. Focus returns to the field, so Enter starts a second
edit; the user types `x` and presses Escape: the line still
reads `Name: Roadmap 2`, so the edit was cancelled and nothing was committed.

The keys come from inside the browser, not from a physical keyboard. Before each key the leg waits
the frames Flutter web needs to open the field's text connection. The field's name and value before any
edit are an engine gap: Flutter web never writes a semantics text field's value into its input, and the
gap test holds it.
"""

from __future__ import annotations

from typing import Any

import pytest

from stratum_e2e.fixtures import open_fixture
from stratum_e2e.locate import NODE_NOT_FOUND
from stratum_e2e.waits import wait_until
from stratum_e2e.web import snapshot as web_snapshot
from stratum_e2e.web.session import accessibility_snapshot, field_text, settle_frames

FIXTURE_ID = "form/inline_editable_text"
FIELD_LABEL = "Board name"
ECHO_PREFIX = "Name:"
START = "Roadmap"
SUFFIX = " 2"
_INPUT_SELECTOR = f'input[aria-label="{FIELD_LABEL}"]'
GAP_REASON = "Flutter web 3.50 never writes a semantics text field's value into its input (flutter#194548)"
_FOCUS_IN_FIELD_SCRIPT = (
    "(() => { const input = document.querySelector(" + repr(_INPUT_SELECTOR) + ");"
    " const node = input && input.closest('flt-semantics');"
    " return !!node && node.contains(document.activeElement); })()"
)


def _echo(page: Any) -> str | None:
    """Return the text after `Name:` on the fixture's echo line, or `None` when it is not on the page."""
    for text in web_snapshot.texts(accessibility_snapshot(page)):
        if text.startswith(ECHO_PREFIX):
            return text[len(ECHO_PREFIX):].strip()
    return None


def _focus_in_field(page: Any) -> bool:
    """Return whether DOM focus sits on the field's input or on a node inside the field's semantics node."""
    return bool(page.evaluate(_FOCUS_IN_FIELD_SCRIPT))


def _start_editing(page: Any) -> None:
    page.keyboard.press("Enter")
    settle_frames(page)
    page.keyboard.press("ArrowRight")


@pytest.mark.web
@pytest.mark.level1
def test_enter_commits_the_edit_and_escape_cancels_it(
    driver: Any, platform: str, app_id: str
) -> None:
    page = driver
    open_fixture(page, platform, app_id, FIXTURE_ID)
    assert _echo(page) == START

    # The engine focuses the first text field on route load, so no Tab press is needed.
    wait_until(lambda: _focus_in_field(page), "focus is in the field at load", catch=NODE_NOT_FOUND)
    _start_editing(page)
    page.keyboard.type(SUFFIX)
    page.keyboard.press("Enter")
    wait_until(
        lambda: _echo(page) == f"{START}{SUFFIX}",
        f"the echo line reads {START + SUFFIX!r} after Enter",
        catch=NODE_NOT_FOUND,
    )

    _start_editing(page)
    page.keyboard.type("x")
    page.keyboard.press("Escape")
    settle_frames(page)
    assert _echo(page) == f"{START}{SUFFIX}", "Escape committed the edit it should have cancelled"


@pytest.mark.web
@pytest.mark.level1
def test_the_field_reads_its_name_and_value_before_any_edit(
    driver: Any, platform: str, app_id: str
) -> None:
    page = driver
    open_fixture(page, platform, app_id, FIXTURE_ID)
    assert _echo(page) == START
    assert page.locator(_INPUT_SELECTOR).count() == 1, "the field is not one text input"

    # WORKAROUND: Flutter 3.50.1 web leaves a semantics text field's <input> empty until editing starts;
    # remove when the Flutter SDK floor carries flutter PR #195445, where this test fails.
    if field_text(page, FIELD_LABEL) != START:
        pytest.xfail(GAP_REASON)
    pytest.fail("the engine now writes the value; remove this WORKAROUND and assert it directly")
