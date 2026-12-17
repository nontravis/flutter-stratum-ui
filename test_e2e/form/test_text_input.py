"""The browser reads a text input as one single-line text field: Enter submits, Tab skips the clear button, and a hidden value is a password field.

Drives the `form/text_input` fixture: the field `Email address` with a clear button, an acting icon
item `Mail options` before its value and an acting button item `Send` after it, a line
`Submitted: <value>` that shows what Enter sent, a second field `Password` that hides its text, and a
third field `Notes` that wraps its value over three lines (`maxLines` 3) and sends it on Enter into a
line `Notes sent: <value>`.

Flutter web puts a single-line field on an `<input>`, and a field that hides its text on an
`<input type="password">`, so the element's tag and type are the role the browser hands the platform
accessibility API. The keys come from inside the browser, not from a physical keyboard. Before the
first key each leg proves the framework reads typed text (a positive control): a probe character
must reach the field and Backspace must take it away.
"""

from __future__ import annotations

from typing import Any

import pytest

from stratum_e2e.fixtures import open_fixture
from stratum_e2e.locate import NODE_NOT_FOUND
from stratum_e2e.waits import wait_until
from stratum_e2e.web import snapshot as web_snapshot
from stratum_e2e.web.session import accessibility_snapshot, field_text, focused_name, settle_frames

FIXTURE_ID = "form/text_input"
FIELD_LABEL = "Email address"
MASKED_LABEL = "Password"
NOTES_LABEL = "Notes"
NOTES_SENT_PREFIX = "Notes sent:"
NOTES_VALUE = "a note"
LEFT_ITEM_LABEL = "Mail options"
RIGHT_ITEM_LABEL = "Send"
CLEAR_LABEL = f"Clear {FIELD_LABEL}"
SUBMITTED_PREFIX = "Submitted:"
PROBE = "x"
VALUE = "ann@example.com"
_INPUT_SELECTOR = f'input[aria-label="{FIELD_LABEL}"]'
_MASKED_SELECTOR = f'input[aria-label="{MASKED_LABEL}"]'
_NOTES_SELECTOR = f'input[aria-label="{NOTES_LABEL}"]'


def _submitted(page: Any) -> str | None:
    """Return the text after `Submitted:` on the fixture's line, or `None` when it is not on the page."""
    for text in web_snapshot.texts(accessibility_snapshot(page)):
        if text.startswith(SUBMITTED_PREFIX):
            return text[len(SUBMITTED_PREFIX):].split(" Pressed:")[0].strip()
    return None


def _focus_field(page: Any, platform: str, app_id: str) -> None:
    """Open the fixture, click the field, and prove the framework reads typed text."""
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


def _type_value(page: Any) -> None:
    page.keyboard.type(VALUE)
    wait_until(
        lambda: field_text(page, FIELD_LABEL) == VALUE,
        f"the field holds {VALUE!r}",
        catch=NODE_NOT_FOUND,
    )


@pytest.mark.web
@pytest.mark.level1
def test_browser_reads_the_field_as_a_single_line_input(
    driver: Any, platform: str, app_id: str
) -> None:
    page = driver
    _focus_field(page, platform, app_id)
    assert page.locator(_INPUT_SELECTOR).count() == 1, (
        f"the field `{FIELD_LABEL}` is no `<input>`, so the browser reads it as no single-line field"
    )


def _tab_to_the_right_item(page: Any, platform: str, app_id: str) -> None:
    """Type the value so the clear button shows, then Tab from the field to the right item."""
    _focus_field(page, platform, app_id)
    _type_value(page)
    wait_until(
        lambda: page.get_by_role("button", name=CLEAR_LABEL, exact=True).count() == 1,
        "the clear button is on the page while the field holds a value",
        catch=NODE_NOT_FOUND,
    )
    page.keyboard.press("Tab")
    wait_until(
        lambda: focused_name(page) == RIGHT_ITEM_LABEL,
        f"Tab from the field reaches the item `{RIGHT_ITEM_LABEL}`, not the clear button",
        catch=NODE_NOT_FOUND,
    )


def _press_enter_on_value(page: Any, platform: str, app_id: str) -> None:
    """Open the fixture, type the value into the field, and press Enter."""
    _focus_field(page, platform, app_id)
    _type_value(page)
    page.keyboard.press("Enter")


def _press_clear(page: Any, platform: str, app_id: str) -> None:
    """Type the value, press the clear button, and wait for the field to empty."""
    _focus_field(page, platform, app_id)
    _type_value(page)
    page.get_by_role("button", name=CLEAR_LABEL, exact=True).click(timeout=1_000)
    wait_until(
        lambda: field_text(page, FIELD_LABEL) == "",
        "the clear button empties the field",
        catch=NODE_NOT_FOUND,
    )


def _wait_submitted(page: Any) -> None:
    wait_until(
        lambda: _submitted(page) == VALUE,
        f"Enter sends {VALUE!r} to the submit line",
        catch=NODE_NOT_FOUND,
    )


@pytest.mark.web
@pytest.mark.level1
def test_enter_submits_the_value(driver: Any, platform: str, app_id: str) -> None:
    page = driver
    _press_enter_on_value(page, platform, app_id)
    _wait_submitted(page)


