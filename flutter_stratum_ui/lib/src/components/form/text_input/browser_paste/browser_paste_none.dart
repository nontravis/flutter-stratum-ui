/// Off the web no page sends paste events, so there is nothing to stop.
void Function() listenToBrowserPaste(void Function(String text) onPaste) =>
    () {};
