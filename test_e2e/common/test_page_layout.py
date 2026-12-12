"""PageLayout remembers the left pane width across a real process restart,
a screen reader announces the busy page, and a screen reader's focus on a row under the
floating bottom bar scrolls the row above it.

The restart test drives the `common/page_layout` fixture. The restart happens outside the
app, so the answer lives at this level: the first frame after the second cold start must
already hold the width the first run stored.

The two announce tests drive the `common/page_layout_loading` fixture, whose `loading` is
false for 3 s, then true for 4 s, and cycles. A reader turned on after launch still catches
a later turn to loading, and hears the busy layer's `Loading` label.

The two focus tests drive the `common/page_layout_bottom` fixture: 30 rows, `Row 1` to
`Row 30`, under a 72 px bar labelled `Bottom bar`. Each moves the reader's focus down the
rows and reads every focused row's place and the bar's from the OS tree.
"""

from __future__ import annotations

import re
import time
import xml.etree.ElementTree as ET
from typing import Any

import pytest

from stratum_e2e.android import tree as android_tree
from stratum_e2e.android.screen_reader import press_and_hear
from stratum_e2e.android.talkback import TalkBackLog, a11y_focused
from stratum_e2e.android.uhid_keyboard import KEY_RIGHT, MOD_LALT, UhidKeyboard
from stratum_e2e.app_restart import restart_app
from stratum_e2e.fixtures import open_fixture
from stratum_e2e.ios import tree as ios_tree
from stratum_e2e.ios.voiceover import VoiceOver, matches_prefix
from stratum_e2e.locate import NODE_NOT_FOUND, by_label, by_static_text, click, label_of
from stratum_e2e.waits import wait_until

FIXTURE_ID = "common/page_layout"
LOADING_FIXTURE_ID = "common/page_layout_loading"
# The busy layer's built-in label (English). The fixture cycles 3 s idle, 4 s busy, so 20 s
# holds two cycles and more, with room for TalkBack or VoiceOver to come up.
LOADING_LABEL = "Loading"
ANNOUNCE_TIMEOUT_S = 20
BOTTOM_FIXTURE_ID = "common/page_layout_bottom"
BOTTOM_BAR_LABEL = "Bottom bar"
# The reader's focus walks down to this row: past the first screen of rows on any phone, so
# the walk reaches rows the bar covers and scrolls the list.
LAST_WALKED_ROW = 20
# Moves that bring focus from the page's first node to LAST_WALKED_ROW, with room for the
# nodes that are not rows.
MAX_FOCUS_MOVES = 60
# The lift animates over the theme's fast level, so a row's rest place follows its focus.
LIFT_TIMEOUT_S = 5
_ROW = re.compile(r"Row (\d+)\b")
# pageLayoutFixtureStoredLeftWidth in test_app: fits a 360 dp phone window.
STORED_LEFT_WIDTH = "300"
SET_WIDTH_LABEL = f"Set left width to {STORED_LEFT_WIDTH}"
RESET_LABEL = "Reset settings"
# The first frame's width is a layout constraint divided by the device pixel ratio, so a
# stored 300 can read 299.99999999999994 (measured on Pixel_2_API_28); compare as a number.
WIDTH_TOLERANCE_DP = 0.01
STORED_ID = "page_layout.stored"
FIRST_FRAME_ID = "page_layout.first_frame_width"
# What each text reads before its number, for the macOS find by value.
MAC_TEXT_START = {STORED_ID: "stored left width", FIRST_FRAME_ID: "first frame left width"}
_FIRST_FRAME_WIDTH = re.compile(r"first frame left width: (\d+(?:\.\d+)?)")


def _text(driver: Any, platform: str, identifier: str) -> str | None:
    """The node's text, or None while the node is not on screen yet.

    macOS has no id locator, so it finds the text by the words that open it.
    """
    try:
        node = by_static_text(driver, platform, identifier, MAC_TEXT_START[identifier])
        return label_of(node, platform)
    except NODE_NOT_FOUND:
        return None


