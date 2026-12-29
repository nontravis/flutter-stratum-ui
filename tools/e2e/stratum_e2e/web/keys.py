"""Keys a Playwright press cannot send, or sends unlike a keyboard."""

from __future__ import annotations

from playwright.sync_api import Page

from stratum_e2e.web.browsers import browser_engine

# A real Option+T on a Mac: Alt goes down, T arrives as the key "†" with text "†" and keyCode 84, then both release.
OPTION_T_CDP_EVENTS = (
    {"type": "rawKeyDown", "key": "Alt", "code": "AltLeft", "windowsVirtualKeyCode": 18, "location": 1, "modifiers": 1},
    {"type": "keyDown", "key": "†", "code": "KeyT", "text": "†", "windowsVirtualKeyCode": 84, "modifiers": 1},
    {"type": "keyUp", "key": "†", "code": "KeyT", "windowsVirtualKeyCode": 84, "modifiers": 1},
    {"type": "keyUp", "key": "Alt", "code": "AltLeft", "windowsVirtualKeyCode": 18, "location": 1, "modifiers": 0},
)

# Flutter's range input has room for one step each way, so every one of its keys moves it by one.
_LATE_CANCEL_SCRIPT = """(() => {
  const STEPS = {
    ArrowRight: 'stepUp', ArrowUp: 'stepUp', PageUp: 'stepUp', End: 'stepUp',
    ArrowLeft: 'stepDown', ArrowDown: 'stepDown', PageDown: 'stepDown', Home: 'stepDown',
  };
  window.addEventListener('keydown', (event) => {
    const input = event.target;
    const step = STEPS[event.key];
    if (!step || input.type !== 'range' || event.altKey || event.ctrlKey || event.metaKey) return;
    let cancelledByApp = false;
    event.preventDefault();
    event.preventDefault = () => { cancelledByApp = true; };
    setTimeout(() => {
      if (cancelledByApp || input.disabled) return;
      const before = input.value;
      input[step]();
      if (input.value === before) return;
      input.dispatchEvent(new Event('input', {bubbles: true}));
      input.dispatchEvent(new Event('change', {bubbles: true}));
    });
  }, true);
})()"""


def wait_for_the_app_to_cancel_slider_keys(page: Page) -> None:
    """Make a slider key in [page] move the browser's own range input only when the app leaves the key alone.

    Call it on a Firefox page before it loads the app.
    """
    # WORKAROUND: Playwright's Firefox runs no microtask between the listeners of an injected key, and
    # Flutter cancels a key in one, so the range input moves before the cancel. A real key does not.
    # Remove when test_one_arrow_key_is_one_step of the split divider passes on Firefox without this script.
    page.add_init_script(_LATE_CANCEL_SCRIPT)


def press_option_t(page: Page) -> bool:
    """Press Option+T in [page]; return whether a typed "†" was offered to the page.

    Chromium takes the Mac key events through CDP `Input.dispatchKeyEvent`, text included, so
    the page sees what a Mac keyboard sends and returns `True`. Any other engine gets
    `Alt+KeyT` from Playwright, which sends no text with Alt, and returns `False`: a
    "†" cannot appear there, so a field that stays unchanged proves nothing about typing.
    """
    if browser_engine(page) == "chromium":
        session = page.context.new_cdp_session(page)
        for event in OPTION_T_CDP_EVENTS:
            session.send("Input.dispatchKeyEvent", event)
        return True
    page.keyboard.press("Alt+KeyT")
    return False
