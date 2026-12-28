"""What the OS does to a clip that plays: the background, another app's sound, the screen lock, and full screen.

Drives the `control/media_player` fixture, whose video player plays a 10 s clip with sound from the app's own assets.
`Start clip` and `Start slow clip` (a quarter of the speed, so 40 s) start it, `Stop clip` pauses it, and one line
echoes the controller, as `Clip playing at 1200 ms`, and one the times the app went out of sight, as
`App hidden 0 times`; each leg reads them by their semantics identifiers.

- Home and back leaves the clip paused (Android, iOS).
- The app holds the screen on while the clip plays, and not after a pause (Android), read from the window the OS names
  as holding it. The screen's own timeout proves nothing here: the UiAutomator2 server keeps the screen on for the
  whole session.
- Another app's sound pauses the clip, and it stays paused once that sound ends (Android). The leg needs a second app
  whose activity takes the audio focus and plays for `--ei seconds`: name its component in
  `STRATUM_E2E_SOUND_ACTIVITY`, or the leg skips. That activity must be translucent: the leg fails when the app went
  out of sight, since the clip then pauses for the background instead. An iOS simulator sends no interruption, so iOS
  has no such leg.

The full screen leg drives the `control/media_player_feed` fixture, a lazy feed with the clip in its middle, whose row
owns the controller (Android, iOS):

- Full screen turns the window to landscape and hides the system bars; leaving turns it back, the same row stands
  there, the clip plays on from where it was, and the bars are back. On iOS no read can see the bars hidden. Also with the phone held sideways, and with the
  app sent to the background and back while full screen shows, after which the clip stays paused.

Each step of it leaves a screenshot in the test's temporary folder (`--basetemp` names where).
"""

from __future__ import annotations

import contextlib
import os
import re
import time
from pathlib import Path
from typing import Any, Iterator

import pytest

from stratum_e2e.android.adb import UNSET, adb
from stratum_e2e.android.dumps import window_dump
from stratum_e2e.android.immersive import dismiss_immersive_confirmation
from stratum_e2e.fixtures import open_fixture
from stratum_e2e.locate import NODE_NOT_FOUND, by_id, by_label, click, label_of
from stratum_e2e.system_bars import bars_hidden, bars_shown
from stratum_e2e.waits import wait_until

FIXTURE_ID = "control/media_player"
ECHO_ID = "control.media_player.video"
APP_ECHO_ID = "control.media_player.app"
STILL_IN_SIGHT = "App hidden 0 times"
START_BUTTON = "Start clip"
START_SLOW_BUTTON = "Start slow clip"
STOP_BUTTON = "Stop clip"
PLAYING = "Clip playing"
PAUSED = "Clip paused"
SOUND_ACTIVITY_VARIABLE = "STRATUM_E2E_SOUND_ACTIVITY"

# A load from the app's assets, then the first position.
START_TIMEOUT_S = 20
# How long the OS holds the app in the background.
AWAY_S = 3
# How long a paused clip is watched for starting again by itself.
STAYS_PAUSED_S = 3
# How long the other app sounds; the clip is watched past it.
SOUND_S = 4

FEED_FIXTURE_ID = "control/media_player_feed"
ROWS_ECHO_ID = "control.media_player.rows"
ONE_ROW = "Rows made 1"
BACKS_ECHO_ID = "control.media_player.backs"
NEVER_BACK = "Clip went back 0 times"
# The speed of `Start row clip`, and how far the echo may run ahead of the clock.
SLOW_SPEED = 0.25
PLACE_SLACK_MS = 500
START_ROW_BUTTON = "Start row clip"
FULL_SCREEN_BUTTON = "Full screen"
EXIT_BUTTON = "Exit full screen"
# Past the 3 s rest after which a playing clip hides its bar.
BAR_HIDDEN_S = 4
# Between the tap that brings the bar back and the tap on its button: past the fade in, well short of the next rest.
BAR_BACK_S = 0.6
# A turn of the window, on a loaded machine.
TURN_TIMEOUT_S = 15
SHOT_SETTLE_S = 1.5

ACCELEROMETER_KEY = "accelerometer_rotation"
USER_ROTATION_KEY = "user_rotation"


@pytest.fixture(autouse=True)
def _reads_a_playing_app(driver: Any, platform: str) -> Iterator[None]:
    """Let UiAutomator2 read the app while a clip plays.

    It otherwise waits up to 10 s for the app to go idle before each find, which a playing clip does only by ending.
    """
    if platform != "android":
        yield
        return
    saved = driver.get_settings()["waitForIdleTimeout"]
    driver.update_settings({"waitForIdleTimeout": 0})
    try:
        yield
    finally:
        driver.update_settings({"waitForIdleTimeout": saved})


