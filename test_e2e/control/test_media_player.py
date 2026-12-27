"""What the OS does to a clip that plays: the background, another app's sound, and the screen timeout.

Drives the `control/media_player` fixture, whose video player plays a 10 s clip with sound from the app's own assets.
`Start clip` and `Start slow clip` (a quarter of the speed, so 40 s) start it, `Stop clip` pauses it, and one line
echoes the controller, as `Clip playing at 1200 ms`, and one the times the app went out of sight, as
`App hidden 0 times`; each leg reads them by their semantics identifiers.

- Home and back leaves the clip paused (Android, iOS).
- The screen stays on past its timeout while the clip plays, and not after a pause (Android). The leg shortens the
  timeout and puts it back, and wakes the screen as soon as it sleeps, so that a secure lock does not take hold.
- Another app's sound pauses the clip, and it stays paused once that sound ends (Android). The leg needs a second app
  whose activity takes the audio focus and plays for `--ei seconds`: name its component in
  `STRATUM_E2E_SOUND_ACTIVITY`, or the leg skips. That activity must be translucent: the leg fails when the app went
  out of sight, since the clip then pauses for the background instead. An iOS simulator sends no interruption, so iOS
  has no such leg.
"""

from __future__ import annotations

import contextlib
import os
import time
from typing import Any, Iterator

import pytest

from stratum_e2e.android.adb import UNSET, adb
from stratum_e2e.fixtures import open_fixture
from stratum_e2e.locate import NODE_NOT_FOUND, by_id, by_label, click, label_of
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

SCREEN_TIMEOUT_KEY = "screen_off_timeout"
# Above 0 the screen stays on while the device charges, whatever its timeout.
STAY_ON_KEY = "stay_on_while_plugged_in"
SHORT_TIMEOUT_MS = "15000"
# Well past the short timeout, and short of the slow clip's 40 s.
WATCH_PAST_TIMEOUT_S = 25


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
def _woken_after(serial: str) -> Iterator[None]:
    """Wake the screen on every way out, before a secure lock takes hold for the legs that follow.

    A wake that fails after another failure is noted on that one, never raised in its place.
    """

    def wake() -> None:
        adb(serial, "shell", "input", "keyevent", "KEYCODE_WAKEUP")

    try:
        yield
    except BaseException as failure:
        try:
            wake()
        except Exception as error:
            failure.add_note(f"the screen was not woken: {error}")
        raise
    wake()


def _is_awake(serial: str) -> bool:
    return "mWakefulness=Awake" in adb(serial, "shell", "dumpsys", "power")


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


@pytest.mark.android
@pytest.mark.level1
def test_the_screen_stays_on_while_a_clip_plays_and_not_after_a_pause(
    driver: Any, platform: str, app_id: str
) -> None:
    serial = driver.capabilities["udid"]
    with (
        # First in, so it wakes after both settings are back.
        _woken_after(serial),
        _setting(serial, "global", STAY_ON_KEY, "0"),
        _setting(serial, "system", SCREEN_TIMEOUT_KEY, SHORT_TIMEOUT_MS),
    ):
        _start(driver, platform, app_id, START_SLOW_BUTTON)
        ends = time.monotonic() + WATCH_PAST_TIMEOUT_S
        while time.monotonic() < ends:
            assert _is_awake(serial), "the screen slept while the clip played"
            time.sleep(1)
        assert _echo(driver, platform).startswith(PLAYING), "the clip stopped before the watch ended"

        _press(driver, platform, STOP_BUTTON)
        _wait_for_echo(driver, platform, PAUSED)

        wait_until(
            lambda: not _is_awake(serial),
            "the screen to sleep after the pause",
            timeout_s=WATCH_PAST_TIMEOUT_S,
            poll_interval_s=0.5,
        )
