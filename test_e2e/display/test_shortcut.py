"""A held key sinks its listening cap while the focused field still gets the typed character.

Drives the `display/shortcut` fixture. The fixture holds the text field `Note`, a line
`Echo: <text>` that shows the field's text as the framework holds it, and listening caps for
Command, Shift, and K. The lines `Command cap: down|up` and `Shift cap: down|up` read where each
cap is drawn, measured every frame from its glyph, so the leg sees the sink itself.

A user types `abc` into the field, holds Shift, and types `x`: the Shift cap reads down while
the key is held, the field and the echo read `abcX`, and the cap reads up after the release.
The cap's key source never handles a key, so the field gets every key as if no cap listened.

The keys come from inside the browser, not from a physical keyboard, so the leg does not
prove that a person's key press yields the same key. Before the held key, the leg proves the
framework reads typed text (a positive control): a probe character must reach the `Echo`
line and Backspace must take it away, so a field that never heard the framework cannot pass.
"""

from __future__ import annotations

from typing import Any

import pytest

from stratum_e2e.fixtures import open_fixture
from stratum_e2e.locate import NODE_NOT_FOUND
from stratum_e2e.waits import wait_until, wait_until_held
from stratum_e2e.web import snapshot as web_snapshot
from stratum_e2e.web.session import accessibility_snapshot, field_text, settle_frames

FIXTURE_ID = "display/shortcut"
FIELD_LABEL = "Note"
TYPED = "abc"
PROBE = "x"
HELD_TYPED = "X"
HOLD_S = 0.5
ECHO_PREFIX = "Echo:"
SHIFT_PREFIX = "Shift cap:"


def _line(page: Any, prefix: str) -> str | None:
    """Return the text after [prefix] in the fixture line that starts with it, or `None` when absent."""
    for text in web_snapshot.texts(accessibility_snapshot(page)):
        if text.startswith(prefix):
            return text[len(prefix):].strip()
    return None


def _field_settled(page: Any) -> None:
    """Click the field, wait out Flutter's hand-off, and prove the framework reads what is typed now."""
    page.get_by_label(FIELD_LABEL, exact=True).click(timeout=1_000)
    # `settle_frames` is a guess at the hand-off; the probe below is the per-run proof it was long enough.
    settle_frames(page)
    page.keyboard.type(PROBE)
    wait_until(
        lambda: _line(page, ECHO_PREFIX) == TYPED + PROBE,
        f"the framework reads the probe {PROBE!r}: the echo shows {TYPED + PROBE!r}",
        catch=NODE_NOT_FOUND,
    )
    page.keyboard.press("Backspace")
    wait_until(
        lambda: _line(page, ECHO_PREFIX) == TYPED and field_text(page, FIELD_LABEL) == TYPED,
        f"Backspace removes the probe: the echo and the field read {TYPED!r}",
        catch=NODE_NOT_FOUND,
    )


@pytest.mark.web
@pytest.mark.level1
def test_held_shift_sinks_its_cap_while_the_field_gets_the_typed_character(
    driver: Any, platform: str, app_id: str
) -> None:
    page = driver
    open_fixture(page, platform, app_id, FIXTURE_ID)
    page.get_by_label(FIELD_LABEL, exact=True).click(timeout=1_000)
    settle_frames(page)
    page.keyboard.type(TYPED)
    wait_until(
        lambda: _line(page, ECHO_PREFIX) == TYPED and field_text(page, FIELD_LABEL) == TYPED,
        f"the framework reads {TYPED!r}: the echo and the field read it",
        catch=NODE_NOT_FOUND,
    )
    assert _line(page, SHIFT_PREFIX) == "up", "the Shift cap is up before any key is held"
    _field_settled(page)

    page.keyboard.down("Shift")
    try:
        wait_until(
            lambda: _line(page, SHIFT_PREFIX) == "down",
            "holding Shift sinks the Shift cap",
            catch=NODE_NOT_FOUND,
        )
        page.keyboard.press("KeyX")
        wait_until_held(
            lambda: (
                _line(page, SHIFT_PREFIX) == "down"
                and _line(page, ECHO_PREFIX) == TYPED + HELD_TYPED
                and field_text(page, FIELD_LABEL) == TYPED + HELD_TYPED
            ),
            f"with Shift held the cap stays down and the field and the echo read {TYPED + HELD_TYPED!r}",
            hold_s=HOLD_S,
            catch=NODE_NOT_FOUND,
        )
    finally:
        page.keyboard.up("Shift")

    wait_until(
        lambda: _line(page, SHIFT_PREFIX) == "up",
        "releasing Shift brings the Shift cap back up",
        catch=NODE_NOT_FOUND,
    )
    assert field_text(page, FIELD_LABEL) == TYPED + HELD_TYPED