def _echo(driver: Any, platform: str) -> str:
    return label_of(by_id(driver, platform, ECHO_ID), platform)


def _press(driver: Any, platform: str, button: str) -> None:
    click(by_label(driver, platform, button), platform)


def _wait_for_echo(driver: Any, platform: str, prefix: str) -> None:
    wait_until(
        lambda: _echo(driver, platform).startswith(prefix),
        f"the echo line to read {prefix!r}",
        timeout_s=START_TIMEOUT_S,
        catch=NODE_NOT_FOUND,
    )


def _start(driver: Any, platform: str, app_id: str, button: str = START_BUTTON) -> None:
    """Open the fixture, press [button], and wait until the clip moves."""
    open_fixture(driver, platform, app_id, FIXTURE_ID)
    wait_until(
        lambda: _echo(driver, platform).startswith("Clip"),
        "the echo line on screen",
        timeout_s=START_TIMEOUT_S,
        catch=NODE_NOT_FOUND,
    )
    _press(driver, platform, button)
    wait_until(
        lambda: _echo(driver, platform).startswith(PLAYING) and not _echo(driver, platform).endswith(" at 0 ms"),
        "the clip to play and move on",
        timeout_s=START_TIMEOUT_S,
        catch=NODE_NOT_FOUND,
    )


def _assert_stays_paused(driver: Any, platform: str) -> None:
    held = _echo(driver, platform)
    assert held.startswith(PAUSED), f"the clip is not paused: {held!r}"
    time.sleep(STAYS_PAUSED_S)
    assert _echo(driver, platform) == held, "the clip moved or changed state while it should stay paused"


@pytest.mark.android
@pytest.mark.ios
@pytest.mark.level1
def test_home_and_back_leaves_a_playing_clip_paused(driver: Any, platform: str, app_id: str) -> None:
    _start(driver, platform, app_id, START_SLOW_BUTTON)

    driver.execute_script("mobile: backgroundApp", {"seconds": AWAY_S})

    _wait_for_echo(driver, platform, PAUSED)
    _assert_stays_paused(driver, platform)


@pytest.mark.android
@pytest.mark.level1
def test_another_apps_sound_pauses_a_playing_clip_and_it_stays_paused(
    driver: Any, platform: str, app_id: str
) -> None:
    activity = os.environ.get(SOUND_ACTIVITY_VARIABLE)
    if not activity:
        pytest.skip(f"no second app that sounds: set {SOUND_ACTIVITY_VARIABLE} to <package>/<activity>")
    serial = driver.capabilities["udid"]
    _start(driver, platform, app_id, START_SLOW_BUTTON)

    # A translucent activity over ours, so the clip pauses for the sound and not for the background.
    try:
        adb(serial, "shell", "am", "start", "-W", "-n", activity, "--ei", "seconds", str(SOUND_S))
        time.sleep(SOUND_S + 2)

        _wait_for_echo(driver, platform, PAUSED)
        app = label_of(by_id(driver, platform, APP_ECHO_ID), platform)
        assert app == STILL_IN_SIGHT, f"the other activity is not translucent, so this proves nothing: {app!r}"
        _assert_stays_paused(driver, platform)
    finally:
        adb(serial, "shell", "am", "force-stop", activity.split("/", 1)[0])


@contextlib.contextmanager
def _setting(serial: str, namespace: str, key: str, value: str) -> Iterator[None]:
    """Hold setting [key] at [value], and put it back as it was, unset included."""
    saved = adb(serial, "shell", "settings", "get", namespace, key).strip()
    adb(serial, "shell", "settings", "put", namespace, key, value)
    try:
        yield
    finally:
        if saved == UNSET:
            adb(serial, "shell", "settings", "delete", namespace, key)
        else:
            adb(serial, "shell", "settings", "put", namespace, key, saved)


def _holds_screen_on(serial: str, app_id: str) -> bool:
    """Whether a window of [app_id] asks the OS to keep the screen on."""
    return re.search(rf"mHoldScreenWindow=Window\{{[^}}]*{re.escape(app_id)}/", window_dump(serial)) is not None


