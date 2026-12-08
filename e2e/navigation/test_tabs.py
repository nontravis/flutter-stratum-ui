"""A browser's accessibility tree reads a tab's label, position, badge, and selected state, and the arrows move it.

Drives the `navigation/tabs` fixture: a bar of `Inbox` with a counter that reads `3 unread`, `Sent`, and a
closable `Drafts`, with `Inbox` selected. A tab reads `<label>, tab <n> of 3`, `Inbox` then the badge text, and
the selected tab carries the `selected` flag. The line `Selected tab: <label>` shows which tab is selected, and
`Closed tabs: <n>` how many were closed.

A user presses Tab to enter the bar and the right arrow to select `Sent`: it carries `selected`, `Inbox` does
not, and the line reads `Selected tab: Sent`. The left arrow selects `Inbox` again. The close button of `Drafts`
is its own button, apart from the tab.

The keys come from inside the browser, not from a physical keyboard, so the leg does not prove
that a person's key press yields the same key.
"""

from __future__ import annotations

from typing import Any

import pytest

from stratum_e2e.fixtures import open_fixture
from stratum_e2e.locate import NODE_NOT_FOUND, by_id, label_of
from stratum_e2e.waits import wait_until
from stratum_e2e.web import snapshot as web_snapshot
from stratum_e2e.web.session import accessibility_snapshot, settle_frames

FIXTURE_ID = "navigation/tabs"
INBOX = "Inbox, tab 1 of 3"
SENT = "Sent, tab 2 of 3"
DRAFTS = "Drafts, tab 3 of 3"
BADGE = "3 unread"
SELECTED_ID = "navigation.tabs.selected"
SELECTED_PREFIX = "Selected tab:"


def _nodes(page: Any) -> list[web_snapshot.SnapshotNode]:
    return web_snapshot.nodes(accessibility_snapshot(page))


def _tab(page: Any, prefix: str) -> web_snapshot.SnapshotNode | None:
    """Return the tab node whose name starts with [prefix], or `None` when absent."""
    for node in _nodes(page):
        if node.role == "tab" and node.name.startswith(prefix):
            return node
    return None


def _selected(page: Any, prefix: str) -> bool:
    node = _tab(page, prefix)
    return node is not None and "selected" in node.flags


def _line(page: Any, platform: str, identifier: str, prefix: str) -> str:
    """Return the text after [prefix] in the status line with semantics id [identifier]."""
    return label_of(by_id(page, platform, identifier), platform).removeprefix(prefix).strip()


@pytest.mark.web
@pytest.mark.level1
def test_the_arrows_move_the_selected_tab_that_reads_its_position_badge_and_state(
    driver: Any, platform: str, app_id: str
) -> None:
    page = driver
    open_fixture(page, platform, app_id, FIXTURE_ID)
    wait_until(
        lambda: _selected(page, INBOX),
        f"the first tab reads {INBOX!r} and is selected",
        catch=NODE_NOT_FOUND,
    )
    inbox = _tab(page, INBOX)
    assert inbox is not None and BADGE in inbox.name, "the first tab reads its counter after the position"
    assert _tab(page, SENT) is not None and not _selected(page, SENT), "the second tab reads its position, unselected"
    assert _tab(page, DRAFTS) is not None, "the closable tab reads its position"
    assert any(node.role == "button" and node.name == "Close" for node in _nodes(page)), (
        "the close button is its own button node"
    )

    settle_frames(page)
    page.keyboard.press("Tab")
    page.keyboard.press("ArrowRight")
    wait_until(
        lambda: _selected(page, SENT) and not _selected(page, INBOX) and _line(page, platform, SELECTED_ID, SELECTED_PREFIX) == "Sent",
        "the right arrow selects Sent: it carries the selected flag and the line reads 'Sent'",
        catch=NODE_NOT_FOUND,
    )

    page.keyboard.press("ArrowLeft")
    wait_until(
        lambda: _selected(page, INBOX) and _line(page, platform, SELECTED_ID, SELECTED_PREFIX) == "Inbox",
        "the left arrow selects Inbox again",
        catch=NODE_NOT_FOUND,
    )
