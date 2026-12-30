"""The open media viewer shows its own controls only, and nothing behind it takes focus.

Drives the `display/media_viewer` fixture. The page holds `Page control`, `page taps`,
`Open viewer`, `Open files` and `Open documents`; the open viewer is one modal route named `Media viewer`, with the built-in
`Close` button among its controls. The buttons carry no id, so every step finds one by its
label. The OS tree drops the page's nodes while the viewer is open. The web snapshot also
names the modal node; the other readers expose no route name, so they prove the modal by its
`Close` control and the missing page nodes.

`Open files` opens it on a video file's mark and a cannot-preview card, with a `Keep` action
that ends in a `Kept` Toast and a `Delete` that asks first. One walk per platform proves the
OS tree reads the file pages, the outcome, and the prompt that covers the viewer.

`Open documents` opens it on a text file that loads for a moment and a document of two
pages, and a second walk proves the OS tree reads the text and the page phrase.

A level-1 read of the OS tree rather than a spoken test: the risk is the trap and the name,
which the tree shows; a spoken pass would add device time and no new fact.
"""

from __future__ import annotations

from typing import Any

import pytest

from stratum_e2e.android.keyboard_focus import focus_label, tab_to_first_label
from stratum_e2e.android.tree import labels as android_labels
from stratum_e2e.android.uhid_keyboard import KEY_TAB, UhidKeyboard
from stratum_e2e.fixtures import open_fixture
from stratum_e2e.ios import tree as ios_tree
from stratum_e2e.locate import by_label, click
from stratum_e2e.macos import tree as mac_tree
from stratum_e2e.waits import wait_until
from stratum_e2e.web import snapshot as web_snapshot
from stratum_e2e.web.session import accessibility_snapshot

FIXTURE_ID = "display/media_viewer"
OPEN_VIEWER = "Open viewer"
VIEWER_NAME = "Media viewer"
CLOSE = "Close"
# What the page's nodes read; the viewer's own words never start with these.
PAGE_WORDS = (
    "Page control",
    "page taps",
    "Open viewer",
    "Open files",
    "Open documents",
)
OPEN_FILES = "Open files"
OPEN_DOCUMENTS = "Open documents"
TEXT = "The boat leaves at nine"
# The thumbnail of the second item. A tap where `Next` stands does nothing, since the
# side buttons show only for a mouse, the keyboard, or a screen reader.
SECOND_ITEM = "File 2 of 2"
CARD_FILE = "backup.zip"
KEEP = "Keep"
KEPT = "Kept"
DELETE = "Delete"
CANCEL = "Cancel"
DELETE_PROMPT = "Delete this item?"
WAIT_TIMEOUT_S = 10
# More Tab presses than the viewer has controls on a phone, so a leak to the page shows.
TABS = 12


def _labels(driver: Any, platform: str) -> list[str]:
    """The labels the OS tree exposes right now, in tree order."""
    if platform == "ios":
        return ios_tree.labels(driver.page_source)
    if platform == "macos":
        return mac_tree.texts(driver.page_source)
    if platform == "web":
        return web_snapshot.texts(accessibility_snapshot(driver))
    return android_labels(driver.page_source)


def _open_viewer(
    driver: Any, platform: str, app_id: str, opener: str = OPEN_VIEWER
) -> None:
    """Cold-start the fixture, press `opener` and wait until the viewer's close button shows."""
    open_fixture(driver, platform, app_id, FIXTURE_ID)
    wait_until(
        lambda: opener in _labels(driver, platform),
        f"the page's {opener} button",
        timeout_s=WAIT_TIMEOUT_S,
    )
    click(by_label(driver, platform, opener), platform)
    wait_until(
        lambda: CLOSE in _labels(driver, platform),
        "the viewer's Close button",
        timeout_s=WAIT_TIMEOUT_S,
    )