@pytest.mark.android
@pytest.mark.level1
def test_the_screen_is_held_on_while_a_clip_plays_and_not_after_a_pause(
    driver: Any, platform: str, app_id: str
) -> None:
    serial = driver.capabilities["udid"]
    _start(driver, platform, app_id, START_SLOW_BUTTON)

    wait_until(lambda: _holds_screen_on(serial, app_id), "the app to hold the screen on", timeout_s=TURN_TIMEOUT_S)

    _press(driver, platform, STOP_BUTTON)
    _wait_for_echo(driver, platform, PAUSED)

    wait_until(
        lambda: not _holds_screen_on(serial, app_id),
        "the app to let the screen go after the pause",
        timeout_s=TURN_TIMEOUT_S,
    )


def _position_ms(echo: str) -> int:
    match = re.search(r" at (\d+) ms$", echo)
    assert match, f"no place in the echo line: {echo!r}"
    return int(match.group(1))


def _is_shown(driver: Any, platform: str, button: str) -> bool:
    try:
        by_label(driver, platform, button, exact=True)
    except NODE_NOT_FOUND:
        return False
    return True


def _is_landscape(driver: Any) -> bool:
    size = driver.get_window_size()
    return size["width"] > size["height"]


def _bars_can_be_read(driver: Any, platform: str, hidden: bool) -> bool:
    """Whether [_bars_are] can answer: on iOS only whether the status bar of an upright phone shows.

    An iPhone held sideways draws no status bar on any page, and full screen of a wide clip is sideways, so no read
    here tells hidden bars from shown ones. The widget test of full screen asserts what the app asks of the OS.
    """
    return platform != "ios" or (not hidden and not _is_landscape(driver))


def _bars_are(driver: Any, platform: str, hidden: bool) -> bool:
    """Whether the system's bars are hidden, or shown: both bars on Android, the status bar on iOS."""
    if platform == "ios":
        height = driver.execute_script("mobile: deviceScreenInfo")["statusBarSize"]["height"]
        return (height == 0) is hidden
    serial = driver.capabilities["udid"]
    dump = window_dump(serial)
    # The system's own "viewing full screen" card holds the focus on a device that never dismissed it.
    if dismiss_immersive_confirmation(driver, dump):
        return False
    return (bars_hidden if hidden else bars_shown)(dump)


