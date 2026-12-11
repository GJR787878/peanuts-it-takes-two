#!/usr/bin/env python3
"""Regenerates android/app/src/main/java/dev/peanuts/ui/Zh.java from
android/app/src/main/assets/zh.tsv (the editable table: English<TAB>Chinese).

    python3 scripts/gen_zh.py [<peanuts check out>]

The table is a plain Java map so no Context is needed at the call sites; a string
that is not in it stays English rather than going blank.
"""
import pathlib
import re
import sys

ROOT = pathlib.Path(sys.argv[1] if len(sys.argv) > 1 else '.').resolve()
TSV = ROOT / 'android/app/src/main/assets/zh.tsv'
OUT = ROOT / 'android/app/src/main/java/dev/peanuts/ui/Zh.java'


def unescape(s):
    def one(m):
        g = m.group(1)
        if g.startswith('u'):
            return chr(int(g[1:], 16))
        return {'n': '\n', 't': '\t', 'r': '\r', '"': '"', '\\': '\\'}[g]
    return re.sub(r'\\(u[0-9a-fA-F]{4}|n|t|r|"|\\)', one, s)


def jesc(s):
    return s.replace('\\', '\\\\').replace('"', '\\"').replace('\n', '\\n').replace('\t', '\\t').replace('\r', '\\r')


rows = []
seen = set()
for line in TSV.read_text(encoding='utf-8').splitlines():
    if not line.strip() or line.startswith('#'):
        continue
    parts = line.split('\t')
    if len(parts) != 2:
        continue
    key = unescape(parts[0])
    if key in seen:
        continue
    seen.add(key)
    rows.append((key, unescape(parts[1])))

out = [
    'package dev.peanuts.ui;', '',
    'import java.util.HashMap;', 'import java.util.Map;', '',
    "/** PEANUTS: the app's Chinese strings (assets/zh.tsv is the editable copy, scripts/gen_zh.py generates this file).",
    ' *  A string that is not in the table falls through unchanged. */',
    'public final class Zh {',
    '    private Zh() {}', '',
    '    public static CharSequence t(CharSequence s) {',
    '        if (s == null) return null;',
    '        String v = TABLE.get(s.toString());',
    '        return v != null ? v : s;',
    '    }', '',
    '    public static String t(String s) {',
    '        if (s == null) return null;',
    '        String v = TABLE.get(s);',
    '        return v != null ? v : s;',
    '    }', '',
    '    /** The English a Chinese string came from: Settings places its rows by their English titles, so the',
    '     *  text it reads back from a row (already Chinese) is turned back before it looks the row up. */',
    '    public static String en(String s) {',
    '        if (s == null) return null;',
    '        String v = EN.get(s);',
    '        return v != null ? v : s;',
    '    }', '',
    '    private static final Map<String, String> TABLE = new HashMap<>();',
    '    private static final Map<String, String> EN = new HashMap<>();', '',
    '    private static void put(String k, String v) {',
    '        TABLE.put(k, v);',
    '        EN.putIfAbsent(v, k);',
    '    }', '',
    '    static {',
]
out += [f'        put("{jesc(k)}", "{jesc(v)}");' for k, v in rows]
out += ['    }', '}', '']
OUT.write_text('\n'.join(out), encoding='utf-8')
print(f'{len(rows)} entries -> {OUT.relative_to(ROOT)}')
