"""Marker-driven platform selection for e2e tests."""

from __future__ import annotations

import itertools
import re
from typing import TYPE_CHECKING

import pytest
from _pytest.mark.expression import Expression

from stratum_e2e.android.adb import DEDICATED_AVDS, dedicated_avds

if TYPE_CHECKING:
    from stratum_e2e.round.catalog import Target

PLATFORMS = frozenset({"android", "ios", "macos", "web"})


_HOST_VOICEOVER_MARKER = "level2_host"
_PROBE_MARKER = "deep_link_probe"
_NAME = re.compile(r"[\w:+\-.\[\]]+")


def names_marker(markexpr: str, marker: str) -> bool:
    """Return whether the `-m` expression [markexpr] can select an item only because it carries [marker].

    Evaluates the expression with pytest's own parser over every combination of the other names it mentions:
    true when some item selected with [marker] is no longer selected once [marker] is removed. A malformed
    expression raises `pytest.UsageError`, as pytest's own `-m` check does.
    """
    try:
        expression = Expression.compile(markexpr)
    except SyntaxError as error:
        raise pytest.UsageError(f"Wrong expression passed to '-m': {markexpr}: {error}") from error
    others = sorted(set(_NAME.findall(markexpr)) - {marker, "and", "or", "not"})
    for bits in itertools.product((False, True), repeat=len(others)):
        carried = {name for name, bit in zip(others, bits) if bit}
        if expression.evaluate(lambda name, **_: name in carried | {marker}) and not expression.evaluate(
            lambda name, **_: name in carried
        ):
            return True
    return False


_PROBE_SELECTED = pytest.StashKey[bool]()


def probe_selected(config: pytest.Config) -> bool:
    """Return whether this session's `-m` expression names the deep link probe, computed once per session."""
    cached = config.stash.get(_PROBE_SELECTED, None)
    if cached is None:
        cached = names_marker(str(config.getoption("markexpr") or ""), _PROBE_MARKER)
        config.stash[_PROBE_SELECTED] = cached
    return cached


def skip_reason(
    markers: set[str], platform: str | None, *, host_voiceover: bool = False, deep_link_probe: bool = False
) -> str | None:
    """Return why an e2e item skips for [platform], or None when it runs.

    A test runs only when --platform names one of its platform markers; a
    platform marker with no --platform also skips, so no e2e test ever runs
    against a host nobody selected. A `perf` item always skips here: it runs
    only in a device round (`runs_e2e`), so a command-line `-m` that replaces
    the default `not perf` never starts the perf build on the legacy path. A
    `level2_host` item starts VoiceOver on this Mac, so it skips unless
    [host_voiceover] (`--host-voiceover`) opts in, whatever `-m` selects. A `deep_link_probe` item needs its own
    build, so it skips unless [deep_link_probe] says the `-m` expression names it (`names_marker`).
    """
    if "perf" in markers:
        return "perf runs only in a device round"
    if _HOST_VOICEOVER_MARKER in markers and not host_voiceover:
        return "level2_host runs only with --host-voiceover"
    if _PROBE_MARKER in markers and not deep_link_probe:
        return "deep_link_probe runs only with -m deep_link_probe"
    if platform is None:
        return "no --platform given"
    if platform not in markers:
        return f"not marked {platform}"
    return None


def runs_e2e(
    target: Target, markers: set[str], *, host_voiceover: bool = False, deep_link_probe: bool = False
) -> bool:
    """Return whether the round target [target] runs an e2e item carrying [markers].

    A target runs the items marked for its own platform. A `perf` item runs on the macOS target only. On Android a
    dedicated AVD runs only the items whose markers map to it (`DEDICATED_AVD_BY_MARKER`), and a shared Android
    target runs only the items carrying no dedicated marker.
    A `level2_host` item runs only when [host_voiceover] (`--host-voiceover`) opts in, and a `deep_link_probe` item
    only when [deep_link_probe] is set, as in `skip_reason`.
    A target with `e2e = false` runs none.
    """
    if not target.e2e:
        return False
    if _HOST_VOICEOVER_MARKER in markers and not host_voiceover:
        return False
    if _PROBE_MARKER in markers and not deep_link_probe:
        return False
    if "perf" in markers:
        return target.platform == "macos"
    if target.platform not in markers:
        return False
    if target.platform != "android":
        return True
    wanted = dedicated_avds(markers)
    if target.avd in DEDICATED_AVDS:
        return wanted == {target.avd}
    return not wanted