def _wait_for_text(driver: Any, platform: str, identifier: str, expected: str) -> None:
    wait_until(
        lambda: _text(driver, platform, identifier) == expected,
        f"{identifier} to read {expected!r} (last: {_text(driver, platform, identifier)!r})",
    )


def _first_frame_width(driver: Any, platform: str) -> float | None:
    """The width the first-frame text reports, or None while it is absent or not a width."""
    match = _FIRST_FRAME_WIDTH.fullmatch(_text(driver, platform, FIRST_FRAME_ID) or "")
    return float(match.group(1)) if match else None


def _click_when_present(driver: Any, platform: str, label: str) -> None:
    """Click the button labeled [label] once it is on screen (a button carries no id)."""

    def clicked() -> bool:
        try:
            click(by_label(driver, platform, label), platform)
        except NODE_NOT_FOUND:
            return False
        return True

    wait_until(clicked, f"{label!r} to be clickable")


@pytest.mark.level1
@pytest.mark.android
@pytest.mark.ios
@pytest.mark.macos
@pytest.mark.web
def test_left_pane_width_survives_a_real_restart(
    driver: Any, platform: str, app_id: str
) -> None:
    # reset: start from an empty store, whatever an earlier run left on the device.
    driver = restart_app(driver, platform, app_id, FIXTURE_ID)
    _click_when_present(driver, platform, RESET_LABEL)
    _wait_for_text(driver, platform, STORED_ID, "stored left width: none")

    # first run: store the width, and wait for the write to land before the process dies.
    driver = restart_app(driver, platform, app_id, FIXTURE_ID)
    _click_when_present(driver, platform, SET_WIDTH_LABEL)
    _wait_for_text(
        driver, platform, STORED_ID, f"stored left width: {STORED_LEFT_WIDTH}"
    )

    # second run: the pane must open at the stored width on its very first frame.
    driver = restart_app(driver, platform, app_id, FIXTURE_ID)
    expected = float(STORED_LEFT_WIDTH)
    wait_until(
        lambda: abs((_first_frame_width(driver, platform) or -1.0) - expected) <= WIDTH_TOLERANCE_DP,
        f"first frame left width to be {expected} dp "
        f"(last: {_text(driver, platform, 'page_layout.first_frame_width')!r})",
    )


@pytest.mark.android
@pytest.mark.level2
@pytest.mark.talkback_avd
def test_talkback_announces_the_busy_page_when_loading_turns_on(
    driver: Any, platform: str, app_id: str, talkback: TalkBackLog
) -> None:
    open_fixture(driver, platform, app_id, LOADING_FIXTURE_ID)
    # mark waits for TalkBack's queue to drain, so the cold launch's reads stay before it.
    talkback.mark()

    try:
        wait_until(
            lambda: any(text.startswith(LOADING_LABEL) for text in talkback.since_mark()),
            f"TalkBack to announce {LOADING_LABEL!r} when loading turns on",
            timeout_s=ANNOUNCE_TIMEOUT_S,
        )
    except AssertionError as error:
        raise AssertionError(f"{error}; heard since the mark: {talkback.since_mark()}") from error


@pytest.mark.ios
@pytest.mark.level2
def test_voiceover_announces_the_busy_page_when_loading_turns_on(
    driver: Any, platform: str, app_id: str
) -> None:
    open_fixture(driver, platform, app_id, LOADING_FIXTURE_ID)
    polls: list[tuple[float, str | None]] = []

    with VoiceOver(driver) as voiceover:
        started = time.monotonic()

        def announced() -> bool:
            # voiceOverCurrentSpeech can skip an utterance, so keep every read for the failure text.
            utterance = voiceover.current()
            polls.append((round(time.monotonic() - started, 2), utterance))
            return matches_prefix(utterance or "", LOADING_LABEL)

        try:
            wait_until(
                announced,
                f"VoiceOver to announce {LOADING_LABEL!r} when loading turns on",
                timeout_s=ANNOUNCE_TIMEOUT_S,
            )
        except AssertionError as error:
            raise AssertionError(f"{error}; current() polls (seconds, speech): {polls}") from error


