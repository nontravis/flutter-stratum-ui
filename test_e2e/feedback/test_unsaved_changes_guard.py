"""Closing the window or the tab with unsaved changes asks first.

Drives the `feedback/unsaved_changes_guard` fixture: the buttons `Mark unsaved` and `Mark saved`,
and a status line reading `Unsaved changes` or `Nothing to save`. The answer to closing a macOS
window, quitting a macOS app, or reloading a browser tab lives outside the app, so only these
legs can prove it; back, Esc, and the alert's reading are widget tests and the alert modal's own
e2e file.

macOS: the red button asks only with the lines in the app's runner, which test_app carries. The
legs click the window buttons and send Command+Q through Mac2, so they take the Mac's focus.

Web: a browser skips its question on a page nobody touched, so each leg clicks in the page first.
The question is the browser's own `beforeunload` dialog; its text is fixed, so only its type and
what it keeps are checked.
"""

from __future__ import annotations

from typing import Any

import pytest
from appium.webdriver.common.appiumby import AppiumBy

from stratum_e2e.fixtures import open_fixture, open_fixture_and_wait
from stratum_e2e.locate import NODE_NOT_FOUND, by_label, click, is_displayed
from stratum_e2e.waits import wait_until, wait_until_held
from stratum_e2e.web import snapshot as web_snapshot
from stratum_e2e.web.session import accessibility_snapshot

FIXTURE_ID = "feedback/unsaved_changes_guard"
MARK_UNSAVED = "Mark unsaved"
MARK_SAVED = "Mark saved"
UNSAVED = "Unsaved changes"
SAVED = "Nothing to save"
ALERT_TITLE = "Leave without saving?"
STAY = "Stay"
LEAVE = "Leave"
# The window's own buttons, by the identifiers XCTest gives them.
CLOSE_BUTTON = '//XCUIElementTypeButton[@identifier="_XCUI:CloseWindow"]'
MINIMIZE_BUTTON = '//XCUIElementTypeButton[@identifier="_XCUI:MinimizeWindow"]'
COMMAND_MODIFIER = 1 << 4  # XCUIKeyModifierCommand
NOT_RUNNING = 1  # XCUIApplicationStateNotRunning
HOLD_S = 1.0
RELOAD_TIMEOUT_MS = 10_000
# Gone once the document is a new one.
MARK_DOCUMENT = "window.__stratumSameDocument = true"
IS_NEW_DOCUMENT = "window.__stratumSameDocument === undefined"
# Deferred, so the call that starts the reload returns before the browser asks.
RELOAD = "setTimeout(() => location.reload(), 0)"


def _alert_shows(driver: Any) -> bool:
    """Whether the alert's title is on screen: a macOS text keeps its string as the value."""
    return bool(
        driver.find_elements(
            AppiumBy.IOS_PREDICATE, f'label == "{ALERT_TITLE}" OR value == "{ALERT_TITLE}"'
        )
    )


def _app_is_gone(driver: Any, app_id: str) -> bool:
    return driver.execute_script("macos: queryAppState", {"bundleId": app_id}) == NOT_RUNNING


def _open_with_unsaved_changes(driver: Any, platform: str, app_id: str) -> None:
    """Cold-start the fixture and mark its changes unsaved."""
    open_fixture_and_wait(
        driver,
        platform,
        app_id,
        FIXTURE_ID,
        lambda: is_displayed(by_label(driver, platform, MARK_UNSAVED, exact=True), platform),
        f"the {MARK_UNSAVED!r} button on screen",
    )
    click(by_label(driver, platform, MARK_UNSAVED, exact=True), platform)


def _wait_for_alert(driver: Any) -> None:
    wait_until(lambda: _alert_shows(driver), f"the alert {ALERT_TITLE!r}", catch=NODE_NOT_FOUND)