@pytest.mark.web
@pytest.mark.level1
def test_enter_keeps_the_value(driver: Any, platform: str, app_id: str) -> None:
    page = driver
    _press_enter_on_value(page, platform, app_id)
    _wait_submitted(page)
    assert field_text(page, FIELD_LABEL) == VALUE, "Enter changed the value"


@pytest.mark.web
@pytest.mark.level1
def test_enter_keeps_the_focus_in_the_field(driver: Any, platform: str, app_id: str) -> None:
    page = driver
    _press_enter_on_value(page, platform, app_id)
    _wait_submitted(page)
    wait_until(
        lambda: focused_name(page) == FIELD_LABEL,
        "focus stays in the field after Enter",
        catch=NODE_NOT_FOUND,
    )


@pytest.mark.web
@pytest.mark.level1
def test_tab_from_the_field_reaches_the_right_item_and_skips_the_clear_button(
    driver: Any, platform: str, app_id: str
) -> None:
    page = driver
    _tab_to_the_right_item(page, platform, app_id)


@pytest.mark.web
@pytest.mark.level1
def test_shift_tab_from_the_right_item_returns_to_the_field(
    driver: Any, platform: str, app_id: str
) -> None:
    page = driver
    _tab_to_the_right_item(page, platform, app_id)
    page.keyboard.press("Shift+Tab")
    wait_until(
        lambda: focused_name(page) == FIELD_LABEL,
        "Shift+Tab from the right item returns to the field",
        catch=NODE_NOT_FOUND,
    )


@pytest.mark.web
@pytest.mark.level1
def test_shift_tab_from_the_field_reaches_the_left_item(
    driver: Any, platform: str, app_id: str
) -> None:
    page = driver
    _focus_field(page, platform, app_id)
    page.keyboard.press("Shift+Tab")
    wait_until(
        lambda: focused_name(page) == LEFT_ITEM_LABEL,
        f"Shift+Tab from the field reaches the item `{LEFT_ITEM_LABEL}`",
        catch=NODE_NOT_FOUND,
    )


@pytest.mark.web
@pytest.mark.level1
def test_clear_button_empties_the_field(
    driver: Any, platform: str, app_id: str
) -> None:
    page = driver
    _press_clear(page, platform, app_id)


@pytest.mark.web
@pytest.mark.level1
def test_clear_button_keeps_focus_in_the_field(
    driver: Any, platform: str, app_id: str
) -> None:
    page = driver
    _press_clear(page, platform, app_id)
    wait_until(
        lambda: focused_name(page) == FIELD_LABEL,
        "focus stays in the field after the clear button",
        catch=NODE_NOT_FOUND,
    )


@pytest.mark.web
@pytest.mark.level1
def test_browser_reads_a_field_that_hides_its_text_as_a_password_input(
    driver: Any, platform: str, app_id: str
) -> None:
    page = driver
    open_fixture(page, platform, app_id, FIXTURE_ID)

    assert page.locator(_MASKED_SELECTOR).count() == 1, (
        f"the field `{MASKED_LABEL}` is no `<input>`, so the browser reads it as no single-line field"
    )
    assert page.locator(_MASKED_SELECTOR).get_attribute("type") == "password", (
        "the browser does not read the hidden field as a password field, so it may read the value out"
    )
    assert page.locator(_INPUT_SELECTOR).get_attribute("type") != "password", (
        "the browser reads the field that shows its text as a password field"
    )


@pytest.mark.web
@pytest.mark.level1
def test_browser_reads_a_field_that_wraps_its_value_as_a_single_line_input(
    driver: Any, platform: str, app_id: str
) -> None:
    page = driver
    open_fixture(page, platform, app_id, FIXTURE_ID)

    assert page.locator(_NOTES_SELECTOR).count() == 1, (
        f"the field `{NOTES_LABEL}` is no `<input>`, so the browser reads it as a multi-line text area"
    )


@pytest.mark.web
@pytest.mark.level1
def test_enter_in_a_field_that_wraps_its_value_sends_it_and_adds_no_line(
    driver: Any, platform: str, app_id: str
) -> None:
    page = driver
    open_fixture(page, platform, app_id, FIXTURE_ID)
    page.get_by_label(NOTES_LABEL, exact=True).click(timeout=1_000)
    settle_frames(page)
    page.keyboard.type(NOTES_VALUE)
    wait_until(
        lambda: field_text(page, NOTES_LABEL) == NOTES_VALUE,
        f"the field holds {NOTES_VALUE!r}",
        catch=NODE_NOT_FOUND,
    )
    page.keyboard.press("Enter")
    wait_until(
        lambda: any(
            text.startswith(NOTES_SENT_PREFIX) and text[len(NOTES_SENT_PREFIX):].strip() == NOTES_VALUE
            for text in web_snapshot.texts(accessibility_snapshot(page))
        ),
        f"Enter sends {NOTES_VALUE!r} to the notes line",
        catch=NODE_NOT_FOUND,
    )
    assert field_text(page, NOTES_LABEL) == NOTES_VALUE, "Enter added a line to the value"
