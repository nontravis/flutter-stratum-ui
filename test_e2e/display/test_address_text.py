"""A click on a code puts the whole code on the browser's clipboard, or reports that it could not.

Drives the `display/address_text` fixture: one short code named `Account number`, and a line that reads
`Result: copied` or `Result: failed` once the browser has answered. Only the app writes that line, from
the widget's two callbacks, since the tooltip that says so on screen is not in the accessibility tree.

The click alone lets the page write, as it does for a user, so the leg grants nothing before it. After
it, Chrome gives the clipboard back to the page once the test grants the read, so there the leg reads
the code itself; the grant comes last, since it takes every permission it does not name away. Firefox
knows no such permission name and refuses the grant, so there the leg checks the result line alone.

A page without HTTPS has no `navigator.clipboard`. The test server is on localhost, which a browser
trusts as it does HTTPS, so the second leg takes the clipboard away before the page loads.
"""

from __future__ import annotations

from typing import Any

import pytest

from stratum_e2e.fixtures import open_fixture
from stratum_e2e.locate import NODE_NOT_FOUND, by_label, click
from stratum_e2e.waits import wait_until
from stratum_e2e.web import snapshot as web_snapshot
from stratum_e2e.web.browsers import browser_engine
from stratum_e2e.web.session import accessibility_snapshot

FIXTURE_ID = "display/address_text"
CODE = "123-4-56789-0"
CODE_NAME = "Account number"
COPIED = "Result: copied"
FAILED = "Result: failed"
_REMOVE_CLIPBOARD = "Object.defineProperty(navigator, 'clipboard', {value: undefined});"


def _click_code(page: Any, platform: str) -> None:
    """Click the code once it stands still: Firefox may draw its first frames for over a second."""

    def clicks() -> bool:
        click(by_label(page, platform, CODE_NAME), platform)
        return True

    wait_until(clicks, f"a click on {CODE_NAME!r}", catch=NODE_NOT_FOUND)


def _wait_result(page: Any, result: str) -> None:
    wait_until(
        lambda: result in web_snapshot.texts(accessibility_snapshot(page)),
        f"the line {result!r} on the page",
        catch=NODE_NOT_FOUND,
    )


@pytest.mark.web
@pytest.mark.level1
def test_a_click_puts_the_whole_code_on_the_browsers_clipboard(
    driver: Any, platform: str, app_id: str
) -> None:
    page = driver
    open_fixture(page, platform, app_id, FIXTURE_ID)

    _click_code(page, platform)

    _wait_result(page, COPIED)
    if browser_engine(page) == "chromium":
        page.context.grant_permissions(["clipboard-read"])
        assert page.evaluate("navigator.clipboard.readText()") == CODE


@pytest.mark.web
@pytest.mark.level1
def test_a_page_with_no_clipboard_reports_a_failed_copy(
    driver: Any, platform: str, app_id: str
) -> None:
    page = driver
    page.add_init_script(_REMOVE_CLIPBOARD)
    open_fixture(page, platform, app_id, FIXTURE_ID)

    _click_code(page, platform)

    _wait_result(page, FAILED)
