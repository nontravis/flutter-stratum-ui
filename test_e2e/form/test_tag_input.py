"""The browser reads a tag input as its label, each tag, then one text field, and speaks each outcome once.

Drives the `form/tag_input` fixture: a tag input named `Emails` that starts with the tags `a` and `b`
and keeps the list its `onChanged` hands back.

Flutter web puts the typing field on an `<input>` named by the label, and each tag and its remove
button in the page's accessibility tree, so the tree's order is the order a screen reader walks.
Flutter speaks through the engine's announcement elements (`flt-announcement-assertive`,
`flt-announcement-polite`); their text is cleared soon after it is set, so a recorder installed
before the page loads keeps every string each element held. The keys come from inside the browser,
not from a soft keyboard: which keys a finger presses there is a device fact this leg does not reach.
Before the first key each leg proves the framework reads typed text (a positive control): a probe
character must reach the field and Backspace must take it away.
"""

from __future__ import annotations

from typing import Any

import pytest

from stratum_e2e.fixtures import open_fixture
from stratum_e2e.locate import NODE_NOT_FOUND
from stratum_e2e.waits import wait_until, wait_until_held
from stratum_e2e.web import snapshot as web_snapshot
from stratum_e2e.web.session import accessibility_snapshot, field_text, settle_frames

FIXTURE_ID = "form/tag_input"
FIELD_LABEL = "Emails"
TAGS = ("a", "b")
NEW_TAG = "c"
PROBE = "x"
# The character the input keeps while it holds no typed text, so a Backspace on it reaches the framework.
SENTINEL = "\u200b"
ADDED_ANNOUNCEMENT = f"Added {NEW_TAG}"
SELECTED_ANNOUNCEMENT = f"{TAGS[-1]}, press Backspace to remove"
# How long the engine must stay quiet after an announcement to count as having spoken it once.
SETTLE_S = 4
_INPUT_SELECTOR = f'input[aria-label="{FIELD_LABEL}"]'
# Installed before the route loads: records the text of every change the engine's announcement
# elements see. Text shown elsewhere on the page is never recorded.
_RECORD_ANNOUNCEMENTS = """
window.__stratumAnnouncements = [];
new MutationObserver((mutations) => {
  for (const m of mutations) {
    const node = m.target.nodeType === 1 ? m.target : m.target.parentElement;
    const region = node && node.closest('flt-announcement-assertive, flt-announcement-polite');
    if (!region || !region.textContent) continue;
    window.__stratumAnnouncements.push(region.textContent);
  }
}).observe(document, {subtree: true, childList: true, characterData: true});
"""


def _typed(page: Any) -> str:
    """Return the text the field holds, without the character it keeps while empty."""
    return field_text(page, FIELD_LABEL).replace(SENTINEL, "")


def _announcements(page: Any) -> list[str]:
    heard: list[str] = page.evaluate("window.__stratumAnnouncements")
    return heard


def _open_and_focus(page: Any, platform: str, app_id: str, *, record: bool = False) -> None:
    """Open the fixture, click the field, and prove the framework reads typed text."""
    if record:
        page.add_init_script(_RECORD_ANNOUNCEMENTS)
    open_fixture(page, platform, app_id, FIXTURE_ID)
    page.get_by_label(FIELD_LABEL, exact=True).click(timeout=1_000)
    settle_frames(page)
    page.keyboard.type(PROBE)
    wait_until(
        lambda: _typed(page) == PROBE,
        f"the framework reads the probe {PROBE!r}",
        catch=NODE_NOT_FOUND,
    )
    page.keyboard.press("Backspace")
    wait_until(
        lambda: _typed(page) == "",
        "Backspace takes the probe away",
        catch=NODE_NOT_FOUND,
    )


def _wait_tag_on_page(page: Any, tag: str) -> None:
    wait_until(
        lambda: tag in web_snapshot.texts(accessibility_snapshot(page)),
        f"the tag {tag!r} on the page",
        catch=NODE_NOT_FOUND,
    )


def _commit_new_tag(page: Any) -> None:
    page.keyboard.type(NEW_TAG)
    wait_until(
        lambda: _typed(page) == NEW_TAG,
        f"the field holds {NEW_TAG!r}",
        catch=NODE_NOT_FOUND,
    )
    page.keyboard.press("Enter")


@pytest.mark.web
@pytest.mark.level1
def test_browser_reads_the_label_each_tag_then_one_text_field(
    driver: Any, platform: str, app_id: str
) -> None:
    page = driver
    open_fixture(page, platform, app_id, FIXTURE_ID)
    expected = [name for tag in TAGS for name in (tag, f"Remove {tag}")]

    def _reading_order() -> list[str]:
        nodes = web_snapshot.nodes(accessibility_snapshot(page))
        return [
            f"field:{node.name}" if node.role == "textbox" else (node.name or node.text)
            for node in nodes
            if node.role == "textbox" or (node.name or node.text) in expected
        ]

    wait_until(
        lambda: _reading_order() == [*expected, f"field:{FIELD_LABEL}"],
        "each tag with its remove button, then the one text field, in reading order",
        catch=NODE_NOT_FOUND,
    )
    assert page.locator(_INPUT_SELECTOR).count() == 1, (
        f"the tag input has no single `<input>` named `{FIELD_LABEL}`, so the browser reads no one text field"
    )


@pytest.mark.web
@pytest.mark.level1
def test_typing_a_value_and_pressing_enter_commits_it_as_a_tag(
    driver: Any, platform: str, app_id: str
) -> None:
    page = driver
    _open_and_focus(page, platform, app_id)
    _commit_new_tag(page)
    _wait_tag_on_page(page, NEW_TAG)
    wait_until(
        lambda: _typed(page) == "",
        "the field empties once the tag is committed",
        catch=NODE_NOT_FOUND,
    )


@pytest.mark.web
@pytest.mark.level1
def test_one_committed_tag_hands_the_engine_one_announcement(
    driver: Any, platform: str, app_id: str
) -> None:
    page = driver
    _open_and_focus(page, platform, app_id, record=True)
    _commit_new_tag(page)

    wait_until(
        lambda: len(_announcements(page)) >= 1,
        "the engine to announce the committed tag",
        catch=NODE_NOT_FOUND,
    )
    wait_until_held(
        lambda: _announcements(page) == [ADDED_ANNOUNCEMENT],
        f"the engine to announce {ADDED_ANNOUNCEMENT!r} once",
        hold_s=SETTLE_S,
        catch=NODE_NOT_FOUND,
    )


@pytest.mark.web
@pytest.mark.level1
def test_backspace_on_the_empty_field_hands_the_engine_one_hint_for_the_selected_tag(
    driver: Any, platform: str, app_id: str
) -> None:
    page = driver
    _open_and_focus(page, platform, app_id, record=True)
    page.keyboard.press("Backspace")

    wait_until(
        lambda: len(_announcements(page)) >= 1,
        "the engine to announce the selected tag",
        catch=NODE_NOT_FOUND,
    )
    wait_until_held(
        lambda: _announcements(page) == [SELECTED_ANNOUNCEMENT],
        f"the engine to announce {SELECTED_ANNOUNCEMENT!r} once",
        hold_s=SETTLE_S,
        catch=NODE_NOT_FOUND,
    )
