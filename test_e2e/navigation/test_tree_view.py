"""A browser's accessibility tree reads a tree row's level, position, and open state, and the keyboard opens it.

Drives the `navigation/tree_view` fixture: a closed folder `Documents` with two files, and a
file `Pictures`. The folder row reads `Documents, level 1, 1 of 2, Collapsed`; the line
`Open rows: <ids>` shows which rows are open.

A user presses Tab to enter the tree and the right arrow to open the folder: the folder row
reads `Expanded`, its files appear as `Invoices, level 2, 1 of 2` and `Receipts, level 2, 2 of 2`,
and the line reads `Open rows: docs`. The left arrow closes it again.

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

FIXTURE_ID = "navigation/tree_view"
CLOSED_FOLDER = "Documents, level 1, 1 of 2, Collapsed"
OPEN_FOLDER = "Documents, level 1, 1 of 2, Expanded"
FIRST_FILE = "Invoices, level 2, 1 of 2"
SECOND_FILE = "Receipts, level 2, 2 of 2"
OPEN_ID = "navigation.tree_view.open"
OPEN_PREFIX = "Open rows:"


def _texts(page: Any) -> list[str]:
    return web_snapshot.texts(accessibility_snapshot(page))


def _line(page: Any, platform: str, identifier: str, prefix: str) -> str:
    """Return the text after [prefix] in the status line with semantics id [identifier]."""
    return label_of(by_id(page, platform, identifier), platform).removeprefix(prefix).strip()


@pytest.mark.web
@pytest.mark.level1
def test_the_arrows_open_and_close_a_row_that_reads_its_level_position_and_state(
    driver: Any, platform: str, app_id: str
) -> None:
    page = driver
    open_fixture(page, platform, app_id, FIXTURE_ID)
    wait_until(
        lambda: CLOSED_FOLDER in _texts(page),
        f"the folder row reads {CLOSED_FOLDER!r}",
        catch=NODE_NOT_FOUND,
    )
    assert FIRST_FILE not in _texts(page), "the files are hidden while the folder is closed"

    settle_frames(page)
    page.keyboard.press("Tab")
    page.keyboard.press("ArrowRight")
    wait_until(
        lambda: OPEN_FOLDER in _texts(page) and _line(page, platform, OPEN_ID, OPEN_PREFIX) == "docs",
        f"the right arrow opens the folder: it reads {OPEN_FOLDER!r} and the line reads 'docs'",
        catch=NODE_NOT_FOUND,
    )
    texts = _texts(page)
    assert FIRST_FILE in texts and SECOND_FILE in texts, "the open folder shows both files with their level and position"

    page.keyboard.press("ArrowLeft")
    wait_until(
        lambda: CLOSED_FOLDER in _texts(page) and _line(page, platform, OPEN_ID, OPEN_PREFIX) == "",
        f"the left arrow closes the folder: it reads {CLOSED_FOLDER!r} again",
        catch=NODE_NOT_FOUND,
    )
