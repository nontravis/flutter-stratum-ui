"""Select background: the chosen row's selected state reaches each OS accessibility tree.

Drives the `common/select_background` fixture: two labeled rows, `Chosen row` with a surface behind
it and `Other row` with none. Each test reads the OS tree through the harness's own parser and
checks that only the chosen row carries the platform's selected marker.
"""

from __future__ import annotations

from typing import Any

import pytest

from stratum_e2e.android.tree import labels as android_labels, labels_with
from stratum_e2e.fixtures import open_fixture
from stratum_e2e.ios import tree as ios_tree
from stratum_e2e.waits import wait_until
from stratum_e2e.web import snapshot as web_snapshot
from stratum_e2e.web.session import accessibility_snapshot

FIXTURE_ID = "common/select_background"
CHOSEN = "Chosen row"
OTHER = "Other row"
WAIT_TIMEOUT_S = 10
IOS_SELECTED_TRAIT = "Selected"
WEB_SELECTED_FLAG = "selected"


def _labels(driver: Any, platform: str) -> list[str]:
    """The labels the OS tree exposes right now, in tree order."""
    if platform == "ios":
        return ios_tree.labels(driver.page_source)
    if platform == "web":
        return web_snapshot.texts(accessibility_snapshot(driver))
    return android_labels(driver.page_source)


def _open(driver: Any, platform: str, app_id: str) -> None:
    """Cold-start the fixture and wait until both rows are in the tree."""
    open_fixture(driver, platform, app_id, FIXTURE_ID)
    wait_until(
        lambda: {CHOSEN, OTHER} <= set(_labels(driver, platform)),
        "the fixture's two rows",
        timeout_s=WAIT_TIMEOUT_S,
    )


@pytest.mark.android
@pytest.mark.level1
def test_android_tree_marks_only_the_chosen_row_selected(
    driver: Any, platform: str, app_id: str
) -> None:
    _open(driver, platform, app_id)

    selected = labels_with(driver.page_source, "selected")

    assert CHOSEN in selected, selected
    assert OTHER not in selected, selected


@pytest.mark.ios
@pytest.mark.level1
def test_ios_tree_gives_only_the_chosen_row_the_selected_trait(
    driver: Any, platform: str, app_id: str
) -> None:
    _open(driver, platform, app_id)

    nodes = ios_tree.nodes(driver.page_source)
    chosen = [node for node in nodes if node.label == CHOSEN]
    other = [node for node in nodes if node.label == OTHER]

    assert chosen and IOS_SELECTED_TRAIT in chosen[0].traits, chosen
    assert other and IOS_SELECTED_TRAIT not in other[0].traits, other


@pytest.mark.web
@pytest.mark.level1
def test_web_snapshot_flags_only_the_chosen_row_selected(
    driver: Any, platform: str, app_id: str
) -> None:
    _open(driver, platform, app_id)

    nodes = web_snapshot.nodes(accessibility_snapshot(driver))
    chosen = [node for node in nodes if CHOSEN in (node.name, node.text)]
    other = [node for node in nodes if OTHER in (node.name, node.text)]

    assert chosen and WEB_SELECTED_FLAG in chosen[0].flags, chosen
    assert other and WEB_SELECTED_FLAG not in other[0].flags, other
