"""A screen reader speaks an alert that appears after its screen opened, once, and none at the first build.

Drives the `feedback/alert_later` and `feedback/alert_first` fixtures. `alert_later` shows its
alert on `Show alert`, or 10 s after `Run sequence`; `alert_first` has the alert on the screen at
the first build.

On iOS, with VoiceOver on, an Appium touch does not reach the app, so the later alert is armed
with `Run sequence` before `VoiceOver(driver)` enters and the fixture's timer does the rest.
`mobile: voiceOverCurrentSpeech` holds the last utterance only, so the polls are collapsed to
the changes and the alert is counted among them.

On the web, Flutter speaks through the engine's announcement elements: `flt-announcement-assertive`
for a warning or an error, `flt-announcement-polite` for an info or a success. Their text is
cleared soon after it is set, so a recorder installed before the page loads keeps every string
each element held. One fixture id per kind draws the later alert, so the web legs prove that a
warning and an error speak on the assertive channel, an info and a success on the polite one, and
that an alert at the first build is silent.
"""

from __future__ import annotations

from typing import Any

import pytest

from stratum_e2e.android.talkback import TalkBackLog
from stratum_e2e.fixtures import open_fixture, open_fixture_and_wait
from stratum_e2e.ios.voiceover import VoiceOver, matches_prefix
from stratum_e2e.locate import NODE_NOT_FOUND, by_label, click, is_displayed
from stratum_e2e.waits import wait_until, wait_until_held
from stratum_e2e.web import snapshot as web_snapshot
from stratum_e2e.web.session import accessibility_snapshot

SHOW_LABEL = "Show alert"
SEQUENCE_LABEL = "Run sequence"
# The kind word, title, and description the fixture's alert reads in English.
ALERT_SPEECH = "Warning, Sync stopped, The last sync did not finish."
# TalkBack can add a role to what it reads, so it is matched on the description.
ALERT_DESCRIPTION = "The last sync did not finish."
# 10 s timer plus room for the reader to come up.
ARMED_TIMEOUT_S = 30
# Installed before the route loads: records the live region and the text of every change the
# engine's announcement elements see, so an announcement the engine clears again still leaves its
# words to read. Text shown elsewhere on the page is never recorded.
_RECORD_ANNOUNCEMENTS = """
window.__stratumAnnouncements = [];
new MutationObserver((mutations) => {
  for (const m of mutations) {
    const node = m.target.nodeType === 1 ? m.target : m.target.parentElement;
    const region = node && node.closest('flt-announcement-assertive, flt-announcement-polite');
    if (!region || !region.textContent) continue;
    window.__stratumAnnouncements.push({
      live: region.localName.replace('flt-announcement-', ''),
      text: region.textContent,
    });
  }
}).observe(document, {subtree: true, childList: true, characterData: true});
"""
# How long a reader must stay quiet, or stay at one reading, to count as settled.
SETTLE_S = 4


def _open(driver: Any, platform: str, app_id: str, fixture_id: str) -> None:
    open_fixture_and_wait(
        driver,
        platform,
        app_id,
        fixture_id,
        lambda: is_displayed(by_label(driver, platform, SHOW_LABEL, exact=True), platform),
        f"the {SHOW_LABEL!r} button on screen",
    )


def _talkback_readings(talkback: TalkBackLog) -> int:
    return sum(ALERT_DESCRIPTION in utterance for utterance in talkback.since_mark())


def _changes(polls: list[str | None]) -> list[str]:
    """The utterances of [polls] with each repeat of the previous one dropped."""
    heard: list[str] = []
    for utterance in polls:
        if utterance and (not heard or heard[-1] != utterance):
            heard.append(utterance)
    return heard


def _voiceover_readings(heard: list[str]) -> int:
    return sum(matches_prefix(utterance, ALERT_SPEECH) for utterance in heard)


@pytest.mark.android
@pytest.mark.level2
@pytest.mark.talkback_avd
def test_talkback_speaks_a_later_alert_once(
    driver: Any, platform: str, app_id: str, talkback: TalkBackLog
) -> None:
    _open(driver, platform, app_id, "feedback/alert_later")
    talkback.mark()
    click(by_label(driver, platform, SHOW_LABEL, exact=True), platform)

    wait_until(
        lambda: _talkback_readings(talkback) >= 1,
        "TalkBack to read the later alert",
        timeout_s=ARMED_TIMEOUT_S,
    )
    wait_until_held(
        lambda: _talkback_readings(talkback) == 1,
        "TalkBack to read the later alert exactly once",
        hold_s=SETTLE_S,
    )


