"""The browser reads a combobox as one text field that says whether its list is open, and the Down key opens it.

Drives the `form/combobox` fixture: the field `City`, which lists the cities whose name holds the typed
text, and a line `Picked: <city>` that echoes the pick. A user clicks the field, types `be`, and the
list of `Berlin` and `Bern` opens: the field reads as expanded. Esc closes the list: the field reads as
collapsed. The Down key opens it again, and Enter picks the highlighted row: the field reads as collapsed.
Each test is one fact the browser exposes and starts from a fresh page.

Flutter web puts a single-line field on an `<input>`, and exposes whether the list is open as its
`aria-expanded` attribute, which the browser hands the platform accessibility API. No `combobox` role is
set, since the Flutter SDK in use has none, so the leg asserts the text field and its expanded state, never a
role. The keys come from inside the browser, not from a physical keyboard. Before the first key the leg proves
the framework reads typed text (a positive control): a probe character must reach the field and Backspace
must take it away.
"""

from __future__ import annotations

from typing import Any

import pytest

from stratum_e2e.fixtures import open_fixture
from stratum_e2e.locate import NODE_NOT_FOUND
from stratum_e2e.waits import wait_until
from stratum_e2e.web import snapshot as web_snapshot
from stratum_e2e.web.session import accessibility_snapshot, field_text, focused_name, settle_frames

FIXTURE_ID = "form/combobox"
FIELD_LABEL = "City"
PICKED_PREFIX = "Picked:"
PROBE = "x"
TYPED = "be"
FIRST_MATCH = "Berlin"
_INPUT_SELECTOR = f'input[aria-label="{FIELD_LABEL}"]'


def _picked(page: Any) -> str | None:
    """Return the text after `Picked:` on the fixture's echo line, or `None` when it is not on the page."""
    for text in web_snapshot.texts(accessibility_snapshot(page)):
        if text.startswith(PICKED_PREFIX):
            return text[len(PICKED_PREFIX):].strip()
    return None


def _expanded(page: Any) -> str | None:
    """Return the field's `aria-expanded` value, `"true"` while its list is open."""
    return page.locator(_INPUT_SELECTOR).get_attribute("aria-expanded")


def _focus_field(page: Any, platform: str, app_id: str) -> None:
    """Open the fixture, focus the field, and prove the framework reads typed text (positive control)."""
    open_fixture(page, platform, app_id, FIXTURE_ID)
    page.get_by_label(FIELD_LABEL, exact=True).click(timeout=1_000)
    settle_frames(page)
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


def _type_and_close_list(page: Any) -> None:
    """Type the text, wait for the list to open, then close it with Esc."""
    page.keyboard.type(TYPED)
    wait_until(lambda: _expanded(page) == "true", "the list opens", catch=NODE_NOT_FOUND)
    page.keyboard.press("Escape")
    wait_until(lambda: _expanded(page) == "false", "Esc closes the list", catch=NODE_NOT_FOUND)


@pytest.mark.web
@pytest.mark.level1
def test_the_field_is_one_single_line_input(driver: Any, platform: str, app_id: str) -> None:
    page = driver
    open_fixture(page, platform, app_id, FIXTURE_ID)

    page.get_by_label(FIELD_LABEL, exact=True).click(timeout=1_000)
    settle_frames(page)
    assert page.locator(_INPUT_SELECTOR).count() == 1, (
        f"the field `{FIELD_LABEL}` is no `<input>`, so the browser reads it as no single-line field"
    )


@pytest.mark.web
@pytest.mark.level1
def test_the_field_reads_as_expanded_once_the_list_of_matches_opens(
    driver: Any, platform: str, app_id: str
) -> None:
    page = driver
    _focus_field(page, platform, app_id)

    page.keyboard.type(TYPED)
    wait_until(
        lambda: _expanded(page) == "true",
        "the field reads as expanded once the list of matches opens",
        catch=NODE_NOT_FOUND,
    )


@pytest.mark.web
@pytest.mark.level1
def test_the_field_reads_as_collapsed_once_esc_closes_the_list(
    driver: Any, platform: str, app_id: str
) -> None:
    page = driver
    _focus_field(page, platform, app_id)
    page.keyboard.type(TYPED)
    wait_until(lambda: _expanded(page) == "true", "the list opens", catch=NODE_NOT_FOUND)

    page.keyboard.press("Escape")
    wait_until(
        lambda: _expanded(page) == "false",
        "Esc closes the list and the field reads as collapsed",
        catch=NODE_NOT_FOUND,
    )


@pytest.mark.web
@pytest.mark.level1
def test_the_down_key_opens_the_list_again_and_focus_stays_in_the_field(
    driver: Any, platform: str, app_id: str
) -> None:
    page = driver
    _focus_field(page, platform, app_id)
    _type_and_close_list(page)

    page.keyboard.press("ArrowDown")
    wait_until(
        lambda: _expanded(page) == "true",
        "the Down key opens the list again",
        catch=NODE_NOT_FOUND,
    )
    assert focused_name(page) == FIELD_LABEL, "the Down key moved focus out of the field"


@pytest.mark.web
@pytest.mark.level1
def test_the_field_reads_as_collapsed_after_enter_picks_a_row(
    driver: Any, platform: str, app_id: str
) -> None:
    page = driver
    _focus_field(page, platform, app_id)
    _type_and_close_list(page)
    page.keyboard.press("ArrowDown")
    wait_until(lambda: _expanded(page) == "true", "the list opens", catch=NODE_NOT_FOUND)

    page.keyboard.press("Enter")
    wait_until(
        lambda: _picked(page) == FIRST_MATCH,
        f"Enter picks {FIRST_MATCH!r}: the echo line reads it",
        catch=NODE_NOT_FOUND,
    )
    assert _expanded(page) == "false", "the list stayed open after the pick"