def _row_number(label: str) -> int | None:
    match = _ROW.match(label)
    return None if match is None else int(match.group(1))


def _android_bounds(page_source: str, matches: Any) -> tuple[int, int, int, int] | None:
    """The bounds of the first node whose label `matches` accepts, from the OS tree."""
    root = ET.fromstring(page_source.encode("utf-8"))
    for node in root.iter():
        if matches(android_tree.node_label(node)):
            return android_tree.bounds(dict(node.attrib))
    return None


def _android_focused_row_bounds(page_source: str) -> tuple[int, tuple[int, int, int, int]] | None:
    """The row TalkBack holds accessibility focus on and its bounds; None when focus is elsewhere."""
    root = ET.fromstring(page_source.encode("utf-8"))
    for node in root.iter():
        number = _row_number(android_tree.node_label(node))
        if node.get("a11y-focused") == "true" and number is not None:
            return number, android_tree.bounds(dict(node.attrib))
    return None


@pytest.mark.android
@pytest.mark.level2
@pytest.mark.talkback_avd
def test_talkback_focus_on_a_row_under_the_bottom_bar_shows_it_above_the_bar(
    driver: Any, platform: str, app_id: str, talkback: TalkBackLog, keyboard: UhidKeyboard
) -> None:
    open_fixture(driver, platform, app_id, BOTTOM_FIXTURE_ID)
    bar = _android_bounds(driver.page_source, lambda label: label == BOTTOM_BAR_LABEL)
    assert bar is not None, f"no {BOTTOM_BAR_LABEL!r} node in the tree"
    bar_top = bar[1]

    reached = 0
    for _ in range(MAX_FOCUS_MOVES):
        press_and_hear(keyboard, talkback, KEY_RIGHT, MOD_LALT)
        focused = _android_focused_row_bounds(driver.page_source)
        if focused is None:
            continue
        number, _ = focused
        reached = max(reached, number)
        wait_until(
            lambda: (row := _android_focused_row_bounds(driver.page_source)) is not None
            and row[1][3] <= bar_top,
            f"Row {number} to end at or above the bar's top {bar_top} px "
            f"(focused now: {_android_focused_row_bounds(driver.page_source)})",
            timeout_s=LIFT_TIMEOUT_S,
        )
        if number >= LAST_WALKED_ROW:
            break

    assert reached >= LAST_WALKED_ROW, (
        f"TalkBack focus reached Row {reached} in {MAX_FOCUS_MOVES} moves; "
        f"focused now: {a11y_focused(driver.page_source)}"
    )


def _ios_node(page_source: str, label: str) -> ios_tree.Node | None:
    return next((node for node in ios_tree.nodes(page_source) if node.label == label), None)


@pytest.mark.ios
@pytest.mark.level2
def test_voiceover_focus_on_a_row_under_the_bottom_bar_shows_it_above_the_bar(
    driver: Any, platform: str, app_id: str
) -> None:
    open_fixture(driver, platform, app_id, BOTTOM_FIXTURE_ID)
    bar = _ios_node(driver.page_source, BOTTOM_BAR_LABEL)
    assert bar is not None, f"no {BOTTOM_BAR_LABEL!r} node in the tree"

    reached = 0
    heard: list[str] = []
    with VoiceOver(driver) as voiceover:
        for _ in range(MAX_FOCUS_MOVES):
            utterance = voiceover.move("forward")
            number = _row_number(utterance or "")
            if number is None:
                continue
            heard.append(f"Row {number}")
            reached = max(reached, number)
            label = f"Row {number}"

            def above_bar() -> bool:
                row = _ios_node(driver.page_source, label)
                return row is not None and row.y + row.height <= bar.y

            wait_until(
                above_bar,
                f"{label} to end at or above the bar's top {bar.y} pt",
                timeout_s=LIFT_TIMEOUT_S,
            )
            if number >= LAST_WALKED_ROW:
                break

    assert reached >= LAST_WALKED_ROW, (
        f"VoiceOver focus reached Row {reached} in {MAX_FOCUS_MOVES} moves; heard: {heard}"
    )
