"""Toggle state: the OS accessibility tree reports the accordion header open or closed.

Drives the `disclosure/accordion` fixture: one self-managed section labelled `Shipping options`
that starts closed. The header is one button node; its state word (`Collapsed` or `Expanded`)
reaches the tree beside the label, so each toggle must change what the tree reports. Android
merges the state into `content-desc`; iOS and macOS keep it in `value`, apart from the label.
"""

from __future__ import annotations

from typing import Any

import pytest

from stratum_e2e.fixtures import open_fixture_and_wait
from stratum_e2e.locate import by_label, click, is_displayed
from stratum_e2e.waits import wait_until

FIXTURE_ID = "disclosure/accordion"
HEADER_LABEL = "Shipping options"
COLLAPSED = "Collapsed"
EXPANDED = "Expanded"
STATE_TIMEOUT_S = 10


def _reported(driver: Any, platform: str) -> str:
    """The text of the header node that holds its state word."""
    node = by_label(driver, platform, HEADER_LABEL)
    attribute = "content-desc" if platform == "android" else "value"
    return str(node.get_attribute(attribute))


@pytest.mark.android
@pytest.mark.ios
@pytest.mark.macos
@pytest.mark.level1
def test_os_tree_reports_the_header_collapsed_then_expanded_after_a_toggle(
    driver: Any, platform: str, app_id: str
) -> None:
    open_fixture_and_wait(
        driver,
        platform,
        app_id,
        FIXTURE_ID,
        lambda: is_displayed(by_label(driver, platform, HEADER_LABEL), platform),
        f"the {HEADER_LABEL!r} header on screen",
    )
    assert COLLAPSED in _reported(driver, platform)

    click(by_label(driver, platform, HEADER_LABEL), platform)

    wait_until(
        lambda: EXPANDED in _reported(driver, platform),
        f"the header to report {EXPANDED!r}",
        timeout_s=STATE_TIMEOUT_S,
    )

    click(by_label(driver, platform, HEADER_LABEL), platform)

    wait_until(
        lambda: COLLAPSED in _reported(driver, platform),
        f"the header to report {COLLAPSED!r} again",
        timeout_s=STATE_TIMEOUT_S,
    )
