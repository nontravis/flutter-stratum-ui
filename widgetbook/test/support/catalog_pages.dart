/// The catalog pages that draw only in a browser: `webview_flutter` has no
/// platform implementation on the VM, so the render test skips them.
const _browserOnlyPages = {'Utility/Web view'};

/// Whether the catalog page or story at [path] draws only in a browser.
bool needsBrowser(String path) =>
    _browserOnlyPages.any((page) => path == page || path.startsWith('$page/'));
