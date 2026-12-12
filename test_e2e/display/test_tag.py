"""A screen reader hears a removed tag announced, though the app drops the tag at once.

Drives the `display/tag` fixture: one removable tag, `Jane Cooper`, whose close button is the
node `Remove Jane Cooper`. Pressing it makes the fixture take the tag out in the same frame and
show `No people picked`; the tag has announced `Removed Jane Cooper` before that, so TalkBack
still has the message to speak.

On iOS, with VoiceOver on, an Appium touch does not reach the app and the fixture has no timer
to press the button for it, so this leg runs on Android only.
"""

from __future__ import annotations

from typing import Any

import pytest

from stratum_e2e.android.talkback import TalkBackLog
from stratum_e2e.fixtures import open_fixture_and_wait
from stratum_e2e.ios.voiceover import matches_prefix
from stratum_e2e.locate import by_label, click, is_displayed
from stratum_e2e.waits import wait_until

FIXTURE_ID = "display/tag"
CLOSE_LABEL = "Remove Jane Cooper"
ANNOUNCEMENT = "Removed Jane Cooper"
# TalkBack speaks the announcement within a few seconds of the press.
SPEECH_TIMEOUT_S = 15


@pytest.mark.android
@pytest.mark.level2
@pytest.mark.talkback_avd
def test_talkback_announces_the_removed_tag_after_the_app_drops_it(
    driver: Any, platform: str, app_id: str, talkback: TalkBackLog
) -> None:
    open_fixture_and_wait(
        driver,
        platform,
        app_id,
        FIXTURE_ID,
        lambda: is_displayed(by_label(driver, platform, CLOSE_LABEL, exact=True), platform),
        f"the {CLOSE_LABEL!r} button on screen",
    )
    talkback.mark()
    click(by_label(driver, platform, CLOSE_LABEL, exact=True), platform)

    try:
        wait_until(
            lambda: any(matches_prefix(heard, ANNOUNCEMENT) for heard in talkback.since_mark()),
            f"TalkBack to read {ANNOUNCEMENT!r}",
            timeout_s=SPEECH_TIMEOUT_S,
        )
    except AssertionError as error:
        raise AssertionError(f"{error}; heard since the mark: {talkback.since_mark()}") from error
