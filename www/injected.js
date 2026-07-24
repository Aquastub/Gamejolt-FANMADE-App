/*
  Injected at runtime into the live gamejolt.com page — this is NOT part of
  GameJolt's own code, it runs on top of it (see android-snippets/
  SiteWebViewClient.java and ios-snippets/MainViewController.swift).

  WHY THIS EXISTS: at phone widths, GameJolt's own navbar renders
  <div class="navbar-center"><div class="-search"></div></div> — completely
  empty. Their search widget isn't hidden with CSS at that width, it simply
  never mounts there, so no stylesheet override can "reveal" it (there's
  nothing to reveal). This script instead builds a small, self-contained
  search box and drops it into that empty container, submitting to
  GameJolt's own public search page — the same target their homepage's
  JSON-LD SearchAction advertises: /search?q={search_term_string}.

  Because GameJolt is a client-rendered SPA (content mounts/unmounts as the
  user navigates without full page loads), a MutationObserver keeps
  re-checking and re-inserts the box whenever the container is empty again.
  If GameJolt's own widget IS present (e.g. at wider widths, or if they
  change their mobile behavior later), this script detects that and leaves
  it alone.
*/

(function () {
  var STYLE_ID = 'gj-wrapper-search-style';
  var FORM_CLASS = 'gj-wrapper-search-fallback';

  var css =
    '.' + FORM_CLASS + ' {' +
    '  display: flex; align-items: center; flex: 1 1 auto;' +
    '  max-width: 480px; margin: 0 8px;' +
    '}' +
    '.' + FORM_CLASS + ' input {' +
    '  width: 100%; min-width: 0; box-sizing: border-box;' +
    '  padding: 6px 12px; border-radius: 6px; border: 1px solid #444;' +
    '  background: #201d27; color: #e9e6f0; font-size: 14px;' +
    '}' +
    '.' + FORM_CLASS + ' input::placeholder { color: #7b7883; }' +
    '.navbar-center { flex: 1 1 auto !important; min-width: 0 !important; }';

  function ensureStyle() {
    if (document.getElementById(STYLE_ID)) return;
    var style = document.createElement('style');
    style.id = STYLE_ID;
    style.textContent = css;
    document.head.appendChild(style);
  }

  function ensureSearchBox() {
    var container = document.querySelector('.navbar-center .-search');
    if (!container) return; // navbar not mounted yet, or markup changed

    if (container.querySelector('.' + FORM_CLASS)) return; // already added
    if (container.children.length > 0) return; // GameJolt's own widget is present — leave it alone

    var form = document.createElement('form');
    form.className = FORM_CLASS;
    form.action = '/search';
    form.method = 'GET';

    var input = document.createElement('input');
    input.type = 'search';
    input.name = 'q';
    input.placeholder = 'Search GameJolt';
    input.autocomplete = 'off';

    form.appendChild(input);
    container.appendChild(form);
  }

  function run() {
    ensureStyle();
    ensureSearchBox();
  }

  run();

  var observer = new MutationObserver(run);
  observer.observe(document.documentElement, { childList: true, subtree: true });
})();
