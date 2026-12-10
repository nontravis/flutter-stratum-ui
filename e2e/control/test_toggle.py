"""The browser reads a toggle as a switch that is on or off, says "Partly on" and "Saving", and the keys switch it once.

Drives the `control/toggle` fixture: three toggles in Tab order. `Dark mode` is off and the app
switches it, `Notifications` holds the mixed value, and `Auto save` is on and loading. Two lines echo
the app: `Dark mode is <on|off>`, and `Auto save changes: <n>`, the number of changes the loading toggle
reported, which stays 0. The leg reads each line by its semantics identifier: the ARIA snapshot joins
the two adjacent text nodes into one line.

Flutter web puts a toggle on an element with the ARIA role `switch`, and the ARIA snapshot prints its
name and a `checked` flag while it is on. The name carries the value the toggle reads, "Partly on" or
"Saving", after the setting's name. The keys come from inside the browser, not from a physical keyboard.
"""

from __future__ import annotations

from typing import Any

import pytest

from stratum_e2e.fixtures import open_fixture
from stratum_e2e.locate import NODE_NOT_FOUND, by_id, label_of
from stratum_e2e.waits import wait_until
from stratum_e2e.web import snapshot as web_snapshot
from stratum_e2e.web.session import accessibility_snapshot, focused_name, settle_frames

FIXTURE_ID = "control/toggle"
SWITCH_LABEL = "Dark mode"
MIXED_LABEL = "Notifications"
LOADING_LABEL = "Auto save"
SWITCH_ECHO = "Dark mode is"
LOADING_ECHO = "Auto save changes:"
SWITCH_ECHO_ID = "control.toggle.switched"
LOADING_ECHO_ID = "control.toggle.loading_changes"
PARTLY_ON = "Partly on"
SAVING = "Saving"
SWITCH_ROLE = "switch"
CHECKED_FLAG = "checked"


def _toggle(page: Any, label: str) -> web_snapshot.SnapshotNode | None:
    """Return the switch node whose name starts with [label], or `None` when the page has none."""
    for node in web_snapshot.nodes(accessibility_snapshot(page)):
        if node.role == SWITCH_ROLE and node.name.startswith(label):
            return node
    return None


def _echo(page: Any, platform: str, identifier: str, prefix: str) -> str:
    """Return the text after [prefix] on the echo line with semantics id [identifier]."""
    return label_of(by_id(page, platform, identifier), platform).removeprefix(prefix).strip()


def _is_on(page: Any, label: str) -> bool:
    node = _toggle(page, label)
    return node is not None and CHECKED_FLAG in node.flags


def _tab_to(page: Any, stops: int) -> None:
    for _ in range(stops):
        page.keyboard.press("Tab")
        settle_frames(page)


@pytest.mark.web
@pytest.mark.level1
def test_a_toggle_reads_as_a_switch_that_is_off_and_then_on(
    driver: Any, platform: str, app_id: str
) -> None:
    page = driver
    open_fixture(page, platform, app_id, FIXTURE_ID)

    wait_until(
        lambda: _toggle(page, SWITCH_LABEL) is not None and not _is_on(page, SWITCH_LABEL),
        f"{SWITCH_LABEL!r} to read as a switch that is off",
    )

    _tab_to(page, 1)
    page.keyboard.press("Space")
    wait_until(lambda: _is_on(page, SWITCH_LABEL), f"{SWITCH_LABEL!r} to read as a switch that is on")


@pytest.mark.web
@pytest.mark.level1
def test_a_mixed_toggle_reads_partly_on_as_its_value(
    driver: Any, platform: str, app_id: str
) -> None:
    page = driver
    open_fixture(page, platform, app_id, FIXTURE_ID)

    wait_until(
        lambda: (node := _toggle(page, MIXED_LABEL)) is not None and PARTLY_ON in node.name,
        f"{MIXED_LABEL!r} to read {PARTLY_ON!r} as its value",
    )


@pytest.mark.web
@pytest.mark.level1
def test_a_loading_toggle_reads_saving_as_its_value_and_activation_does_not_change_it(
    driver: Any, platform: str, app_id: str
) -> None:
    page = driver
    open_fixture(page, platform, app_id, FIXTURE_ID)
    wait_until(
        lambda: (node := _toggle(page, LOADING_LABEL)) is not None and SAVING in node.name,
        f"{LOADING_LABEL!r} to read {SAVING!r} as its value",
    )

    _tab_to(page, 3)
    assert focused_name(page).startswith(LOADING_LABEL), "the third Tab stop is not the loading toggle"
    page.keyboard.press("Space")
    settle_frames(page)
    page.keyboard.press("Enter")
    settle_frames(page)

    assert _echo(page, platform, LOADING_ECHO_ID, LOADING_ECHO) == "0", "a loading toggle reported a change"
    assert _is_on(page, LOADING_LABEL), "a loading toggle lost its on value"


@pytest.mark.web
@pytest.mark.level1
def test_space_switches_a_focused_toggle_exactly_once(
    driver: Any, platform: str, app_id: str
) -> None:
    page = driver
    open_fixture(page, platform, app_id, FIXTURE_ID)

    _tab_to(page, 1)
    assert focused_name(page).startswith(SWITCH_LABEL), "the first Tab stop is not the switching toggle"
    wait_until(
        lambda: _echo(page, platform, SWITCH_ECHO_ID, SWITCH_ECHO) == "off",
        "the echo line to read that dark mode is off",
        catch=NODE_NOT_FOUND,
    )
    page.keyboard.press("Space")
    wait_until(
        lambda: _echo(page, platform, SWITCH_ECHO_ID, SWITCH_ECHO) == "on",
        "the echo line to read that dark mode is on",
        catch=NODE_NOT_FOUND,
    )

    settle_frames(page)
    assert _echo(page, platform, SWITCH_ECHO_ID, SWITCH_ECHO) == "on", "one Space switched the toggle more than once"