@pytest.mark.macos
@pytest.mark.level1
def test_red_button_asks_and_stay_keeps_the_window(
    driver: Any, platform: str, app_id: str
) -> None:
    _open_with_unsaved_changes(driver, platform, app_id)

    driver.find_element(AppiumBy.XPATH, CLOSE_BUTTON).click()
    _wait_for_alert(driver)
    click(by_label(driver, platform, STAY, exact=True), platform)

    wait_until_held(
        lambda: not _alert_shows(driver)
        and is_displayed(by_label(driver, platform, MARK_UNSAVED, exact=True), platform),
        "the alert is gone and the window keeps the page",
        hold_s=HOLD_S,
        catch=NODE_NOT_FOUND,
    )


@pytest.mark.macos
@pytest.mark.level1
def test_red_button_leave_ends_the_app(driver: Any, platform: str, app_id: str) -> None:
    _open_with_unsaved_changes(driver, platform, app_id)

    driver.find_element(AppiumBy.XPATH, CLOSE_BUTTON).click()
    _wait_for_alert(driver)
    click(by_label(driver, platform, LEAVE, exact=True), platform)

    wait_until(lambda: _app_is_gone(driver, app_id), "the app has ended")


@pytest.mark.macos
@pytest.mark.level1
def test_quit_from_a_minimized_window_shows_the_question(
    driver: Any, platform: str, app_id: str
) -> None:
    _open_with_unsaved_changes(driver, platform, app_id)
    driver.find_element(AppiumBy.XPATH, MINIMIZE_BUTTON).click()
    wait_until(
        lambda: not driver.find_elements(AppiumBy.XPATH, MINIMIZE_BUTTON)
        or not driver.find_element(AppiumBy.XPATH, MINIMIZE_BUTTON).is_displayed(),
        "the window is minimized",
        catch=NODE_NOT_FOUND,
    )

    driver.execute_script("macos: keys", {"keys": [{"key": "q", "modifierFlags": COMMAND_MODIFIER}]})

    wait_until(
        lambda: _alert_shows(driver)
        and is_displayed(by_label(driver, platform, STAY, exact=True), platform),
        "the question is on screen",
        catch=NODE_NOT_FOUND,
    )
    assert not _app_is_gone(driver, app_id)


def _status(page: Any) -> list[str]:
    return [
        text
        for text in web_snapshot.texts(accessibility_snapshot(page))
        if text in (UNSAVED, SAVED)
    ]


def _click_and_wait_for_status(page: Any, label: str, status: str) -> None:
    page.get_by_role("button", name=label, exact=True).click(timeout=1_000)
    wait_until(lambda: _status(page) == [status], f"the status reads {status!r}", catch=NODE_NOT_FOUND)


@pytest.mark.web
@pytest.mark.level1
def test_reload_with_unsaved_changes_asks(driver: Any, platform: str, app_id: str) -> None:
    page = driver
    open_fixture(page, platform, app_id, FIXTURE_ID)
    _click_and_wait_for_status(page, MARK_UNSAVED, UNSAVED)
    page.evaluate(MARK_DOCUMENT)

    with page.expect_event("dialog", timeout=RELOAD_TIMEOUT_MS) as asked:
        page.evaluate(RELOAD)
    dialog = asked.value
    assert dialog.type == "beforeunload"
    dialog.dismiss()

    wait_until_held(
        lambda: not page.evaluate(IS_NEW_DOCUMENT) and _status(page) == [UNSAVED],
        "the dismissed question keeps the page and its changes",
        hold_s=HOLD_S,
        catch=NODE_NOT_FOUND,
    )


@pytest.mark.web
@pytest.mark.level1
def test_reload_after_saving_does_not_ask(driver: Any, platform: str, app_id: str) -> None:
    page = driver
    asked: list[str] = []

    def _record(dialog: Any) -> None:
        asked.append(dialog.type)
        dialog.dismiss()

    page.on("dialog", _record)
    open_fixture(page, platform, app_id, FIXTURE_ID)
    _click_and_wait_for_status(page, MARK_UNSAVED, UNSAVED)
    _click_and_wait_for_status(page, MARK_SAVED, SAVED)
    page.evaluate(MARK_DOCUMENT)

    page.evaluate(RELOAD)
    page.wait_for_function(IS_NEW_DOCUMENT, timeout=RELOAD_TIMEOUT_MS)

    assert asked == []
