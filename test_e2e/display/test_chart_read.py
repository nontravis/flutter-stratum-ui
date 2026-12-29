"""The OS offers a chart as one adjustable element, and stepping it reads the chart day by day.

Drives the `display/chart_read` fixture: a line chart of Mar 1 to Mar 10, 2026, on a page pushed over
the text `First page`, and a line `Read: <words or none>` that echoes what the chart tells its app. The
chart's node is named `Read values`. Its value is the span of the days until something reads the chart,
then the day read, such as `Mar 2, 2026, 6, up 50 percent`.

A browser steps the node as it does any slider, and Right and Left step it by the chart's own keys.
Up and Down do not inside a scroll view, which a test holds. TalkBack steps it with a swipe up or down.
Appium can send no increment of its own: UiAutomator2 has no command for a scroll action on a node, and
XCUITest none for `accessibilityIncrement`. So Android's level 1 leg reads the day with a keyboard's
arrow key and leaves the increment to TalkBack, and the iOS leg reads the element at rest.

The keys come from inside the browser, not from a physical keyboard, so the web leg does not prove
that a person's key press yields the same key.
"""

from __future__ import annotations

from typing import Any

import pytest

from stratum_e2e.android import screen_reader
from stratum_e2e.android.keyboard_focus import tab_to_first_label
from stratum_e2e.android.talkback import TalkBackLog, a11y_focused
from stratum_e2e.android.uhid_keyboard import KEY_RIGHT, KEY_TAB, MOD_LALT, UhidKeyboard
from stratum_e2e.fixtures import open_fixture_and_wait
from stratum_e2e.ios import tree as ios_tree
from stratum_e2e.locate import (
    NODE_NOT_FOUND,
    WEB_READ_TIMEOUT_MS,
    by_id,
    by_label,
    is_displayed,
    label_of,
)
from stratum_e2e.waits import wait_until
from stratum_e2e.web.session import SLIDER_INPUT, settle_frames, slider_value_text

FIXTURE_ID = "display/chart_read"
READER_LABEL = "Read values"
READ_ID = "display.chart_read.read"
SCROLLED_ID = "display.chart_read.scrolled"
FIRST_PAGE_ID = "display.chart_read.first_page"
READ_PREFIX = "Read:"
SCROLLED_LINE = "Scrolled: no"
NOTHING_READ = "none"
ALL_DAYS = "Mar 1, 2026 to Mar 10, 2026"
# What the `Read:` line shows for a day, which opens the node's value.
FIRST_DAY = "Mar 1, 2026, 4"
SECOND_DAY = "Mar 2, 2026, 6"
DAY_ENTRY = "Mar 2"
LINE_ENTRY = "Revenue"
PICKED_ID = "display.chart_read.picked"
PICKED_PREFIX = "Picked:"
# How Flutter's web engine words `selected` on a button: ARIA allows `aria-selected` on a tab or a row,
# not on a button.
SELECTED_BUTTON_ATTRIBUTE = "aria-current"
ANDROID_SLIDER_CLASS = "android.widget.SeekBar"
IOS_ADJUSTABLE_TRAIT = "Adjustable"
WAIT_TIMEOUT_S = 10
# The stops from the last status line to the chart's node: the chart's own ones, with room to spare.
MAX_STOPS_TO_READER = 6
# In points: over the plot, which starts at 8, and inside the 20 where a drag is a back swipe.
BACK_SWIPE_START_X = 12
BACK_SWIPE_WIDTH_SHARE = 0.8
BACK_SWIPE_VELOCITY = 800
UP_DOWN_GAP_REASON = "Flutter web's scroll shortcuts take Up and Down before the chart's slider"
# What a browser does to a slider for a screen reader: move the input one step, then tell the page.
_BROWSER_STEP = """(input, step) => {
  input[step]();
  input.dispatchEvent(new Event('change', {bubbles: true}));
}"""


def _read_line(driver: Any, platform: str) -> str:
    return label_of(by_id(driver, platform, READ_ID), platform).removeprefix(READ_PREFIX).strip()


def _open(driver: Any, platform: str, app_id: str) -> None:
    """Cold-start the fixture and wait until the chart's page is up with nothing read."""
    open_fixture_and_wait(
        driver,
        platform,
        app_id,
        FIXTURE_ID,
        lambda: _read_line(driver, platform) == NOTHING_READ,
        f"the line `{READ_PREFIX} {NOTHING_READ}`",
    )


