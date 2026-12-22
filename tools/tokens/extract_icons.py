#!/usr/bin/env python3
"""Writes the web app's line icons into the design system.

    python3 tools/tokens/extract_icons.py path/to/ludo-game

Reads every named 24x24 icon from js/app.js and js/games/*.js (`name: '<svg ...>'` in a const) and writes
packages/design_system/lib/src/icons/game_icons.g.dart. Circles, rects and lines become path data, so the app
draws all icons in one way. The same drawing under two names is written once.
"""
import html
import re
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / 'packages/design_system/lib/src/icons/game_icons.g.dart'
# Prefixes keep names from different groups apart. ICONS are the common ones.
GROUPS = {'ICONS': '', 'MENU_IC': 'menu', 'SWI': 'swipe', 'SC_IC': 'score', 'RP_IC': 'replay', 'RS_IC': 'result',
          'TL_IC': 'cup', 'KICON': 'kind', 'WHY_ICON': 'why', 'TOAST_ICON': 'toast', 'CH': 'badge', 'SVG': 'play',
          'NCAT': 'notice'}
RESERVED = {'new', 'in', 'is', 'if', 'for', 'do', 'default', 'switch', 'case', 'with', 'this', 'super', 'class'}


def attrs(tag):
    return dict(re.findall(r'([\w-]+)="([^"]*)"', tag))


def number(x):
    return f'{float(x):g}'


def path_of(kind, a):
    f = lambda k, d=0: float(a.get(k, d))
    n = number
    if kind == 'path':
        d = a['d']
        # A path may start with a relative move. After another shape it would start from there.
        return 'M0 0' + d if d.startswith('m') else d
    if kind in ('circle', 'ellipse'):
        rx, ry = (f('r'), f('r')) if kind == 'circle' else (f('rx'), f('ry'))
        cx, cy = f('cx'), f('cy')
        return f'M{n(cx - rx)} {n(cy)}a{n(rx)} {n(ry)} 0 1 0 {n(2 * rx)} 0a{n(rx)} {n(ry)} 0 1 0 {n(-2 * rx)} 0z'
    if kind == 'rect':
        x, y, w, h, r = f('x'), f('y'), f('width'), f('height'), f('rx')
        if not r:
            return f'M{n(x)} {n(y)}h{n(w)}v{n(h)}h{n(-w)}z'
        arc = lambda dx, dy: f'a{n(r)} {n(r)} 0 0 1 {n(dx)} {n(dy)}'
        return (f'M{n(x + r)} {n(y)}h{n(w - 2 * r)}{arc(r, r)}v{n(h - 2 * r)}{arc(-r, r)}'
                f'h{n(2 * r - w)}{arc(-r, -r)}v{n(2 * r - h)}{arc(r, -r)}z')
    if kind == 'line':
        return f"M{a['x1']} {a['y1']}L{a['x2']} {a['y2']}"
    raise ValueError(kind)


def parse(svg):
    """(stroke width, stroke path, fill path), or None for a drawing with its own colours."""
    head = attrs(svg[:svg.index('>')])
    if head.get('viewBox') != '0 0 24 24':
        return None
    stroked, filled = [], []
    for kind, tag in re.findall(r'<(path|circle|ellipse|rect|line)\b([^>]*)>', svg):
        a = attrs(tag)
        fill, stroke = a.get('fill', head.get('fill', 'black')), a.get('stroke', head.get('stroke', 'none'))
        if {fill, stroke} - {'none', 'currentColor'}:
            return None
        d = path_of(kind, a)
        if fill == 'currentColor':
            filled.append(d)
        if stroke == 'currentColor':
            stroked.append(d)
    if not stroked and not filled:
        return None
    return float(head.get('stroke-width', 0)), ' '.join(stroked), ' '.join(filled), head.get('stroke-linecap') == 'round'


def main():
    web = Path(sys.argv[1])
    icons, seen = {}, {}
    for source in [web / 'js/app.js', *sorted((web / 'js/games').glob('*.js'))]:
        text = source.read_text()
        # SV('...') draws its shapes in one common <svg>.
        if common := re.search(r'const SV = d => `(<svg [^>]*>)', text):
            text = re.sub(r"\bSV\('(.*?)'\)", lambda m: f"'{common[1]}{m[1]}</svg>'", text)
        for group in re.finditer(r'const ([A-Z][A-Z_0-9]*) = \{', text):
            if group[1] not in GROUPS and not (group[1].endswith('IC') or group[1].endswith('ICON')):
                continue
            end = text.find('\n};', group.end())
            body = text[group.end():min(x for x in (end, text.find('};', group.end())) if x > 0)]
            prefix = GROUPS.get(group[1], group[1].lower().replace('_', ''))
            for name, svg in re.findall(r"\b'?([A-Za-z]\w*)'?: ?(?:\['\w+', )?'(<svg .*?</svg>)'", body):
                icon = parse(html.unescape(svg))
                if icon is None or icon in seen:
                    continue
                key = prefix + (name[0].upper() + name[1:] if prefix else name)
                # The app uses this one for friends everywhere.
                key = {'noticeFriends': 'friends'}.get(key, key)
                if key in RESERVED or key in icons:
                    key += 'Icon'
                seen[icon] = key
                icons[key] = icon
        # Common icons a later part of the file adds.
        for name, svg in re.findall(r"^(?:ICONS\.|const )(\w+) = ['`](<svg [^$]*?</svg>)['`]", text, re.M):
            name = {'PEN': 'pen', 'waIcon': 'whatsApp'}.get(name, name)
            icon = parse(html.unescape(svg))
            if icon and icon not in seen and name not in icons:
                seen[icon] = name
                icons[name] = icon
    lines = ['// Written by tools/tokens/extract_icons.py from the web app. Do not edit.', '',
             "part of 'game_icon.dart';", '', '/// The web app\'s icons.', 'abstract final class GameIcons {']
    for name, (width, stroked, filled, rounded) in icons.items():
        args = [f"stroke: '{stroked}'" if stroked else '', f"fill: '{filled}'" if filled else '',
                f'width: {width:g}' if stroked else '', 'round: false' if stroked and not rounded else '']
        lines.append(f"  static const {name} = GameIconData({', '.join(a for a in args if a)});")
    lines += ['', '  static const all = <String, GameIconData>{', *[f"    '{n}': {n}," for n in icons], '  };', '}', '']
    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_text('\n'.join(lines))
    subprocess.run(['dart', 'format', str(OUT)], check=True, stdout=subprocess.DEVNULL)
    print(f'{len(icons)} icons: {", ".join(icons)}')


if __name__ == '__main__':
    main()