def _tap_hidden_control(driver: Any, platform: str, button: str) -> None:
    """Press [button] of a bar that hid: a tap on the picture brings the bar back, and a tap then presses it.

    Both taps are the OS's own, soon enough after each other that the bar can not hide between them. Not the W3C
    pointer actions: XCUITest scrolls the list with a chain that moves from one place to the other.
    """
    time.sleep(BAR_HIDDEN_S)
    rect = by_label(driver, platform, button, exact=True).rect
    x = rect["x"] + rect["width"] // 2
    y = rect["y"] + rect["height"] // 2
    # On the picture, above the bar.
    picture = (driver.get_window_size()["width"] // 2, y - 3 * rect["height"])
    if platform == "ios":
        for at_x, at_y in (picture, (x, y)):
            driver.execute_script("mobile: tap", {"x": at_x, "y": at_y})
        return
    adb(
        driver.capabilities["udid"],
        "shell",
        f"input tap {picture[0]} {picture[1]} && sleep {BAR_BACK_S} && input tap {x} {y}",
    )


def _side(driver: Any, platform: str) -> str | None:
    """Which way the display is turned, as Android's quarter turns 0 to 3; None where the OS does not tell (iOS)."""
    if platform != "android":
        return None
    dump = adb(driver.capabilities["udid"], "shell", "dumpsys", "window", "displays")
    match = re.search(r"^\s*mRotation=(\d)\b", dump, re.MULTILINE)
    assert match, "no rotation in the window dump"
    return match[1]


def _wait_for_window(driver: Any, platform: str, *, full_screen: bool, landscape: bool) -> None:
    wait_until(
        lambda: _is_shown(driver, platform, EXIT_BUTTON) is full_screen,
        "full screen to open" if full_screen else "full screen to close",
        timeout_s=TURN_TIMEOUT_S,
        catch=NODE_NOT_FOUND,
    )
    wait_until(
        lambda: _is_landscape(driver) is landscape,
        "the window to turn to landscape" if landscape else "the window to turn to portrait",
        timeout_s=TURN_TIMEOUT_S,
    )
    if not _bars_can_be_read(driver, platform, full_screen):
        return
    wait_until(
        lambda: _bars_are(driver, platform, full_screen),
        "the system bars to go" if full_screen else "the system bars to come back",
        timeout_s=TURN_TIMEOUT_S,
    )


@contextlib.contextmanager
def _held(driver: Any, platform: str, *, sideways: bool) -> Iterator[None]:
    """Hold the phone upright or sideways, with no turn by its own sensor, and put it back as it was."""
    if platform == "ios":
        driver.orientation = "LANDSCAPE" if sideways else "PORTRAIT"
        try:
            yield
        finally:
            driver.orientation = "PORTRAIT"
        return
    serial = driver.capabilities["udid"]
    # From the home screen: a Galaxy puts the rotation back to 0 as the fixture's cold start stops an app in front.
    adb(serial, "shell", "input", "keyevent", "KEYCODE_HOME")
    with (
        _setting(serial, "system", ACCELEROMETER_KEY, "0"),
        _setting(serial, "system", USER_ROTATION_KEY, "1" if sideways else "0"),
    ):
        yield


@pytest.mark.android
@pytest.mark.ios
@pytest.mark.level1
@pytest.mark.parametrize("way", ["upright", "held_sideways", "sent_to_the_background"])
def test_full_screen_turns_the_window_and_the_feed_comes_back_as_it_was(
    driver: Any, platform: str, app_id: str, tmp_path: Path, way: str
) -> None:
    sideways = way == "held_sideways"
    away = way == "sent_to_the_background"

    def shot(step: str) -> None:
        # For a person to look at, so after the fade and the turn have been drawn.
        time.sleep(SHOT_SETTLE_S)
        driver.get_screenshot_as_file(str(tmp_path / f"{platform}-{way}-{step}.png"))

    with _held(driver, platform, sideways=sideways):
        open_fixture(driver, platform, app_id, FEED_FIXTURE_ID)
        _wait_for_echo(driver, platform, "Clip")
        wait_until(
            lambda: _is_landscape(driver) is sideways,
            "the window to stand as the phone is held",
            timeout_s=TURN_TIMEOUT_S,
        )
        assert label_of(by_id(driver, platform, ROWS_ECHO_ID), platform) == ONE_ROW
        _press(driver, platform, START_ROW_BUTTON)
        wait_until(
            lambda: _echo(driver, platform).startswith(PLAYING) and not _echo(driver, platform).endswith(" at 0 ms"),
            "the clip of the row to play and move on",
            timeout_s=START_TIMEOUT_S,
            catch=NODE_NOT_FOUND,
        )
        if _bars_can_be_read(driver, platform, False):
            assert _bars_are(driver, platform, False), "no system bars on the page before full screen"
        shot("1-page")
        side = _side(driver, platform)
        # Read right before the press: the advance from here is bounded by the time that passes.
        since = time.monotonic()
        before = _position_ms(_echo(driver, platform))

        _tap_hidden_control(driver, platform, FULL_SCREEN_BUTTON)
        _wait_for_window(driver, platform, full_screen=True, landscape=True)
        if sideways:
            assert _side(driver, platform) == side, "full screen turned the window to the other side"
        shot("2-full-screen")

        if away:
            driver.execute_script("mobile: backgroundApp", {"seconds": AWAY_S})
            _wait_for_window(driver, platform, full_screen=True, landscape=True)
            shot("3-back-from-the-background")
            # The clip paused, so the bar stays and needs no tap to bring it.
            _press(driver, platform, EXIT_BUTTON)
        elif platform == "android" and not sideways:
            driver.back()
        else:
            _tap_hidden_control(driver, platform, EXIT_BUTTON)

        _wait_for_window(driver, platform, full_screen=False, landscape=sideways)
        assert _side(driver, platform) == side, "the page came back turned to another side"
        echo = _echo(driver, platform)
        passed_ms = (time.monotonic() - since) * 1000
        shot("4-page-again")
        assert echo.startswith(PAUSED if away else PLAYING), f"the clip did not stay as it was: {echo!r}"
        advance = _position_ms(echo) - before
        assert 0 < advance <= passed_ms * SLOW_SPEED + PLACE_SLACK_MS, (
            f"the clip did not go on from its place: {before} ms, then {echo!r} after {passed_ms:.0f} ms"
        )
        backs = label_of(by_id(driver, platform, BACKS_ECHO_ID), platform)
        assert backs == NEVER_BACK, f"the clip lost its place: {backs!r}"
        assert label_of(by_id(driver, platform, ROWS_ECHO_ID), platform) == ONE_ROW, "the list made the row again"
        hidden = label_of(by_id(driver, platform, APP_ECHO_ID), platform)
        assert (hidden != STILL_IN_SIGHT) is away, f"the app went out of sight: {hidden!r}"
        if away:
            _assert_stays_paused(driver, platform)
