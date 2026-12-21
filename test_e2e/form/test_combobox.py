"""The browser reads a combobox as one text field that says whether its list is open, and the Down key opens it.

Drives the `form/combobox` fixture: the field `City`, which lists the cities whose name holds the typed
text, and a line `Picked: <city>` that echoes the pick. A user clicks the field, types `be`, and the
list of `Berlin` and `Bern` opens. Esc closes the list. The Down key opens it again, and Enter picks the
highlighted row and closes the list. Each test is one fact the browser exposes and starts from a fresh page.

Flutter web puts a single-line field on an `<input>`. The leg sees the list by its rows: `Bern` shows only as
a row, since the echo line reads `Picked: ...` and the field's node is named `City`. The expanded state on the
input (`aria-expanded`) is an engine gap: the web engine sets it only on nodes built with basics, never on a
text field's input, and the gap test holds it. No `combobox` role is set, since the Flutter SDK in use has
none, so the leg asserts the text field, never a role. The keys come from inside the browser, not from a
physical keyboard. Before the first key the leg proves the framework reads typed text (a positive control): a
probe character must reach the field and Backspace must take it away.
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
SECOND_MATCH = "Bern"
GAP_REASON = (
    "Flutter web 3.50 sets aria-expanded only on nodes built withBasics, never on a text field's input"
)
FOCUS_LOSS_REASON = (
    "Flutter 3.50 web blurs the field when the list closes; fixed upstream by flutter PR #196240"
)
_INPUT_SELECTOR = f'input[aria-label="{FIELD_LABEL}"]'


def _picked(page: Any) -> str | None:
    """Return the text after `Picked:` on the fixture's echo line, or `None` when it is not on the page."""
    for text in web_snapshot.texts(accessibility_snapshot(page)):
        if text.startswith(PICKED_PREFIX):
            return text[len(PICKED_PREFIX):].strip()
    return None


def _list_open(page: Any) -> bool:
    """Return whether the list shows, read by its second row, which shows nowhere else."""
    return SECOND_MATCH in web_snapshot.texts(accessibility_snapshot(page))


def _input_expanded(page: Any) -> str | None:
    """Return the input's `aria-expanded` value, `"true"` while its list is open."""
    return page.locator(_INPUT_SELECTOR).get_attribute("aria-expanded")


_FOCUS_ON_PAGE_BODY_SCRIPT = (
    "(() => !document.activeElement || document.activeElement === document.body)()"
)
_FOCUS_READ_SCRIPT = (
    "(() => { const e = document.activeElement;"
    " return [!e || e === document.body, e ? e.getAttribute('aria-label') : null]; })()"
)


# WORKAROUND: Flutter 3.50.1 web moves the focused field's semantics element with insertBefore when the
# overlay siblings reorder, which blurs it to the page body; remove when the Flutter SDK floor carries
# flutter PR #196240.
def _xfail_when_the_close_blurs_the_field(page: Any) -> None:
    """Call after a list close: `xfail` when focus fell to the page body, else assert the field holds it."""
    settle_frames(page)
    on_body, label = page.evaluate(_FOCUS_READ_SCRIPT)
    if on_body:
        pytest.xfail(FOCUS_LOSS_REASON)
    assert label == FIELD_LABEL, (
        f"focus moved to `{label}` instead of the field `{FIELD_LABEL}` when the list closed"
    )


# WORKAROUND: the focus loss above can land after the setup check and swallow the typed text;
# remove when the Flutter SDK floor carries flutter PR #196240.
def _wait_for_the_list_to_open(page: Any, what: str) -> None:
    """Wait for the list to open; `xfail` when it never does and focus sits on the page body."""
    try:
        wait_until(lambda: _list_open(page), what, catch=NODE_NOT_FOUND)
    except AssertionError as error:
        if page.evaluate(_FOCUS_ON_PAGE_BODY_SCRIPT):
            pytest.xfail(FOCUS_LOSS_REASON)
        raise AssertionError(f"{error}; focus is on `{focused_name(page)}`") from error


