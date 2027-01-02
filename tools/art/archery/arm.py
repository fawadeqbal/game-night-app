"""The archer's arms, posed from MakeHuman's body (CC0) and dressed here.

    git clone --depth 1 https://github.com/makehumancommunity/makehuman

MAKEHUMAN names its folder `makehuman/data`. Everything comes back in metres
with x right, y toward the target and z up.
"""

import json
import math
import os

import numpy as np

DATA = os.environ.get('MAKEHUMAN', '/home/claude/makehumancommunity/makehuman/makehuman/data')


def norm(v):
    v = np.asarray(v, float)
    return v / np.linalg.norm(v)


def turn(axis, angle):
    x, y, z = norm(axis)
    c, s = math.cos(angle), math.sin(angle)
    return np.array([[c + x * x * (1 - c), x * y * (1 - c) - z * s, x * z * (1 - c) + y * s],
                     [y * x * (1 - c) + z * s, c + y * y * (1 - c), y * z * (1 - c) - x * s],
                     [z * x * (1 - c) - y * s, z * y * (1 - c) + x * s, c + z * z * (1 - c)]])


def frame(f, s):
    """Axes: along f, then s made square to it, then their cross."""
    f = norm(f)
    s = norm(np.asarray(s, float) - f * np.dot(s, f))
    return np.stack([f, s, np.cross(f, s)], 1)


class Body:
    def __init__(self):
        v, faces, group = [], [], None
        for line in open(f'{DATA}/3dobjs/base.obj'):
            if line.startswith('v '):
                v.append([float(a) for a in line.split()[1:4]])
            elif line.startswith('g '):
                group = line.split()[1]
            elif line.startswith('f ') and group == 'body':
                faces.append([int(a.split('/')[0]) - 1 for a in line.split()[1:]])
        self.v = np.array(v)
        for name, much in (('macrodetails/universal-male-young-averagemuscle-averageweight', 1.0),
                           ('macrodetails/caucasian-male-young', .5), ('macrodetails/asian-male-young', .5)):
            for line in open(f'{DATA}/targets/{name}.target'):
                p = line.split()
                if len(p) == 4 and p[0].isdigit():
                    self.v[int(p[0])] += np.array([float(a) for a in p[1:]]) * much
        self.faces = [f for f in faces if len(f) == 4]
        rig = json.load(open(f'{DATA}/rigs/default.mhskel'))
        joints = {k: self.v[i].mean(0) for k, i in rig['joints'].items()}
        # MakeHuman: y up, facing +z, decimetres. Here: z up, facing +y.
        turnit = lambda a: np.stack([-a[..., 0], a[..., 2], a[..., 1]], -1) * .1
        self.v = turnit(self.v)
        self.bones = {k: (b['parent'], turnit(joints[b['head']]), turnit(joints[b['tail']])) for k, b in rig['bones'].items()}
        self.w = json.load(open(f'{DATA}/rigs/default_weights.mhw'))['weights']

    def arm(self, side, wrist, along, palm_up, forearm, upper, curl, thumb, spread=0.0, roll=0.0):
        """One arm. `wrist` is where the wrist comes, `along` points from it to
        the knuckles, `palm_up` from the little finger to the index finger,
        `forearm` and `upper` along those bones toward the hand. `curl` has
        the three bends in degrees for each of the four fingers, `thumb` the
        turns of its three bones as (axis, degrees), axes in the hand's frame."""
        b = lambda n: self.bones[f'{n}.{side}']
        rest_f = np.mean([b(f'finger{i}-1')[1] for i in (2, 3, 4, 5)], 0) - b('wrist')[1]
        rest_s = b('finger2-1')[1] - b('finger5-1')[1]
        A0, A1 = frame(rest_f, rest_s), frame(along, palm_up)
        hand = A1 @ A0.T
        bend = -1 if side == 'L' else 1
        G, H = {}, {}

        def to(d0, d1):
            d0, d1 = norm(d0), norm(d1)
            x = np.cross(d0, d1)
            return turn(x, math.acos(np.clip(np.dot(d0, d1), -1, 1))) if np.linalg.norm(x) > 1e-9 else np.eye(3)

        G['wrist'], H['wrist'] = hand, np.asarray(wrist, float)
        # How the forearm turns along with the hand.
        base = to(b('lowerarm02')[2] - b('lowerarm01')[1], forearm)
        s_hand, s_base = hand @ rest_s, base @ rest_s
        f = norm(forearm)
        flat = lambda a: norm(a - f * np.dot(a, f))
        a, c = flat(s_base), flat(s_hand)
        twist = math.atan2(np.dot(f, np.cross(a, c)), np.dot(a, c))
        G['lowerarm02'] = turn(f, twist * .75) @ base
        G['lowerarm01'] = turn(f, twist * .35) @ base
        up = to(b('upperarm02')[2] - b('upperarm01')[1], upper)
        G['upperarm02'] = G['upperarm01'] = up
        for name in ('lowerarm02', 'lowerarm01', 'upperarm02', 'upperarm01'):
            after = {'lowerarm02': 'wrist', 'lowerarm01': 'lowerarm02', 'upperarm02': 'lowerarm01', 'upperarm01': 'upperarm02'}[name]
            H[name] = H[after] - G[name] @ (b(after)[1] - b(name)[1])
        across = A1[:, 1]
        for i in (1, 2, 3, 4):
            n = f'metacarpal{i}'
            G[n], H[n] = hand, H['wrist'] + hand @ (b(n)[1] - b('wrist')[1])
        for i in (2, 3, 4, 5):
            total = turn(A1[:, 2], math.radians(spread * (3.5 - i))) @ hand
            last, at = f'metacarpal{i - 1}', None
            for k in (1, 2, 3):
                n = f'finger{i}-{k}'
                H[n] = H[last] + G[last] @ (b(n)[1] - b(last)[1])
                total = turn(across, math.radians(curl[i - 2][k - 1]) * bend) @ total
                G[n] = total
                last = n
        total, last = hand, 'wrist'
        for k in (1, 2, 3):
            n = f'finger1-{k}'
            H[n] = H[last] + G[last] @ (b(n)[1] - b(last)[1])
            for axis, deg in thumb[k - 1]:
                total = turn(A1 @ np.asarray(axis, float), math.radians(deg)) @ total
            G[n] = total
            last = n
        out = np.zeros_like(self.v)
        mass = np.zeros(len(self.v))
        part = np.zeros(len(self.v))  # 0 upper arm .. 1 elbow .. 2 wrist, for the sleeve
        for n in G:
            rows = self.w.get(f'{n}.{side}')
            if not rows:
                continue
            i = np.array([r[0] for r in rows])
            w = np.array([r[1] for r in rows])
            out[i] += w[:, None] * ((self.v[i] - b(n)[1]) @ G[n].T + H[n])
            mass[i] += w
        keep = mass > .5
        out[keep] /= mass[keep][:, None]
        faces = np.array([f for f in self.faces if keep[f].all()])
        used = np.unique(faces)
        back = np.zeros(len(self.v), int)
        back[used] = np.arange(len(used))
        v = out[used]
        self.joints = H
        # Along the arm, from the wrist back to the shoulder.
        reach = np.dot(v - H['wrist'], -f)
        return v, back[faces], reach, H


if __name__ == '__main__':
    b = Body()
    for s in 'LR':
        for n in ('upperarm01', 'lowerarm01', 'wrist', 'finger1-1', 'finger2-1', 'finger5-1', 'finger3-3'):
            print(s, n, b.bones[f'{n}.{s}'][1].round(3), b.bones[f'{n}.{s}'][2].round(3))
