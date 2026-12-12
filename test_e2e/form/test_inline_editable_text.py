"""The browser reads an inline editable text as a text field, Enter commits an edit, and Esc cancels it.

Drives the `form/inline_editable_text` fixture: the text field `Board name`, which starts as
`Roadmap`, and a line `Name: <text>` that echoes the text the app holds. Before any edit the leg
reads the field through the browser's accessibility tree: it is named `Board name` and holds
`Roadmap`. A user presses Tab, which lands on the field, and Enter, which starts editing; the user
moves to the end, types ` 2`, and presses Enter: the line reads `Name: Roadmap 2`. Focus returns to
the field, so Enter starts a second edit; the user types `x` and presses Escape: the line still
reads `Name: Roadmap 2`, so the edit was cancelled and nothing was committed.

The keys come from inside the browser, not from a physical keyboard. Before each key the leg waits
the frames Flutter web needs to open the field's text connection. The field's read in view mode
as a text field node, and Tab landing on it, are unverified on a device: this file has not run.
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


def _echo(page: Any) -> str | None:
    """Return the text after `Name:` on the fixture's echo line, or `None` when it is not on the page."""
    for text in web_snapshot.texts(accessibility_snapshot(page)):
        if text.startswith(ECHO_PREFIX):
            return text[len(ECHO_PREFIX):].strip()
    return None


def _start_editing(page: Any) -> None:
    page.keyboard.press("Enter")
    settle_frames(page)
    page.keyboard.press("End")


@pytest.mark.web
@pytest.mark.level1
def test_enter_commits_the_edit_and_escape_cancels_it(
    driver: Any, platform: str, app_id: str
) -> None:
    page = driver
    open_fixture(page, platform, app_id, FIXTURE_ID)
    assert _echo(page) == START
    assert field_text(page, FIELD_LABEL) == START, "the field is not named and valued as a text field"

    page.keyboard.press("Tab")
    settle_frames(page)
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
