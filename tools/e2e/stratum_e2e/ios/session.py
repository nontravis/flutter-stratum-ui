"""iOS XCUITest session capabilities and simulator app install."""

from __future__ import annotations

import json
import subprocess
from pathlib import Path

from stratum_e2e.paths import E2E_ROOT

WDA_TIMEOUT_MS = 600_000  # a cold WebDriverAgent build takes about 2 minutes
WDA_DERIVED_DATA = E2E_ROOT / ".wda-derived"
# The round saves the device log between a test and the session's end, with no Appium command; on a loaded
# machine that passed the default 60 s, and Appium had ended the session before it was quit.
NEW_COMMAND_TIMEOUT_S = 300


def _simulator_version(udid: str) -> str | None:
    """Return the iOS version of simulator [udid], as `27.0`; None when [udid] is no simulator.

    Raises subprocess.CalledProcessError when simctl exits non-zero.
    """
    listed = subprocess.run(
        ["xcrun", "simctl", "list", "devices", "-j"], check=True, capture_output=True, text=True
    )
    for runtime, devices in json.loads(listed.stdout)["devices"].items():
        if any(device["udid"] == udid for device in devices):
            return runtime.rsplit(".", 1)[-1].removeprefix("iOS-").replace("-", ".")
    return None


def ios_capabilities(
    udid: str, bundle_id: str, derived_data: Path, wda_port: int
) -> dict[str, object]:
    """Return XCUITest capabilities for [udid] that reuse a built WebDriverAgent.

    `platformVersion` is the simulator's own; a real device goes without, and the driver reads it.
    The driver gates its VoiceOver commands on iOS 27.
    A fixed [derived_data] folder keeps the WebDriverAgent build between sessions, and
    `noReset` keeps the installed app, which `fixtures.open_fixture` launches itself.
    """
    version = _simulator_version(udid)
    return {
        **({"appium:platformVersion": version} if version else {}),
        "platformName": "iOS",
        "appium:automationName": "XCUITest",
        "appium:udid": udid,
        "appium:bundleId": bundle_id,
        "appium:noReset": True,
        "appium:newCommandTimeout": NEW_COMMAND_TIMEOUT_S,
        "appium:wdaLocalPort": wda_port,
        "appium:wdaLaunchTimeout": WDA_TIMEOUT_MS,
        "appium:wdaConnectionTimeout": WDA_TIMEOUT_MS,
        "appium:derivedDataPath": str(derived_data),
    }


def install_app(udid: str, app: Path) -> None:
    """Install the [app] bundle on simulator [udid], replacing any installed copy.

    Raises subprocess.CalledProcessError when simctl exits non-zero.
    """
    subprocess.run(["xcrun", "simctl", "install", udid, str(app)], check=True)
