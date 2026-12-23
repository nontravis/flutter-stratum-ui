"""A paste by the keys replaces the code the browser's user typed.

Drives the `form/pin_input` fixture: a six-digit code field named `Code` that shows its digits. A
user clicks the field, types `12`, puts `3456` on the clipboard, and presses the paste keys: the
field reads `3456`. A paste of `7` then leaves `7`, where an insert at the caret would keep the
old digits.

A Dart test can only dispatch a made-up paste event; the browser alone turns the keys into a
trusted one. The keys come from inside the browser, not from a physical keyboard. Before the paste
the leg proves the framework reads typed digits (a positive control): six digits must fill the
fixture's line `Completed: <code>`, which only the app writes, since the browser alone puts typed
digits into the field whether or not the framework reads them. Backspace then empties the field.
"""

from __future__ import annotations

from typing import Any

import pytest

from stratum_e2e.fixtures import open_fixture
from stratum_e2e.locate import NODE_NOT_FOUND
from stratum_e2e.waits import wait_until
from stratum_e2e.web import snapshot as web_snapshot
from stratum_e2e.web.session import accessibility_snapshot, field_text, settle_frames

FIXTURE_ID = "form/pin_input"
FIELD_LABEL = "Code, 6-digit code"
COMPLETED_PREFIX = "Completed:"
PROBE = "135790"
TYPED = "12"
PASTED = ("3456", "7")


def _completed(page: Any) -> str | None:
    """Return the code after `Completed:` on the fixture's line, or `None` when it is not on the page."""
    for text in web_snapshot.texts(accessibility_snapshot(page)):
        if text.startswith(COMPLETED_PREFIX):
            return text[len(COMPLETED_PREFIX):].strip()
    return None


def _wait_field(page: Any, expected: str, what: str) -> None:
    wait_until(lambda: field_text(page, FIELD_LABEL) == expected, what, catch=NODE_NOT_FOUND)


@pytest.mark.web
@pytest.mark.level1
def test_a_pasted_code_replaces_the_typed_digits(
    driver: Any, platform: str, app_id: str
) -> None:
    page = driver
    page.context.grant_permissions(["clipboard-read", "clipboard-write"])
    open_fixture(page, platform, app_id, FIXTURE_ID)

    page.get_by_label(FIELD_LABEL, exact=True).click(timeout=1_000)
    settle_frames(page)
    page.keyboard.type(PROBE)
    wait_until(
        lambda: _completed(page) == PROBE,
        f"the framework reads the probe {PROBE!r} and the completion line shows it",
        catch=NODE_NOT_FOUND,
    )
    for _ in PROBE:
        page.keyboard.press("Backspace")
    _wait_field(page, "", "Backspace empties the field")
    page.keyboard.type(TYPED)
    _wait_field(page, TYPED, f"the field holds {TYPED!r}")

    for code in PASTED:
        page.evaluate("(text) => navigator.clipboard.writeText(text)", code)
        page.keyboard.press("ControlOrMeta+V")
        _wait_field(page, code, f"the paste of {code!r} replaces the code")
