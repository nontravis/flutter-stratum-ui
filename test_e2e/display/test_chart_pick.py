"""The browser offers a legend entry tied to a chart as a button that says whether its item is picked.

Drives the `display/chart_pick` fixture: a line chart of Mar 1 to Mar 5, 2026, that takes a pick, over
the entry `Mar 2`, tied to that day, and the entry `Revenue`, tied to the whole line. The line
`Picked: <words or none>` echoes what the chart tells its app.
"""

from __future__ import annotations

from typing import Any

import pytest

from stratum_e2e.fixtures import open_fixture_and_wait
from stratum_e2e.locate import NODE_NOT_FOUND, WEB_READ_TIMEOUT_MS, by_id, by_label, label_of
from stratum_e2e.waits import wait_until

FIXTURE_ID = "display/chart_pick"
PICKED_ID = "display.chart_pick.picked"
PICKED_PREFIX = "Picked:"
NOTHING_PICKED = "none"
DAY_ENTRY = "Mar 2"
DAY_PICKED = "Mar 2, 2026, 6"
LINE_ENTRY = "Revenue"
# How Flutter's web engine words `selected` on a button: ARIA allows `aria-selected` on a tab or a row,
# not on a button.
SELECTED_BUTTON_ATTRIBUTE = "aria-current"
WAIT_TIMEOUT_S = 10


def _picked_line(page: Any, platform: str) -> str:
    return label_of(by_id(page, platform, PICKED_ID), platform).removeprefix(PICKED_PREFIX).strip()


def _says_selected(page: Any, platform: str, entry: str) -> str | None:
    button = by_label(page, platform, entry, exact=True)
    return button.get_attribute(SELECTED_BUTTON_ATTRIBUTE, timeout=WEB_READ_TIMEOUT_MS)


def _wait_for_pick(page: Any, platform: str, picked: str, *, day_entry_says: str) -> None:
    wait_until(
        lambda: _picked_line(page, platform) == picked
        and _says_selected(page, platform, DAY_ENTRY) == day_entry_says,
        f"the picked line to read {picked!r} and {SELECTED_BUTTON_ATTRIBUTE} of {DAY_ENTRY!r} to be {day_entry_says}",
        timeout_s=WAIT_TIMEOUT_S,
        catch=NODE_NOT_FOUND,
    )


def _click_day_entry(page: Any, platform: str) -> None:
    """Click the entry with the browser's mouse, which goes through whatever lies over it.

    Flutter lays an empty node over the whole page while the chart's card is open. The click reaches the
    entry through it, but a Locator's own `click` refuses to press what another node covers.
    """
    box = by_label(page, platform, DAY_ENTRY, exact=True).bounding_box(timeout=WEB_READ_TIMEOUT_MS)
    assert box is not None, f"{DAY_ENTRY!r} is not on the page"
    page.mouse.click(box["x"] + box["width"] / 2, box["y"] + box["height"] / 2)


@pytest.mark.web
@pytest.mark.level1
def test_an_entry_is_a_button_that_says_pressed_or_selected_as_the_browser_words_it_and_pressing_it_picks_the_day(
    driver: Any, platform: str, app_id: str
) -> None:
    page = driver
    open_fixture_and_wait(
        page,
        platform,
        app_id,
        FIXTURE_ID,
        lambda: _picked_line(page, platform) == NOTHING_PICKED,
        f"the line `{PICKED_PREFIX} {NOTHING_PICKED}`",
    )
    _wait_for_pick(page, platform, NOTHING_PICKED, day_entry_says="false")

    _click_day_entry(page, platform)
    _wait_for_pick(page, platform, DAY_PICKED, day_entry_says="true")
    assert _says_selected(page, platform, LINE_ENTRY) == "false"

    _click_day_entry(page, platform)
    _wait_for_pick(page, platform, NOTHING_PICKED, day_entry_says="false")
