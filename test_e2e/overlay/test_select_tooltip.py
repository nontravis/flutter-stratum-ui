"""Select tooltip on Android: the row is one named group of buttons, each with a 48 dp touch target.

Drives the `overlay/select_tooltip` fixture: a plain selectable area `Selectable area text` built
the way an app builds one. A touch long-press on its text selects a word and opens the row of
actions. The OS tree must then hold one group named `Text actions` whose descendants are the
action buttons, and each button's node must span at least 48 dp tall and wide, although the bar
draws it 32 dp tall.
"""

from __future__ import annotations

import xml.etree.ElementTree as ET
from typing import Any

import pytest

from stratum_e2e.android.tree import bounds, node_label
from stratum_e2e.fixtures import open_fixture_and_wait
from stratum_e2e.locate import NODE_NOT_FOUND, by_label, is_displayed
from stratum_e2e.waits import wait_until

FIXTURE_ID = "overlay/select_tooltip"
AREA_LABEL = "Selectable area text"
GROUP_LABEL = "Text actions"
COPY_LABEL = "Copy"
SELECT_ALL_LABEL = "Select all"
# A selectable area holds no editable text, so the row draws only these two actions, in this order.
ROW_ACTIONS = [COPY_LABEL, SELECT_ALL_LABEL]
BUTTON_CLASS = "android.widget.Button"
TOUCH_TARGET_DP = 48
BASE_DPI = 160
PIXEL_TOLERANCE = 1
WAIT_TIMEOUT_S = 10


def _open_row(driver: Any, platform: str, app_id: str) -> None:
    """Cold-start the fixture and long-press the area's text until the row's group is in the tree."""
    open_fixture_and_wait(
        driver,
        platform,
        app_id,
        FIXTURE_ID,
        lambda: is_displayed(by_label(driver, platform, AREA_LABEL), platform),
        f"the {AREA_LABEL!r} text on screen",
    )
    driver.execute_script(
        "mobile: longClickGesture",
        {"elementId": by_label(driver, platform, AREA_LABEL).id},
    )
    wait_until(
        lambda: _group(driver) is not None,
        f"the {GROUP_LABEL!r} group in the OS tree",
        timeout_s=WAIT_TIMEOUT_S,
        catch=NODE_NOT_FOUND,
    )


def _group(driver: Any) -> ET.Element | None:
    """The node named by the row's label, or `None` while the row is not in the tree."""
    root = ET.fromstring(driver.page_source.encode("utf-8"))
    for node in root.iter():
        if node.get("content-desc") == GROUP_LABEL:
            return node
    return None


def _buttons(group: ET.Element) -> list[ET.Element]:
    """The labeled nodes inside [group], in tree order."""
    return [node for node in group.iter() if node is not group and node_label(node)]


@pytest.mark.android
@pytest.mark.level1
def test_row_semantics_on_android_is_one_named_group_of_buttons(
    driver: Any, platform: str, app_id: str
) -> None:
    _open_row(driver, platform, app_id)

    nodes = _buttons(_group(driver))

    assert [node_label(node) for node in nodes] == ROW_ACTIONS
    not_buttons = [
        (node_label(node), node.get("class"), node.get("clickable"))
        for node in nodes
        if node.get("class") != BUTTON_CLASS or node.get("clickable") != "true"
    ]
    assert not not_buttons, f"nodes in the group that are no clickable {BUTTON_CLASS}: {not_buttons}"


@pytest.mark.android
@pytest.mark.level1
def test_row_button_bounds_on_android_reach_the_touch_target(
    driver: Any, platform: str, app_id: str
) -> None:
    _open_row(driver, platform, app_id)
    scale = driver.get_display_density() / BASE_DPI
    minimum = TOUCH_TARGET_DP * scale - PIXEL_TOLERANCE

    sizes = {}
    for node in _buttons(_group(driver)):
        left, top, right, bottom = bounds(dict(node.attrib))
        sizes[node_label(node)] = (right - left, bottom - top)

    assert sizes, "the row holds no button"
    too_small = {
        label: size for label, size in sizes.items() if min(size) < minimum
    }
    assert not too_small, (
        f"buttons under {TOUCH_TARGET_DP} dp ({minimum:.0f} px): {too_small}"
    )
