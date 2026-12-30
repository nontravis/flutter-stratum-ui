"""In a browser with semantics on, a click picks the slice drawn under it, and a slice's node picks its own.

Drives the `display/chart_pie_pick` fixture: a pie of 25 and 75, and a pie of two rings, each under a
line `Picked: <label or none>`. The browser hands a click to the topmost element that takes pointers,
and Flutter lays one element over the page for each slice. Those are boxes and a slice is not, so a
click must reach the chart, which knows the angle. A widget test sends its taps past those elements.
"""

from __future__ import annotations

import math
from typing import Any

import pytest

from stratum_e2e.fixtures import open_fixture_and_wait
from stratum_e2e.locate import NODE_NOT_FOUND, by_id, by_label, label_of
from stratum_e2e.waits import wait_until
from stratum_e2e.web.session import settle_frames

FIXTURE_ID = "display/chart_pie_pick"
PICKED_PREFIX = "Picked:"
NOTHING_PICKED = "none"
WAIT_TIMEOUT_S = 10
# From the pie's center to the middle of a ring, as a share of its side.
ONE_RING = 0.45
OUTER_RING = 0.46
INNER_RING = 0.357
# Each slice with the degrees of its middle, clockwise from three o'clock, and its ring.
SLICES = {
    "one_ring": [("Quarter", 45, ONE_RING), ("Rest", 225, ONE_RING)],
    "two_rings": [
        ("Food", 90, OUTER_RING),
        ("Groceries", 45, INNER_RING),
        ("Eating out", 120.6, INNER_RING),
        ("Coffee", 165.6, INNER_RING),
        ("Travel", 234, OUTER_RING),
        ("Fuel", 212.4, INNER_RING),
        ("Train", 266.4, INNER_RING),
        ("Bills", 324, OUTER_RING),
    ],
}


def _picked(page: Any, platform: str, pie: str) -> str:
    line = by_id(page, platform, f"display.chart_pie_pick.{pie}.picked")
    return label_of(line, platform).removeprefix(PICKED_PREFIX).strip()


def _open(page: Any, platform: str, app_id: str, pie: str) -> None:
    open_fixture_and_wait(
        page,
        platform,
        app_id,
        FIXTURE_ID,
        lambda: _picked(page, platform, pie) == NOTHING_PICKED,
        f"the line `{PICKED_PREFIX} {NOTHING_PICKED}`",
    )


def _wait_for_pick(page: Any, platform: str, pie: str, label: str) -> None:
    wait_until(
        lambda: _picked(page, platform, pie) == label,
        f"the pick of {label!r}",
        timeout_s=WAIT_TIMEOUT_S,
        catch=NODE_NOT_FOUND,
    )


def _point(page: Any, platform: str, pie: str, degrees: float, radius: float) -> tuple[float, float]:
    box = by_id(page, platform, f"display.chart_pie_pick.{pie}.pie").bounding_box()
    assert box is not None
    angle = math.radians(degrees)
    return (
        box["x"] + box["width"] * (0.5 + radius * math.cos(angle)),
        box["y"] + box["height"] * (0.5 + radius * math.sin(angle)),
    )


@pytest.mark.web
@pytest.mark.level1
@pytest.mark.parametrize("pie", SLICES)
def test_a_click_in_the_middle_of_a_slice_picks_that_slice_and_one_in_the_hole_picks_nothing(
    driver: Any, platform: str, app_id: str, pie: str
) -> None:
    page = driver
    _open(page, platform, app_id, pie)
    # Without the nodes a click has nothing to land on but the chart.
    assert by_label(page, platform, SLICES[pie][0][0]).count() > 0

    picked = {}
    for label, degrees, radius in SLICES[pie]:
        page.mouse.click(*_point(page, platform, pie, degrees, radius))
        settle_frames(page)
        picked[label] = _picked(page, platform, pie)
    assert picked == {label: label for label, _, _ in SLICES[pie]}

    last = SLICES[pie][-1][0]
    page.mouse.click(*_point(page, platform, pie, 0, 0))
    settle_frames(page)
    assert _picked(page, platform, pie) == last


@pytest.mark.web
@pytest.mark.level1
@pytest.mark.parametrize("pie", SLICES)
def test_the_click_a_screen_reader_sends_to_a_slices_node_picks_that_slice(
    driver: Any, platform: str, app_id: str, pie: str
) -> None:
    page = driver
    _open(page, platform, app_id, pie)

    for label, _, _ in SLICES[pie]:
        # A part's name opens with that of its slice, whose own node comes first.
        by_label(page, platform, f"{label}, ").first.evaluate("node => node.click()")
        _wait_for_pick(page, platform, pie, label)
