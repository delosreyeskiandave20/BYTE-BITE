"""Prints the CSP hashes for the two <style> elements Flutter web adds.

The site's Content-Security-Policy allows these styles by hash instead of
'unsafe-inline' (style-src in web/vercel.json and firebase.json). Flutter
builds each stylesheet's text in StyleManager (engine source:
lib/web_ui/lib/src/engine/view_embedder/style_manager.dart), with extra
rules for Safari, Firefox, Chromium/Safari autofill and Edge, so each
stylesheet has four versions. The text below matches Flutter 3.47.

After a Flutter upgrade, compare that file with the strings here, update
them if they changed, run this script, and put the printed hashes in both
style-src lists. To check a live page, run this in the browser console and
compare with the output:

  const h = async t => 'sha256-' + btoa(String.fromCharCode(...new Uint8Array(
    await crypto.subtle.digest('SHA-256', new TextEncoder().encode(t)))));
  const root = document.querySelector('flt-glass-pane').shadowRoot;
  [await h(document.getElementById('flt-text-editing-stylesheet').textContent),
   await h(root.getElementById('flt-internals-stylesheet').textContent)]

Usage: python scripts/csp_style_hashes.py
"""
import base64
import hashlib

FONT = 'normal normal 14px sans-serif'


def stylesheet_versions(p):
    """The text of one stylesheet in each browser, for selector prefix p."""
    base = (
        f'{p} flt-scene-host {{  font: {FONT};}}'
        f'{p} flt-semantics input[type=range] {{  appearance: none;  -webkit-appearance: none;'
        '  width: 100%;  position: absolute;  border: none;  top: 0;  right: 0;  bottom: 0;  left: 0;}'
        f'{p} input::selection {{  background-color: transparent;}}'
        f'{p} textarea::selection {{  background-color: transparent;}}'
        f'{p} flt-semantics input,{p} flt-semantics textarea,{p} flt-semantics [contentEditable="true"] {{'
        '  caret-color: transparent;}'
        f'{p} .flt-text-editing::placeholder {{  opacity: 0;}}'
        f'{p}:focus {{ outline: rgb(0, 0, 0) none 0px;}}'
    )
    safari = (
        f'{p} * {{  -webkit-tap-highlight-color: transparent;}}'
        f'{p} flt-semantics input[type=range]::-webkit-slider-thumb {{  -webkit-appearance: none;}}'
    )
    firefox = f'{p} flt-paragraph,{p} flt-span {{  line-height: 100%;}}'
    autofill = (
        f'{p} .transparentTextEditing:-webkit-autofill,'
        f'{p} .transparentTextEditing:-webkit-autofill:hover,'
        f'{p} .transparentTextEditing:-webkit-autofill:focus,'
        f'{p} .transparentTextEditing:-webkit-autofill:active {{  opacity: 0 !important;}}'
    )
    edge = f'{p} input::-ms-reveal {{  display: none;}}'
    return {
        'Chrome': base + autofill,
        'Edge': base + autofill + edge,
        'Safari': base + safari + autofill,
        'Firefox': base + firefox,
    }


def csp_hash(text):
    digest = hashlib.sha256(text.encode('utf-8')).digest()
    return "'sha256-" + base64.b64encode(digest).decode() + "'"


if __name__ == '__main__':
    hashes = []
    # flt-text-editing-stylesheet uses the prefix 'flutter-view';
    # flt-internals-stylesheet, inside the shadow root, uses none.
    for prefix, name in [('flutter-view', 'page'), ('', 'shadow root')]:
        for browser, text in stylesheet_versions(prefix).items():
            hashes.append(csp_hash(text))
            print(f'{name:12} {browser:8} {hashes[-1]}')
    print()
    print("style-src 'self' " + ' '.join(hashes) + ' https://fonts.googleapis.com')
