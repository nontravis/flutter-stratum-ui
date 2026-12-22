"""A cold start from a link opens the linked page after the splash on iOS.

The test drives the deep link probe app (`apps/test_app/lib/deep_link_probe.dart`), not a fixture, so
it is out of default runs: build the probe, then select it with `-m deep_link_probe`. The probe
holds its first frame for about 1 s, then shows a go_router app; the link opens `item 7`.
"""

from __future__ import annotations

from typing import Any

import pytest

from stratum_e2e.fixtures import OPEN_WAIT_TIMEOUT_S
from stratum_e2e.locate import NODE_NOT_FOUND, by_id, is_displayed
from stratum_e2e.waits import wait_until

# The probe registers this scheme; the empty host keeps the whole path in the URL's path.
LINK = "stratumtest:///item/7"
# The semantics id of the linked page's text (`item 7`).
ITEM_ID = "deep_link_probe.item"
# The line the iOS engine logs when a launch from a URL gets no first frame in time.
FIRST_FRAME_TIMEOUT_LINE = "Timeout waiting for first frame when launching a URL."


@pytest.mark.ios
@pytest.mark.level1
@pytest.mark.deep_link_probe
def test_cold_start_from_a_link_opens_the_linked_page_after_the_splash(
    driver: Any, platform: str, app_id: str
) -> None:
    driver.terminate_app(app_id)
    driver.execute_script("mobile: deepLink", {"url": LINK, "bundleId": app_id})

    wait_until(
        lambda: is_displayed(by_id(driver, platform, ITEM_ID), platform),
        f"the linked page {ITEM_ID!r} to show after the splash",
        timeout_s=OPEN_WAIT_TIMEOUT_S,
        catch=NODE_NOT_FOUND,
    )

    # Print, never fail on it: the line says whether the engine met its own first-frame limit. A round keeps
    # the captured output of a passing run in the item's `pytest.log` under the round directory.
    lines = [str(entry.get("message", "")) for entry in driver.get_log("syslog")]
    appeared = any(FIRST_FRAME_TIMEOUT_LINE in line for line in lines)
    print(f"first-frame timeout line {'appeared' if appeared else 'absent'}")