def _assert_modal_only(driver: Any, platform: str) -> None:
    """Fail when the viewer's Close is missing or a page node is still in the tree."""
    labels = _labels(driver, platform)
    assert CLOSE in labels, f"no {CLOSE!r} node: {labels}"
    page_labels = [label for label in labels if label.startswith(PAGE_WORDS)]
    assert not page_labels, f"page nodes still in the tree: {page_labels}"


@pytest.mark.android
@pytest.mark.level1
def test_os_tree_holds_only_the_viewer_controls_and_tab_never_lands_on_the_page(
    driver: Any, platform: str, app_id: str, keyboard: UhidKeyboard
) -> None:
    _open_viewer(driver, platform, app_id)
    _assert_modal_only(driver, platform)

    def press_tab() -> None:
        keyboard.press(KEY_TAB)

    tab_to_first_label(driver, press_tab, CLOSE)
    for _ in range(TABS):
        press_tab()
        wait_until(
            lambda: focus_label(driver) is not None,
            "keyboard focus on a labeled node after a Tab",
            timeout_s=WAIT_TIMEOUT_S,
        )
        focused = focus_label(driver)
        assert focused is not None and not focused.startswith(PAGE_WORDS), focused


@pytest.mark.ios
@pytest.mark.level1
def test_ios_tree_holds_only_the_viewer_controls(
    driver: Any, platform: str, app_id: str
) -> None:
    _open_viewer(driver, platform, app_id)

    _assert_modal_only(driver, platform)


@pytest.mark.macos
@pytest.mark.level1
def test_macos_tree_holds_only_the_viewer_controls(
    driver: Any, platform: str, app_id: str
) -> None:
    _open_viewer(driver, platform, app_id)

    _assert_modal_only(driver, platform)


@pytest.mark.web
@pytest.mark.level1
def test_web_snapshot_names_the_viewer_and_holds_no_page_node(
    driver: Any, platform: str, app_id: str
) -> None:
    _open_viewer(driver, platform, app_id)

    _assert_modal_only(driver, platform)
    names = [node.name for node in web_snapshot.nodes(accessibility_snapshot(driver))]
    assert VIEWER_NAME in names, names


def _wait_for_text(driver: Any, platform: str, text: str) -> None:
    """Wait until a node of the OS tree reads `text`, alone or within a longer label."""
    wait_until(
        lambda: any(text in label for label in _labels(driver, platform)),
        f"a node that reads {text!r}",
        timeout_s=WAIT_TIMEOUT_S,
    )


@pytest.mark.android
@pytest.mark.ios
@pytest.mark.macos
@pytest.mark.web
@pytest.mark.level1
def test_os_tree_reads_the_file_pages_the_action_outcome_and_the_delete_prompt(
    driver: Any, platform: str, app_id: str
) -> None:
    _open_viewer(driver, platform, app_id, opener=OPEN_FILES)
    _wait_for_text(driver, platform, "File 1 of 2")

    click(by_label(driver, platform, KEEP), platform)
    _wait_for_text(driver, platform, KEPT)

    click(by_label(driver, platform, DELETE), platform)
    _wait_for_text(driver, platform, DELETE_PROMPT)
    labels = _labels(driver, platform)
    assert CANCEL in labels, labels
    assert KEEP not in labels, f"the viewer is still in the tree: {labels}"

    # The prompt's title holds the word too.
    click(by_label(driver, platform, DELETE, exact=True), platform)
    _wait_for_text(driver, platform, "File 1 of 1")
    _wait_for_text(driver, platform, CARD_FILE)


@pytest.mark.android
@pytest.mark.ios
@pytest.mark.macos
@pytest.mark.web
@pytest.mark.level1
def test_os_tree_reads_the_words_of_a_text_file_and_the_pages_of_a_document(
    driver: Any, platform: str, app_id: str
) -> None:
    _open_viewer(driver, platform, app_id, opener=OPEN_DOCUMENTS)
    _wait_for_text(driver, platform, TEXT)

    click(by_label(driver, platform, SECOND_ITEM), platform)
    _wait_for_text(driver, platform, "Page 1 of 2")
