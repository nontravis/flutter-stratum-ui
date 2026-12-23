"""An alert modal reads as an alert dialog named by its title, then its description.

Drives the `feedback/alert_modal` fixture. Its page holds `Open alert`, which opens the alert at
once, and `Run sequence`, which opens it 10 s later.

TalkBack and VoiceOver get the timed open: the reader's own speech for the click is over before
the dialog opens, so what follows belongs to the dialog. On iOS an Appium touch does not reach
the app while VoiceOver is on, so the alert is armed before `VoiceOver(driver)` enters.
"""

from __future__ import annotations

from typing import Any

import pytest

from stratum_e2e.android.talkback import TalkBackLog
from stratum_e2e.fixtures import open_fixture_and_wait
from stratum_e2e.ios.voiceover import VoiceOver
from stratum_e2e.locate import NODE_NOT_FOUND, by_label, click, is_displayed
from stratum_e2e.waits import wait_until, wait_until_held
from stratum_e2e.web import snapshot as web_snapshot
from stratum_e2e.web.session import accessibility_snapshot

FIXTURE_ID = "feedback/alert_modal"
OPEN_LABEL = "Open alert"
SEQUENCE_LABEL = "Run sequence"
TITLE = "Delete this file?"
DESCRIPTION = "You cannot undo this."
NAME = f"{TITLE}, {DESCRIPTION}"
PAGE_WORDS = (OPEN_LABEL, SEQUENCE_LABEL)
# 10 s timer plus room for the reader to come up.
ARMED_TIMEOUT_S = 30
# How long a reader must keep saying nothing about the page.
SETTLE_S = 4


def _open_page(driver: Any, platform: str, app_id: str) -> None:
    open_fixture_and_wait(
        driver,
        platform,
        app_id,
        FIXTURE_ID,
        lambda: is_displayed(by_label(driver, platform, OPEN_LABEL, exact=True), platform),
        f"the {OPEN_LABEL!r} button on screen",
    )


def _assert_title_then_description(heard: list[str]) -> None:
    """The first reading of the title is followed by the description, with no page word after it."""
    first = next(i for i, utterance in enumerate(heard) if TITLE in utterance)
    speech = " ".join(heard[first:])
    assert speech.find(DESCRIPTION) > speech.find(TITLE), heard
    assert not [text for text in heard[first:] if text.startswith(PAGE_WORDS)], heard


@pytest.mark.android
@pytest.mark.level2
@pytest.mark.talkback_avd
def test_talkback_speaks_the_title_before_the_description_on_open(
    driver: Any, platform: str, app_id: str, talkback: TalkBackLog
) -> None:
    _open_page(driver, platform, app_id)
    click(by_label(driver, platform, SEQUENCE_LABEL, exact=True), platform)
    talkback.mark()

    wait_until(
        lambda: any(DESCRIPTION in utterance for utterance in talkback.since_mark()),
        "TalkBack to read the alert's description",
        timeout_s=ARMED_TIMEOUT_S,
    )
    wait_until_held(
        lambda: not [text for text in talkback.since_mark() if text.startswith(PAGE_WORDS)],
        "TalkBack to speak no page word",
        hold_s=SETTLE_S,
    )
    _assert_title_then_description(talkback.since_mark())


@pytest.mark.ios
@pytest.mark.level2
def test_voiceover_speaks_the_title_before_the_description_on_open(
    driver: Any, platform: str, app_id: str
) -> None:
    _open_page(driver, platform, app_id)
    click(by_label(driver, platform, SEQUENCE_LABEL, exact=True), platform)
    heard: list[str] = []

    with VoiceOver(driver) as voiceover:

        def poll() -> list[str]:
            utterance = voiceover.current()
            if utterance and (not heard or heard[-1] != utterance):
                heard.append(utterance)
            return heard

        wait_until(
            lambda: any(DESCRIPTION in utterance for utterance in poll()),
            "VoiceOver to read the alert's description",
            timeout_s=ARMED_TIMEOUT_S,
        )
        wait_until_held(
            lambda: not poll()[-1].startswith(PAGE_WORDS),
            "VoiceOver to stay off the page",
            hold_s=SETTLE_S,
        )

    _assert_title_then_description(heard)


@pytest.mark.web
@pytest.mark.level1
def test_web_tree_holds_one_alert_dialog_named_by_title_and_description(
    driver: Any, platform: str, app_id: str
) -> None:
    _open_page(driver, platform, app_id)
    click(by_label(driver, platform, OPEN_LABEL, exact=True), platform)

    def dialogs() -> list[str]:
        snapshot = web_snapshot.nodes(accessibility_snapshot(driver))
        return [node.name for node in snapshot if node.role == "alertdialog"]

    wait_until(lambda: dialogs() == [NAME], "one alertdialog with its name", catch=NODE_NOT_FOUND)