def _focus_field(page: Any, platform: str, app_id: str) -> None:
    """Open the fixture, focus the field, and prove the framework reads typed text (positive control)."""
    open_fixture(page, platform, app_id, FIXTURE_ID)
    page.get_by_label(FIELD_LABEL, exact=True).click(timeout=1_000)
    settle_frames(page)
    assert focused_name(page) == FIELD_LABEL, (
        f"the click left focus on `{focused_name(page)}` instead of the field `{FIELD_LABEL}`"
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
    # The Backspace closes the list the probe opened, so it can hit the known focus loss too.
    _xfail_when_the_close_blurs_the_field(page)


def _type_and_close_list(page: Any) -> None:
    """Type the text, wait for the list to open, then close it with Esc."""
    page.keyboard.type(TYPED)
    _wait_for_the_list_to_open(page, "the list opens")
    page.keyboard.press("Escape")
    wait_until(lambda: not _list_open(page), "Esc closes the list", catch=NODE_NOT_FOUND)
    _xfail_when_the_close_blurs_the_field(page)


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
def test_typing_opens_the_list_of_matches_and_focus_stays_in_the_field(
    driver: Any, platform: str, app_id: str
) -> None:
    page = driver
    _focus_field(page, platform, app_id)

    page.keyboard.type(TYPED)
    _wait_for_the_list_to_open(page, "typing opens the list of matches")
    assert focused_name(page) == FIELD_LABEL, "opening the list moved focus out of the field"


@pytest.mark.web
@pytest.mark.level1
def test_esc_closes_the_list_and_focus_stays_in_the_field(
    driver: Any, platform: str, app_id: str
) -> None:
    page = driver
    _focus_field(page, platform, app_id)
    page.keyboard.type(TYPED)
    _wait_for_the_list_to_open(page, "the list opens")

    page.keyboard.press("Escape")
    wait_until(lambda: not _list_open(page), "Esc closes the list", catch=NODE_NOT_FOUND)
    _xfail_when_the_close_blurs_the_field(page)


@pytest.mark.web
@pytest.mark.level1
def test_the_down_key_opens_the_list_again_and_focus_stays_in_the_field(
    driver: Any, platform: str, app_id: str
) -> None:
    page = driver
    _focus_field(page, platform, app_id)
    _type_and_close_list(page)

    page.keyboard.press("ArrowDown")
    _wait_for_the_list_to_open(page, "the Down key opens the list again")
    assert focused_name(page) == FIELD_LABEL, "the Down key moved focus out of the field"


@pytest.mark.web
@pytest.mark.level1
def test_enter_picks_the_highlighted_row_and_closes_the_list(
    driver: Any, platform: str, app_id: str
) -> None:
    page = driver
    _focus_field(page, platform, app_id)
    _type_and_close_list(page)
    page.keyboard.press("ArrowDown")
    _wait_for_the_list_to_open(page, "the list opens")

    page.keyboard.press("Enter")
    wait_until(
        lambda: _picked(page) == FIRST_MATCH,
        f"Enter picks {FIRST_MATCH!r}: the echo line reads it",
        catch=NODE_NOT_FOUND,
    )
    wait_until(lambda: not _list_open(page), "the list closes after the pick", catch=NODE_NOT_FOUND)


@pytest.mark.web
@pytest.mark.level1
def test_the_field_input_reads_expanded_while_the_list_is_open_and_collapsed_after_esc(
    driver: Any, platform: str, app_id: str
) -> None:
    page = driver
    _focus_field(page, platform, app_id)
    page.keyboard.type(TYPED)
    _wait_for_the_list_to_open(page, "the list opens")
    assert page.locator(_INPUT_SELECTOR).count() == 1, "the field is not one text input"
    expanded_open = _input_expanded(page)

    page.keyboard.press("Escape")
    wait_until(lambda: not _list_open(page), "Esc closes the list", catch=NODE_NOT_FOUND)
    expanded_closed = _input_expanded(page)

    # WORKAROUND: Flutter 3.50.1 web builds a text field's node with no Expandable behavior, so the
    # <input> never carries aria-expanded although the framework sets the flag; remove when the web engine
    # adds it, where this test fails.
    if (expanded_open, expanded_closed) != ("true", "false"):
        pytest.xfail(GAP_REASON)
    pytest.fail("the engine now writes aria-expanded; remove this WORKAROUND and assert it directly")
