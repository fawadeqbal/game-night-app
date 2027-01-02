"""Grows trees the way real ones do: branches reach for free space in the
crown (space colonization), and leaves sit on the youngest wood."""

import math

import numpy as np
from scipy.spatial import cKDTree


def crown_points(rng, count, height, bare, radius, lobes):
    """Points the branches reach for: a crown of overlapping lumps."""
    middle = (height + bare) / 2
    lumps = [(0, 0, middle, radius * .78, (height - bare) * .46)]
    for _ in range(lobes):
        a = rng.uniform(0, 2 * math.pi)
        z = rng.uniform(bare + (height - bare) * .18, height * .86)
        wide = math.sin(math.pi * min(1, (z - bare) / (height - bare) * .9 + .12))
        d = radius * .62 * wide * rng.uniform(.6, 1.1)
        r = radius * rng.uniform(.3, .46)
        lumps.append((math.cos(a) * d, math.sin(a) * d, z, r, r * rng.uniform(.6, .85)))
    out = []
    while len(out) < count:
        x, y, z, r, h = lumps[rng.integers(len(lumps))]
        v = rng.normal(size=3)
        v *= rng.uniform(.25, 1) ** (1 / 3) / np.linalg.norm(v)
        p = (x + v[0] * r, y + v[1] * r, z + v[2] * h)
        if p[2] > bare * .8:
            out.append(p)
    return np.array(out)


def grow(rng, height=10.0, bare=2.2, radius=3.6, lobes=9, points=1500, step=.22):
    goals = crown_points(rng, points, height, bare, radius, lobes)
    nodes = [np.zeros(3)]
    parent = [-1]
    lean = rng.normal(0, .05, 2)
    while nodes[-1][2] < bare:
        wob = rng.normal(0, .02, 2)
        d = np.array([lean[0] + wob[0], lean[1] + wob[1], 1.0])
        nodes.append(nodes[-1] + d / np.linalg.norm(d) * step)
        parent.append(len(nodes) - 2)
    reach, kill = radius * .9, step * 2.0
    alive = np.ones(len(goals), bool)
    for _ in range(160):
        here = np.array(nodes)
        idx = np.flatnonzero(alive)
        if not len(idx):
            break
        dist, near = cKDTree(here).query(goals[idx])
        pull = {}
        for g, d, n in zip(idx, dist, near):
            if d < reach or len(nodes) < 60:
                v = (goals[g] - here[n]) / max(d, 1e-6)
                pull[n] = pull.get(n, 0) + v
        if not pull:
            break
        made = []
        for n, v in pull.items():
            v = v + rng.normal(0, .12, 3) + np.array([0, 0, .05])
            length = np.linalg.norm(v)
            if length < 1e-4:
                continue
            made.append((n, here[n] + v / length * step))
        for n, p in made:
            nodes.append(p)
            parent.append(n)
        d2, _ = cKDTree(np.array(nodes)).query(goals[idx])
        alive[idx[d2 < kill]] = False
    return np.array(nodes), np.array(parent)


def thickness(nodes, parent, tip=.011, power=2.35):
    r = np.zeros(len(nodes))
    kids = np.bincount(parent[parent >= 0], minlength=len(nodes))
    for i in range(len(nodes) - 1, -1, -1):
        r[i] = tip if kids[i] == 0 else r[i] ** (1 / power)
        if parent[i] >= 0:
            r[parent[i]] += r[i] ** power
    return r, kids


def wood(nodes, parent, r, least=.016, sides=7):
    """Tubes from every node to its parent, thin twigs left out."""
    verts, faces = [], []
    angle = np.arange(sides) / sides * 2 * math.pi
    ring = {}

    def circle(i, d):
        d = d / max(np.linalg.norm(d), 1e-6)
        a = np.cross(d, (1, 0, .2))
        a /= np.linalg.norm(a)
        b = np.cross(d, a)
        flare = 1 + 1.1 * math.exp(-nodes[i][2] * 3.2)
        start = len(verts)
        for t in angle:
            verts.append(nodes[i] + (a * math.cos(t) + b * math.sin(t)) * r[i] * flare)
        return start

    for i in range(1, len(nodes)):
        if r[i] < least:
            continue
        p = parent[i]
        d = nodes[i] - nodes[p]
        if p not in ring:
            ring[p] = circle(p, d)
        ring[i] = circle(i, d)
        a, b = ring[p], ring[i]
        for k in range(sides):
            n = (k + 1) % sides
            faces.append((a + k, a + n, b + n, b + k))
    return np.array(verts), np.array(faces)


def leaves(rng, nodes, r, kids, per=16, size=.085, spread=.34):
    """Small folded leaves round all thin wood. Gives verts, quads, shade."""
    twigs = nodes[(r < .03) & (nodes[:, 2] > 1)]
    base = np.repeat(twigs, per, axis=0) + rng.normal(0, spread * .5, (len(twigs) * per, 3))
    n = len(base)
    up = rng.normal(0, 1, (n, 3)) + np.array([0, 0, .9])
    up /= np.linalg.norm(up, axis=1, keepdims=True)
    side = np.cross(up, rng.normal(0, 1, (n, 3)))
    side /= np.linalg.norm(side, axis=1, keepdims=True)
    along = np.cross(side, up)
    s = size * rng.uniform(.6, 1.25, (n, 1))
    a = base - along * s * .5
    c = base + along * s * .5 - up * s * .12
    b = base + side * s * .34 + up * s * .06
    d = base - side * s * .34 + up * s * .06
    verts = np.stack([a, b, c, d], 1).reshape(-1, 3)
    faces = np.arange(n * 4).reshape(-1, 4)
    shade = np.repeat(rng.uniform(0, 1, n), 4)
    return verts, faces, shade
