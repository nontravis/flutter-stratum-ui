"""The browser reads a comment's author as a heading and its like button as a toggle that turns on once.

Drives the `control/comment` fixture: one comment by `Jane Cooper` with a like and a dislike button, and a
line that echoes the reaction the app holds, `Reaction: none`, `Reaction: like`, or `Reaction: dislike`. The
leg reads the echo line by its semantics identifier: the ARIA snapshot joins adjacent text nodes into one line.

Flutter web puts a toggled button on an element whose ARIA snapshot prints a `checked` or `pressed` flag while it
is on; the leg accepts either, since that is the fact the screen reader needs. The keys come from inside the
browser, not from a physical keyboard.
"""

from __future__ import annotations

from typing import Any

import pytest

from stratum_e2e.fixtures import open_fixture
from stratum_e2e.locate import NODE_NOT_FOUND, by_id, label_of
from stratum_e2e.waits import wait_until
from stratum_e2e.web import snapshot as web_snapshot
from stratum_e2e.web.session import accessibility_snapshot, focused_name, settle_frames

FIXTURE_ID = "control/comment"
AUTHOR = "Jane Cooper"
LIKE_LABEL = "Like Jane Cooper's comment"
DISLIKE_LABEL = "Dislike Jane Cooper's comment"
ECHO_ID = "control.comment.reaction"
ECHO_PREFIX = "Reaction:"
HEADING_ROLE = "heading"
ON_FLAGS = ("checked", "pressed")


def _node(page: Any, name_prefix: str, role: str | None = None) -> web_snapshot.SnapshotNode | None:
    """Return the first node whose name starts with [name_prefix], of [role] when given, else `None`."""
    for node in web_snapshot.nodes(accessibility_snapshot(page)):
        if node.name.startswith(name_prefix) and (role is None or node.role == role):
            return node
    return None


def _is_on(page: Any, name_prefix: str) -> bool:
    node = _node(page, name_prefix)
    return node is not None and any(flag in node.flags for flag in ON_FLAGS)


def _echo(page: Any, platform: str) -> str:
    """Return the reaction the echo line reads."""
    return label_of(by_id(page, platform, ECHO_ID), platform).removeprefix(ECHO_PREFIX).strip()


def _tab_to(page: Any, stops: int) -> None:
    for _ in range(stops):
        page.keyboard.press("Tab")
        settle_frames(page)


@pytest.mark.web
@pytest.mark.level1
def test_the_author_reads_as_a_heading(driver: Any, platform: str, app_id: str) -> None:
    page = driver
    open_fixture(page, platform, app_id, FIXTURE_ID)

    wait_until(
        lambda: _node(page, AUTHOR, HEADING_ROLE) is not None,
        f"{AUTHOR!r} to read as a heading",
    )


@pytest.mark.web
@pytest.mark.level1
def test_a_like_reads_as_a_toggle_that_turns_on_and_off_with_space(
    driver: Any, platform: str, app_id: str
) -> None:
    page = driver
    open_fixture(page, platform, app_id, FIXTURE_ID)

    wait_until(
        lambda: _node(page, LIKE_LABEL) is not None and not _is_on(page, LIKE_LABEL),
        "the like button to read as a toggle that is off",
    )
    _tab_to(page, 1)
    assert focused_name(page).startswith(LIKE_LABEL), "the first Tab stop is not the like button"
    page.keyboard.press("Space")
    wait_until(lambda: _is_on(page, LIKE_LABEL), "the like button to read as a toggle that is on")
    wait_until(
        lambda: _echo(page, platform) == "like",
        "the echo line to read that the reaction is like",
        catch=NODE_NOT_FOUND,
    )

    page.keyboard.press("Space")
    wait_until(lambda: not _is_on(page, LIKE_LABEL), "the like button to read as a toggle that is off again")


@pytest.mark.web
@pytest.mark.level1
def test_only_one_of_like_and_dislike_reads_on(driver: Any, platform: str, app_id: str) -> None:
    page = driver
    open_fixture(page, platform, app_id, FIXTURE_ID)

    _tab_to(page, 1)
    page.keyboard.press("Space")
    wait_until(lambda: _is_on(page, LIKE_LABEL), "the like button to read as a toggle that is on")
    _tab_to(page, 1)
    assert focused_name(page).startswith(DISLIKE_LABEL), "the second Tab stop is not the dislike button"
    page.keyboard.press("Space")
    wait_until(lambda: _is_on(page, DISLIKE_LABEL), "the dislike button to read as a toggle that is on")
    wait_until(lambda: not _is_on(page, LIKE_LABEL), "the like button to read as a toggle that is off")