def _android_value(driver: Any) -> str:
    """The value of the chart's node: Android merges it in front of the label."""
    label = str(by_label(driver, "android", READER_LABEL).get_attribute("content-desc"))
    return label.removesuffix(f", {READER_LABEL}")


def _wait_for_web(page: Any, platform: str, value: str, read: str) -> None:
    wait_until(
        lambda: (slider_value_text(page) or "").startswith(value) and _read_line(page, platform) == read,
        f"the slider's value to open with {value!r} and the line to read {read!r}",
        timeout_s=WAIT_TIMEOUT_S,
        catch=NODE_NOT_FOUND,
    )


def _wait_for_android(driver: Any, value: str) -> None:
    wait_until(
        lambda: _android_value(driver).startswith(value) and _read_line(driver, "android") == value,
        f"the node's value and the line to read {value!r}",
        timeout_s=WAIT_TIMEOUT_S,
        catch=NODE_NOT_FOUND,
    )


def _press(page: Any, key: str) -> None:
    """Press [key] and let the app answer, so a second step of the same key would show."""
    page.keyboard.press(key)
    settle_frames(page)


@pytest.mark.web
@pytest.mark.level1
def test_the_browser_offers_the_chart_as_a_slider_and_stepping_it_reads_the_next_day(
    driver: Any, platform: str, app_id: str
) -> None:
    page = driver
    _open(page, platform, app_id)
    _wait_for_web(page, platform, ALL_DAYS, NOTHING_READ)
    slider = page.locator(SLIDER_INPUT)

    slider.evaluate(_BROWSER_STEP, "stepUp")
    _wait_for_web(page, platform, FIRST_DAY, FIRST_DAY)

    slider.evaluate(_BROWSER_STEP, "stepUp")
    _wait_for_web(page, platform, SECOND_DAY, SECOND_DAY)

    slider.evaluate(_BROWSER_STEP, "stepDown")
    _wait_for_web(page, platform, FIRST_DAY, FIRST_DAY)


@pytest.mark.web
@pytest.mark.level1
def test_right_and_left_on_the_focused_slider_step_one_day_each(
    driver: Any, platform: str, app_id: str
) -> None:
    page = driver
    _open(page, platform, app_id)
    _press(page, "Tab")

    _press(page, "ArrowRight")
    _wait_for_web(page, platform, FIRST_DAY, FIRST_DAY)

    _press(page, "ArrowRight")
    _wait_for_web(page, platform, SECOND_DAY, SECOND_DAY)

    _press(page, "ArrowLeft")
    _wait_for_web(page, platform, FIRST_DAY, FIRST_DAY)


# WORKAROUND: the chart leaves Up and Down to the page, and inside a scroll view Flutter's own web
# shortcuts take both as a scroll and cancel them, so the browser's slider never steps; remove when
# the chart keeps them from those shortcuts. strict=True fails the run once it does.
@pytest.mark.web
@pytest.mark.level1
@pytest.mark.xfail(strict=True, raises=AssertionError, reason=UP_DOWN_GAP_REASON)
def test_up_and_down_on_the_focused_slider_step_one_day_each(
    driver: Any, platform: str, app_id: str
) -> None:
    page = driver
    _open(page, platform, app_id)
    _press(page, "Tab")

    _press(page, "ArrowUp")
    _wait_for_web(page, platform, FIRST_DAY, FIRST_DAY)

    _press(page, "ArrowUp")
    _wait_for_web(page, platform, SECOND_DAY, SECOND_DAY)

    _press(page, "ArrowDown")
    _wait_for_web(page, platform, FIRST_DAY, FIRST_DAY)


@pytest.mark.android
@pytest.mark.level1
def test_android_tree_shows_an_adjustable_element_whose_value_is_the_day(
    driver: Any, platform: str, app_id: str, keyboard: UhidKeyboard
) -> None:
    _open(driver, platform, app_id)
    reader = by_label(driver, platform, READER_LABEL)
    assert reader.get_attribute("class") == ANDROID_SLIDER_CLASS
    assert reader.get_attribute("enabled") == "true"
    assert _android_value(driver) == ALL_DAYS

    tab_to_first_label(driver, lambda: keyboard.press(KEY_TAB), f"{ALL_DAYS}, {READER_LABEL}")
    keyboard.press(KEY_RIGHT)
    _wait_for_android(driver, FIRST_DAY)

    keyboard.press(KEY_RIGHT)
    _wait_for_android(driver, SECOND_DAY)


