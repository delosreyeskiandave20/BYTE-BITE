"""Copies the Firebase JS SDK into web/firebasejs/<version>/ for self-hosting.

MotoScan loads Firebase from its own site instead of www.gstatic.com, so
every script it runs comes from 'self' and ZAP reports no suspicious
comments in third-party files. This script downloads the five bundles
FlutterFire uses, points their imports at the local firebase-app.js and
removes comments, keeping license notices (Apache 2.0 requires them).

Run it after upgrading the Firebase packages, with the version that
firebase_core_web expects (supportedFirebaseJsSdkVersion), then set the
same version in web/firebase-init.js:

  python scripts/vendor_firebase.py 13.1.0
"""
import pathlib
import re
import sys
import urllib.request

BUNDLES = ['app', 'auth', 'firestore-pipelines', 'storage', 'app-check']
ROOT = pathlib.Path(__file__).resolve().parent.parent


def strip_comments(src):
    """Removes JavaScript comments, keeping /*! ... */ and @license blocks.

    Walks the code so that quotes, template literals and regular
    expressions are never mistaken for comments. A removed comment that
    spanned lines leaves a newline, so automatic semicolons still apply.
    """
    out = []
    i, n = 0, len(src)
    braces = []  # one entry per open template ${ ... }: brace depth inside it
    last = ''  # last significant character outside comments and strings

    def regex_allowed():
        if not last:
            return True
        if last in '(,=:[!&|?{};+-*%<>~^':
            return True
        tail = ''.join(out[-12:]).rstrip()
        return re.search(r'(?:^|[^\w$])(return|typeof|instanceof|in|of|new|delete|void|throw|case|do|else|yield|await)$', tail) is not None

    def read_template(j):
        """Copies a template literal from src[j] (just after the backtick)."""
        while j < n:
            c = src[j]
            if c == '\\':
                out.append(src[j:j + 2]); j += 2
            elif c == '`':
                out.append(c); return j + 1, True
            elif c == '$' and j + 1 < n and src[j + 1] == '{':
                out.append('${'); braces.append(0); return j + 2, False
            else:
                out.append(c); j += 1
        raise ValueError('unterminated template literal')

    while i < n:
        c = src[i]
        two = src[i:i + 2]
        if two == '//':
            j = src.find('\n', i)
            i = n if j < 0 else j
        elif two == '/*':
            j = src.find('*/', i + 2)
            if j < 0:
                raise ValueError('unterminated comment')
            comment = src[i:j + 2]
            if comment.startswith('/*!') or '@license' in comment:
                out.append(comment)
            else:
                out.append('\n' if '\n' in comment else ' ')
            i = j + 2
        elif c in '\'"':
            j = i + 1
            while j < n and src[j] != c:
                j += 2 if src[j] == '\\' else 1
            out.append(src[i:j + 1]); i = j + 1; last = c
        elif c == '`':
            out.append(c)
            i, done = read_template(i + 1)
            last = '`'
        elif c == '/' and regex_allowed():
            j, in_class = i + 1, False
            while j < n:
                ch = src[j]
                if ch == '\\':
                    j += 2; continue
                if ch == '[':
                    in_class = True
                elif ch == ']':
                    in_class = False
                elif ch == '/' and not in_class:
                    break
                elif ch == '\n':
                    raise ValueError(f'regex literal broken at offset {i}')
                j += 1
            j += 1
            while j < n and (src[j].isalnum() or src[j] == '_'):
                j += 1
            out.append(src[i:j]); i = j; last = '/'
        elif c == '{' and braces:
            braces[-1] += 1; out.append(c); i += 1; last = c
        elif c == '}' and braces:
            if braces[-1] == 0:
                braces.pop(); out.append(c)
                i, done = read_template(i + 1)
                last = '`'
            else:
                braces[-1] -= 1; out.append(c); i += 1; last = c
        else:
            out.append(c)
            if not c.isspace():
                last = c
            i += 1
    return ''.join(out)


def main():
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    version = sys.argv[1]
    remote = f'https://www.gstatic.com/firebasejs/{version}/'
    target = ROOT / 'web' / 'firebasejs' / version
    target.mkdir(parents=True, exist_ok=True)
    for name in BUNDLES:
        file = f'firebase-{name}.js'
        with urllib.request.urlopen(remote + file) as response:
            src = response.read().decode('utf-8')
        src = src.replace(f'"{remote}firebase-app.js"', '"./firebase-app.js"')
        # The bundles may name their own address in strings (for logging);
        # only an import of it would still load code from gstatic.
        if re.search(r'(from|import)\s*\(?\s*["\']' + re.escape(remote), src):
            sys.exit(f'{file} still imports from {remote}: check its imports.')
        out = strip_comments(src)
        (target / file).write_text(out, encoding='utf-8', newline='\n')
        print(f'{file}: {len(src)} -> {len(out)} bytes')


if __name__ == '__main__':
    main()
