"""A hardware Enter sends the message and keeps focus in the field, and Shift with Enter adds a line.

Drives the `control/chat_message_input` fixture: one composer whose field is named `Message Support`, and a
line that echoes the messages the app received, `Sent: 0`, then `Sent: 1 hello`. The leg reads the echo line
by its semantics identifier: the ARIA snapshot joins adjacent text nodes into one line.

Flutter web puts the field on a `<textarea>`, so a key the framework leaves unhandled would add a newline to
it. A user clicks the field, types `hello`, and presses Enter: the app receives `hello`, the field is empty
with no stray newline, and it is still the focused node, so the next message follows at once. A second
message that holds Shift with Enter reads `one` and `two` on two lines and sends nothing. The keys come from
inside the browser, not from a physical keyboard.
"""

from __future__ import annotations

from typing import Any

import pytest

from stratum_e2e.fixtures import open_fixture
from stratum_e2e.locate import NODE_NOT_FOUND, by_id, label_of
from stratum_e2e.waits import wait_until
from stratum_e2e.web.session import field_text, focused_name, settle_frames

FIXTURE_ID = "control/chat_message_input"
FIELD_LABEL = "Message Support"
ECHO_ID = "control.chat_message_input.sent"
ECHO_PREFIX = "Sent:"
FIRST_MESSAGE = "hello"
FIRST_LINE = "one"
SECOND_LINE = "two"


def _echo(page: Any, platform: str) -> str:
    """Return what the echo line reads after `Sent:`."""
    return label_of(by_id(page, platform, ECHO_ID), platform).removeprefix(ECHO_PREFIX).strip()


@pytest.mark.web
@pytest.mark.level1
def test_enter_sends_and_keeps_focus_and_shift_enter_adds_a_line(
    driver: Any, platform: str, app_id: str
) -> None:
    page = driver
    open_fixture(page, platform, app_id, FIXTURE_ID)

    page.get_by_label(FIELD_LABEL, exact=True).click(timeout=1_000)
    settle_frames(page)
    page.keyboard.type(FIRST_MESSAGE)
    wait_until(
        lambda: field_text(page, FIELD_LABEL) == FIRST_MESSAGE,
        f"the field holds {FIRST_MESSAGE!r}",
        catch=NODE_NOT_FOUND,
    )

    page.keyboard.press("Enter")
    wait_until(
        lambda: _echo(page, platform) == f"1 {FIRST_MESSAGE}",
        f"the echo line to read that the app received {FIRST_MESSAGE!r}",
        catch=NODE_NOT_FOUND,
    )
    wait_until(
        lambda: field_text(page, FIELD_LABEL) == "",
        "the field to be empty, with no newline left behind",
        catch=NODE_NOT_FOUND,
    )
    assert focused_name(page) == FIELD_LABEL, "Enter moved focus out of the field"

    page.keyboard.type(FIRST_LINE)
    page.keyboard.press("Shift+Enter")
    page.keyboard.type(SECOND_LINE)
    wait_until(
        lambda: field_text(page, FIELD_LABEL) == f"{FIRST_LINE}\n{SECOND_LINE}",
        f"the field holds {FIRST_LINE!r} and {SECOND_LINE!r} on two lines",
        catch=NODE_NOT_FOUND,
    )
    assert _echo(page, platform) == f"1 {FIRST_MESSAGE}", "Shift with Enter sent a message"