@pytest.mark.ios
@pytest.mark.level1
def test_ios_tree_shows_an_adjustable_element_whose_value_is_the_days_it_steps_through(
    driver: Any, platform: str, app_id: str
) -> None:
    _open(driver, platform, app_id)

    reader = ios_tree.find(driver.page_source, READER_LABEL)

    assert reader is not None
    assert IOS_ADJUSTABLE_TRAIT in reader.traits
    assert reader.value == ALL_DAYS
    assert reader.enabled and reader.accessible


@pytest.mark.ios
@pytest.mark.level1
def test_the_back_swipe_from_the_screens_edge_over_the_chart_goes_back(
    driver: Any, platform: str, app_id: str
) -> None:
    _open(driver, platform, app_id)
    chart = ios_tree.find(driver.page_source, READER_LABEL)
    assert chart is not None
    assert chart.x <= BACK_SWIPE_START_X, "the swipe does not start over the chart"

    middle = chart.y + chart.height // 2
    driver.execute_script(
        "mobile: dragFromToWithVelocity",
        {
            "pressDuration": 0,
            "holdDuration": 0,
            "velocity": BACK_SWIPE_VELOCITY,
            "fromX": BACK_SWIPE_START_X,
            "fromY": middle,
            "toX": round(chart.width * BACK_SWIPE_WIDTH_SHARE),
            "toY": middle,
        },
    )

    wait_until(
        lambda: is_displayed(by_id(driver, platform, FIRST_PAGE_ID), platform)
        and ios_tree.find(driver.page_source, READER_LABEL) is None,
        "the first page on screen and the chart gone",
        timeout_s=WAIT_TIMEOUT_S,
        catch=NODE_NOT_FOUND,
    )


def _focus_reader(driver: Any, platform: str, keyboard: UhidKeyboard, talkback: TalkBackLog) -> None:
    """Move TalkBack from the last status line to the chart's node.

    A touch on the chart lands on the node of the point under the finger, never on this one.
    """
    screen_reader.focus_by_touch(driver, by_id(driver, platform, SCROLLED_ID), SCROLLED_LINE, talkback)
    stops: list[str] = []
    for _ in range(MAX_STOPS_TO_READER):
        screen_reader.press_and_hear(keyboard, talkback, KEY_RIGHT, MOD_LALT)
        stops.extend(a11y_focused(driver.page_source))
        if stops and stops[-1] == f"{ALL_DAYS}, {READER_LABEL}":
            return
    raise AssertionError(f"TalkBack did not reach {READER_LABEL!r}; it stopped on {stops}")


@pytest.mark.android
@pytest.mark.level2
@pytest.mark.talkback_avd
def test_talkback_steps_the_chart_by_its_adjust_gesture_and_speaks_the_day(
    driver: Any, platform: str, app_id: str, talkback: TalkBackLog, keyboard: UhidKeyboard
) -> None:
    _open(driver, platform, app_id)
    _focus_reader(driver, platform, keyboard, talkback)
    size = driver.get_window_size()
    serial = str(driver.capabilities["udid"])

    for day, up in ((FIRST_DAY, True), (SECOND_DAY, True), (FIRST_DAY, False)):
        talkback.mark()
        screen_reader.swipe_vertically(serial, size["width"] // 2, size["height"] // 2, up=up)
        _wait_for_android(driver, day)
        wait_until(
            lambda: any(day in text for text in talkback.since_mark()),
            f"TalkBack to speak {day!r}",
            timeout_s=WAIT_TIMEOUT_S,
        )


def _wait_for_pick(page: Any, platform: str, picked: str, *, is_selected: bool) -> None:
    def shows() -> bool:
        line = label_of(by_id(page, platform, PICKED_ID), platform)
        entry = by_label(page, platform, DAY_ENTRY, exact=True)
        return line == f"{PICKED_PREFIX} {picked}" and entry.get_attribute(
            SELECTED_BUTTON_ATTRIBUTE, timeout=WEB_READ_TIMEOUT_MS
        ) == str(is_selected).lower()

    wait_until(
        shows,
        f"the picked line to read {picked!r} and {SELECTED_BUTTON_ATTRIBUTE} of {DAY_ENTRY!r} to be {is_selected}",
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
    _open(page, platform, app_id)
    _wait_for_pick(page, platform, NOTHING_READ, is_selected=False)

    _click_day_entry(page, platform)
    _wait_for_pick(page, platform, SECOND_DAY, is_selected=True)
    line_entry = by_label(page, platform, LINE_ENTRY, exact=True)
    assert line_entry.get_attribute(SELECTED_BUTTON_ATTRIBUTE) == "false"

    _click_day_entry(page, platform)
    _wait_for_pick(page, platform, NOTHING_READ, is_selected=False)