@pytest.mark.android
@pytest.mark.level2
@pytest.mark.talkback_avd
def test_talkback_stays_silent_for_an_alert_present_at_the_first_build(
    driver: Any, platform: str, app_id: str, talkback: TalkBackLog
) -> None:
    talkback.mark()
    _open(driver, platform, app_id, "feedback/alert_first")

    wait_until_held(
        lambda: _talkback_readings(talkback) == 0,
        "TalkBack to stay silent for the alert on the screen at the first build",
        hold_s=SETTLE_S,
    )


@pytest.mark.ios
@pytest.mark.level2
def test_voiceover_speaks_a_later_alert_once(
    driver: Any, platform: str, app_id: str
) -> None:
    _open(driver, platform, app_id, "feedback/alert_later")
    click(by_label(driver, platform, SEQUENCE_LABEL, exact=True), platform)
    polls: list[str | None] = []

    with VoiceOver(driver) as voiceover:

        def poll() -> list[str]:
            polls.append(voiceover.current())
            return _changes(polls)

        wait_until(
            lambda: _voiceover_readings(poll()) >= 1,
            "VoiceOver to read the later alert",
            timeout_s=ARMED_TIMEOUT_S,
        )
        wait_until_held(
            lambda: _voiceover_readings(poll()) == 1,
            "VoiceOver to read the later alert exactly once",
            hold_s=SETTLE_S,
        )


@pytest.mark.ios
@pytest.mark.level2
def test_voiceover_stays_silent_for_an_alert_present_at_the_first_build(
    driver: Any, platform: str, app_id: str
) -> None:
    polls: list[str | None] = []

    # VoiceOver is on before the cold start: an announcement of the first build would be spoken
    # while the app launches, and one made before VoiceOver came up could never be heard.
    with VoiceOver(driver) as voiceover:
        _open(driver, platform, app_id, "feedback/alert_first")

        def poll() -> list[str]:
            polls.append(voiceover.current())
            return _changes(polls)

        wait_until_held(
            lambda: _voiceover_readings(poll()) == 0,
            "VoiceOver to stay silent for the alert on the screen at the first build",
            hold_s=SETTLE_S,
        )


def _web_alert_announcements(page: Any) -> list[dict[str, str]]:
    """The announcements the engine made that carry the alert's description, in order."""
    heard: list[dict[str, str]] = page.evaluate("window.__stratumAnnouncements")
    return [entry for entry in heard if ALERT_DESCRIPTION in entry["text"]]


@pytest.mark.web
@pytest.mark.level1
@pytest.mark.parametrize(
    ("fixture_id", "channel"),
    [
        ("feedback/alert_later", "assertive"),
        ("feedback/alert_later_error", "assertive"),
        ("feedback/alert_later_info", "polite"),
        ("feedback/alert_later_success", "polite"),
    ],
    ids=["warning", "error", "info", "success"],
)
def test_web_speaks_a_later_alert_once_on_its_channel(
    driver: Any, platform: str, app_id: str, fixture_id: str, channel: str
) -> None:
    page = driver
    page.add_init_script(_RECORD_ANNOUNCEMENTS)
    open_fixture(page, platform, app_id, fixture_id)
    page.get_by_role("button", name=SHOW_LABEL, exact=True).click(timeout=1_000)

    wait_until(
        lambda: len(_web_alert_announcements(page)) >= 1,
        "the engine to announce the later alert",
        catch=NODE_NOT_FOUND,
    )
    wait_until_held(
        lambda: [entry["live"] for entry in _web_alert_announcements(page)] == [channel],
        f"the alert to be announced once, on the {channel} channel",
        hold_s=SETTLE_S,
        catch=NODE_NOT_FOUND,
    )


@pytest.mark.web
@pytest.mark.level1
def test_web_stays_silent_for_an_alert_present_at_the_first_build(
    driver: Any, platform: str, app_id: str
) -> None:
    page = driver
    page.add_init_script(_RECORD_ANNOUNCEMENTS)
    open_fixture(page, platform, app_id, "feedback/alert_first")

    wait_until(
        lambda: _web_alert_on_page(page),
        "the alert on the screen at the first build",
        catch=NODE_NOT_FOUND,
    )
    wait_until_held(
        lambda: not _web_alert_announcements(page),
        "the engine to stay silent for the alert on the screen at the first build",
        hold_s=SETTLE_S,
        catch=NODE_NOT_FOUND,
    )


def _web_alert_on_page(page: Any) -> bool:
    return any(
        ALERT_DESCRIPTION in text for text in web_snapshot.texts(accessibility_snapshot(page))
    )
