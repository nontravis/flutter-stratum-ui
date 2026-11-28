"""A screen reader hears the loading widgets start, finish, and start again on retry.

Drives the `feedback/loading_spinner`, `feedback/loading_bar`, and `feedback/loading_more`
fixtures. Each fixture's `Run sequence` button runs on its own timers: 10 s after the click
the widget shows (the start label), then every 4 s its outcome turns negative (`Failed`),
back to null (the start label again), and positive (`Done`). The loading more row has no
outcome and shows once, reading `Loading more`.

On iOS, with VoiceOver on, an Appium touch does not reach the app, so each test clicks
`Run sequence` before `VoiceOver(driver)` enters and the fixture's timers do the rest.
`mobile: voiceOverCurrentSpeech` holds the last utterance only, so the polls are collapsed
to the changes and the sequence is judged as an ordered subsequence of them.
"""

from __future__ import annotations

import time
from collections.abc import Sequence
from typing import Any

import pytest

from stratum_e2e.android.talkback import TalkBackLog
from stratum_e2e.fixtures import open_fixture_and_wait
from stratum_e2e.ios.voiceover import VoiceOver, matches_prefix
from stratum_e2e.locate import by_label, click, is_displayed
from stratum_e2e.waits import wait_until

SEQUENCE_LABEL = "Run sequence"
# The built-in English labels the sequence reads, in order: start, result, retry, result.
PROGRESS_SEQUENCE = ("Loading", "Failed", "Loading", "Done")
LOADING_MORE_SEQUENCE = ("Loading more",)
# 10 s start delay plus three 4 s steps, with room for the reader to come up.
SEQUENCE_TIMEOUT_S = 40

PROGRESS_FIXTURES = ("feedback/loading_spinner", "feedback/loading_bar")


def _open(driver: Any, platform: str, app_id: str, fixture_id: str) -> None:
    open_fixture_and_wait(
        driver,
        platform,
        app_id,
        fixture_id,
        lambda: is_displayed(by_label(driver, platform, SEQUENCE_LABEL, exact=True), platform),
        f"the {SEQUENCE_LABEL!r} button on screen",
    )


def _run_sequence(driver: Any, platform: str) -> None:
    click(by_label(driver, platform, SEQUENCE_LABEL, exact=True), platform)


def _heard_in_order(heard: Sequence[str], expected: Sequence[str]) -> bool:
    """Whether [expected] occurs in [heard] in order, other utterances between allowed.

    Each utterance matches by prefix, since VoiceOver stops at 64 characters and TalkBack
    can append a role.
    """
    position = 0
    for utterance in heard:
        if position == len(expected):
            break
        if matches_prefix(utterance, expected[position]):
            position += 1
    return position == len(expected)


def _talkback_hears(driver: Any, platform: str, talkback: TalkBackLog, expected: Sequence[str]) -> None:
    """Arm the sequence and wait until TalkBack read [expected] in order."""
    talkback.mark()
    _run_sequence(driver, platform)

    try:
        wait_until(
            lambda: _heard_in_order(talkback.since_mark(), expected),
            f"TalkBack to read {' > '.join(expected)}",
            timeout_s=SEQUENCE_TIMEOUT_S,
        )
    except AssertionError as error:
        raise AssertionError(f"{error}; heard since the mark: {talkback.since_mark()}") from error


def _voiceover_hears(driver: Any, platform: str, expected: Sequence[str]) -> None:
    """Arm the sequence, turn VoiceOver on, and wait until it read [expected] in order."""
    _run_sequence(driver, platform)
    heard: list[str] = []
    polls: list[tuple[float, str | None]] = []

    with VoiceOver(driver) as voiceover:
        started = time.monotonic()

        def read_in_order() -> bool:
            utterance = voiceover.current()
            polls.append((round(time.monotonic() - started, 2), utterance))
            if utterance and (not heard or heard[-1] != utterance):
                heard.append(utterance)
            return _heard_in_order(heard, expected)

        try:
            wait_until(
                read_in_order,
                f"VoiceOver to read {' > '.join(expected)}",
                timeout_s=SEQUENCE_TIMEOUT_S,
            )
        except AssertionError as error:
            raise AssertionError(f"{error}; current() polls (seconds, speech): {polls}") from error


@pytest.mark.android
@pytest.mark.level2
@pytest.mark.talkback_avd
@pytest.mark.parametrize("fixture_id", PROGRESS_FIXTURES)
def test_talkback_hears_the_start_each_result_and_the_start_again_on_retry(
    driver: Any, platform: str, app_id: str, talkback: TalkBackLog, fixture_id: str
) -> None:
    _open(driver, platform, app_id, fixture_id)
    _talkback_hears(driver, platform, talkback, PROGRESS_SEQUENCE)


@pytest.mark.android
@pytest.mark.level2
@pytest.mark.talkback_avd
def test_talkback_reads_loading_more_when_the_row_shows(
    driver: Any, platform: str, app_id: str, talkback: TalkBackLog
) -> None:
    _open(driver, platform, app_id, "feedback/loading_more")
    _talkback_hears(driver, platform, talkback, LOADING_MORE_SEQUENCE)


@pytest.mark.ios
@pytest.mark.level2
@pytest.mark.parametrize("fixture_id", PROGRESS_FIXTURES)
def test_voiceover_hears_the_start_each_result_and_the_start_again_on_retry(
    driver: Any, platform: str, app_id: str, fixture_id: str
) -> None:
    _open(driver, platform, app_id, fixture_id)
    _voiceover_hears(driver, platform, PROGRESS_SEQUENCE)


@pytest.mark.ios
@pytest.mark.level2
def test_voiceover_reads_loading_more_when_the_row_shows(
    driver: Any, platform: str, app_id: str
) -> None:
    _open(driver, platform, app_id, "feedback/loading_more")
    _voiceover_hears(driver, platform, LOADING_MORE_SEQUENCE)
