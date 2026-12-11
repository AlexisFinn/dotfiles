#!/usr/bin/env python3
"""Generate the window frames drawn by the imgborders plugin from the session theme.

Each style is a nine-slice PNG: the plugin draws the four corner squares as they are and repeats
the strips between them along each side, starting from the top or left end. A frame hugs the
native border, whose rounded outer contour lies inside the corner squares; the part of each slice
that reaches over the window (the inset) stays transparent unless a style paints on it.

Reads ~/.cache/hypr-theme/colors.json and writes to ~/.cache/hypr-theme/:

  borders/<style>.png  one image per style
  borders.lua          {style = {image, sizes, insets, scale, smooth}} for hyprland.lua

  gen-borders.py                 draws every style
  gen-borders.py <style>...      draws only those styles, keeping the other entries of borders.lua
  gen-borders.py --list          lists the styles

The corner radius and the native border width come from the running Hyprland session.
"""
import colorsys
import json
import math
import os
import re
import subprocess
import sys
import tempfile

import numpy as np
from PIL import Image

THEME_DIR = "/home/alexis/.cache/hypr-theme"
COLORS_PATH = os.path.join(THEME_DIR, "colors.json")
OUTPUT_DIR = os.path.join(THEME_DIR, "borders")
META_PATH = os.path.join(THEME_DIR, "borders.lua")

DEFAULT_ROUNDING = 16
DEFAULT_BORDER_SIZE = 2

SQRT1_2 = math.sqrt(0.5)


# Colours -----------------------------------------------------------------------------------------

def from_hex(value):
    value = value.lstrip("#")
    return np.array([int(value[i:i + 2], 16) / 255 for i in (0, 2, 4)])


def hls(color):
    return colorsys.rgb_to_hls(*color)


def toned(color, luminance=None, saturation=None, max_saturation=None):
    """Returns `color` with its hue kept and its luminance or saturation replaced or capped."""
    hue, lum, sat = hls(color)
    if luminance is not None:
        lum = luminance
    if saturation is not None:
        sat = saturation
    if max_saturation is not None:
        sat = min(sat, max_saturation)
    return np.array(colorsys.hls_to_rgb(hue, lum, sat))


def mix(color1, color2, amount):
    return color1 * (1 - amount) + color2 * amount


def hue_distance(color1, color2):
    delta = abs(hls(color1)[0] - hls(color2)[0])
    return min(delta, 1 - delta)


class Palette:
    """Frame colours derived from the theme: `accent` is the theme's secondary focus colour and
    `second` the palette accent whose hue is furthest from it, both kept pastel; `glow` is the
    palette colour that lights things up, as it comes."""

    def __init__(self, colors):
        self.background = from_hex(colors["background"])
        self.foreground = from_hex(colors["foreground"])
        accent = from_hex(colors["active_alt"])
        candidates = [from_hex(colors["color%d" % i]) for i in range(1, 7)]
        colourful = [c for c in candidates if hls(c)[2] >= 0.15] or candidates
        second = max(colourful, key=lambda c: hue_distance(c, accent))
        self.glow = from_hex(colors["color6"])
        self.accent = toned(accent, luminance=0.65, max_saturation=0.45)
        self.second = toned(second, luminance=0.65, max_saturation=0.45)


# Canvas ------------------------------------------------------------------------------------------

def rounded_rect_sdf(x, y, low, high, radius):
    """Signed distance to the square [low, high]² with rounded corners, negative inside."""
    centre = (low + high) / 2
    half = (high - low) / 2 - radius
    qx = np.abs(x - centre) - half
    qy = np.abs(y - centre) - half
    outside = np.hypot(np.maximum(qx, 0), np.maximum(qy, 0))
    return outside + np.minimum(np.maximum(qx, qy), 0) - radius


class Canvas:
    """A square nine-slice image. `d` is the distance of each pixel to the outer contour of the
    native border, positive towards the outside; `side` goes from 1 on the top and left sides to
    -1 on the bottom and right ones, turning smoothly around the two other corners.

    `thickness` is the width of the frame outside the native border, `inset` how far each slice
    reaches over the window, `period` the length of the repeated strips."""

    def __init__(self, thickness, inset, period, radius):
        self.thickness = thickness
        self.inset = inset
        self.slice = thickness + inset
        self.radius = radius
        self.size = 2 * self.slice + period
        centres = np.arange(self.size) + 0.5
        self.x, self.y = np.meshgrid(centres, centres)
        self.d = rounded_rect_sdf(self.x, self.y, thickness, self.size - thickness, radius)
        gy, gx = np.gradient(self.d)
        self.side = np.clip(-(gx + gy) / 2 / SQRT1_2, -1, 1)
        self.rgb = np.zeros((self.size, self.size, 3))
        self.alpha = np.zeros((self.size, self.size))

    def in_corner(self):
        """Mask of the four corner squares."""
        edge = np.minimum(self.size - self.x, self.x) < self.slice
        return edge & (np.minimum(self.size - self.y, self.y) < self.slice)

    def band(self, start, end, field=None):
        """Antialiased coverage of the pixels whose distance lies between `start` and `end`."""
        d = self.d if field is None else field
        return np.clip(d - start + 0.5, 0, 1) * np.clip(end - d + 0.5, 0, 1)

    def paint(self, color, coverage):
        """Draws `color` (one colour or one per pixel) over the image with the given coverage."""
        color = np.broadcast_to(color, self.rgb.shape)
        coverage = np.broadcast_to(np.clip(coverage, 0, 1), self.alpha.shape)
        # Most strokes cover a few pixels: blending only their bounding box keeps the styles
        # made of many small marks fast.
        rows = np.flatnonzero(coverage.any(axis=1))
        if rows.size == 0:
            return
        cols = np.flatnonzero(coverage.any(axis=0))
        box = (slice(rows[0], rows[-1] + 1), slice(cols[0], cols[-1] + 1))
        coverage, color = coverage[box], color[box]
        old_alpha, old_rgb = self.alpha[box], self.rgb[box]
        alpha = coverage + old_alpha * (1 - coverage)
        blended = color * coverage[..., None] + old_rgb * (old_alpha * (1 - coverage))[..., None]
        self.rgb[box] = blended / np.maximum(alpha, 1e-6)[..., None]
        self.alpha[box] = alpha

    def by_side(self, lit, shaded):
        """One colour per pixel: `lit` on the top and left sides, `shaded` on the others."""
        amount = ((1 - self.side) / 2)[..., None]
        return lit * (1 - amount) + shaded * amount

    def image(self):
        data = np.dstack([self.rgb, self.alpha])
        return Image.fromarray((np.clip(data, 0, 1) * 255 + 0.5).astype(np.uint8), "RGBA")


# Styles ------------------------------------------------------------------------------------------
# Each style returns (canvas, plugin scale, smooth).

def aurora(palette, radius):
    """A thin luminous line with a soft halo, accent on the top and left, second colour on the
    bottom and right."""
    canvas = Canvas(thickness=12, inset=radius, period=8, radius=radius)
    d = canvas.d
    glow = canvas.by_side(toned(palette.accent, luminance=0.62),
                          toned(palette.second, luminance=0.62))
    line = canvas.by_side(toned(palette.accent, luminance=0.78),
                          toned(palette.second, luminance=0.78))
    halo = 0.8 * np.exp(-np.maximum(d - 3.5, 0) / 3.2) * np.clip((11.5 - d) / 5, 0, 1)
    canvas.paint(glow, np.where(d > 2.5, halo, 0))
    canvas.paint(palette.background, canvas.band(-0.5, 2.2))
    canvas.paint(line, canvas.band(2.3, 4))
    return canvas, 1, True


def bezel(palette, radius):
    """A matte raised frame lit from the top left, casting a soft shadow on both sides."""
    canvas = Canvas(thickness=11, inset=radius, period=8, radius=radius)
    d = canvas.d
    side = canvas.side[..., None]
    base = toned(palette.accent, luminance=0.27, saturation=0.2)
    # Outer shadow, then the body with a convex profile.
    canvas.paint(np.zeros(3), 0.45 * np.clip((11 - d) / 3.5, 0, 1) ** 2 * (d > 7))
    profile = np.sin(np.clip(d / 8, 0, 1) * math.pi)[..., None]
    body = base * (1 + 0.22 * side + 0.25 * profile)
    canvas.paint(body, canvas.band(-0.5, 8))
    # The outer rim catches the light on the lit sides, the inner lip on the shaded ones.
    rim = mix(base, palette.foreground, 0.55)
    dark = mix(base, palette.background, 0.75)
    canvas.paint(np.where(side > 0, rim, dark), canvas.band(7, 8) * np.abs(canvas.side) * 0.9)
    canvas.paint(np.where(side > 0, dark, rim), canvas.band(-0.5, 0.8) * np.abs(canvas.side) * 0.8)
    canvas.paint(mix(base, palette.background, 0.6), canvas.band(3, 5.2))
    canvas.paint(canvas.by_side(toned(palette.accent, luminance=0.7),
                                toned(palette.second, luminance=0.7)), canvas.band(3.6, 4.6))
    # Shadow cast on the window, past the native border.
    depth = -d - (radius - DEFAULT_ROUNDING)
    canvas.paint(np.zeros(3), 0.32 * np.clip(1 - depth / 6, 0, 1) ** 2 * (depth > 0))
    return canvas, 1, True


def deco(palette, radius):
    """Two keylines on a dark plate: a hairline around the window and a square outer line, with a
    diamond set in each corner between them."""
    thickness = 12
    canvas = Canvas(thickness=thickness, inset=radius, period=8, radius=radius)
    margin = 1.5
    square = rounded_rect_sdf(canvas.x, canvas.y, margin, canvas.size - margin, 2)
    line = mix(palette.foreground, palette.second, 0.45)
    inside_square = np.clip(0.5 - square, 0, 1)
    canvas.paint(palette.background, 0.72 * inside_square * np.clip(canvas.d + 0.5, 0, 1))
    canvas.paint(line, canvas.band(-1.6, 0, field=square))
    canvas.paint(mix(line, palette.background, 0.25), canvas.band(3, 4))
    # Diamond halfway between the corner of the outer line and the hairline.
    arc_centre = thickness + radius
    corner_to_arc = (arc_centre - margin) * math.sqrt(2) - (radius + 4)
    offset = margin + corner_to_arc / 2 * SQRT1_2 + 0.3
    fx = np.minimum(canvas.x, canvas.size - canvas.x)
    fy = np.minimum(canvas.y, canvas.size - canvas.y)
    diamond = np.abs(fx - offset) + np.abs(fy - offset)
    canvas.paint(toned(palette.accent, luminance=0.72), np.clip(3.6 - diamond + 0.5, 0, 1))
    return canvas, 1, True


def ribbon(palette, radius):
    """A band of soft diagonal stripes between square corner brackets, each held by two studs."""
    period = 14
    thickness = 10
    canvas = Canvas(thickness=thickness, inset=radius, period=period, radius=radius)
    light = toned(palette.accent, luminance=0.66)
    deep = toned(palette.accent, luminance=0.5)
    phase = ((canvas.x + canvas.y) % period) / period
    stripe = np.clip((np.abs(phase - 0.5) - 0.25) * period * SQRT1_2 + 0.5, 0, 1)[..., None]
    canvas.paint(palette.background, 0.5 * canvas.band(0, 9.5))
    canvas.paint(light * stripe + deep * (1 - stripe), canvas.band(2, 8))
    # The brackets fill the corner squares outside the window, which hides the end of the strips.
    corner = canvas.in_corner() * np.clip(canvas.d + 0.5, 0, 1)
    plate = canvas.by_side(toned(palette.second, luminance=0.72),
                           toned(palette.second, luminance=0.6))
    canvas.paint(plate, corner)
    fx = np.minimum(canvas.x, canvas.size - canvas.x)
    fy = np.minimum(canvas.y, canvas.size - canvas.y)
    rim = np.minimum(np.minimum(fx, fy), np.maximum(canvas.slice - fx, canvas.slice - fy))
    canvas.paint(mix(toned(palette.second, luminance=0.45), palette.background, 0.3),
                 corner * np.clip(1.5 - rim, 0, 1))
    along = np.maximum(fx, fy)
    across = np.minimum(fx, fy)
    stud = np.hypot(along - (canvas.slice - 6), across - thickness / 2)
    canvas.paint(palette.background, corner * np.clip(2.1 - stud, 0, 1) * 0.85)
    return canvas, 1, True


def pixel(palette, radius):
    """A chunky pixel-art frame drawn at half resolution, with a stud in each corner."""
    scale = 2
    thickness = 5
    canvas = Canvas(thickness=thickness, inset=math.ceil(radius / scale), period=4,
                    radius=radius / scale)
    step = np.floor(canvas.d)
    outline = palette.background
    body = canvas.by_side(toned(palette.accent, luminance=0.52),
                          toned(palette.accent, luminance=0.4))
    shine = canvas.by_side(toned(palette.accent, luminance=0.76),
                           toned(palette.accent, luminance=0.56))
    shade = canvas.by_side(toned(palette.accent, luminance=0.4),
                           toned(palette.accent, luminance=0.28))
    # In the corners the stepped contour cannot follow the smooth native border: the outline
    # covers it there, two cells deep.
    canvas.paint(outline, ((step < 0) & (step >= -2) & canvas.in_corner()).astype(float))
    canvas.paint(outline, (step == 0).astype(float))
    canvas.paint(shade, (step == 1).astype(float))
    canvas.paint(body, (step == 2).astype(float))
    canvas.paint(shine, (step == 3).astype(float))
    canvas.paint(outline, (step == 4).astype(float))
    arc_centre = thickness + canvas.radius
    stud = arc_centre - (canvas.radius + 2.5) * SQRT1_2
    fx = np.minimum(canvas.x, canvas.size - canvas.x)
    fy = np.minimum(canvas.y, canvas.size - canvas.y)
    on_stud = (np.floor(fx) == math.floor(stud)) & (np.floor(fy) == math.floor(stud))
    canvas.paint(toned(palette.second, luminance=0.8), on_stud.astype(float))
    return canvas, scale, False


def paint_blade(canvas, mask, dx, dy, angle, length, width, color, bend):
    """Draws a slender leaf from its base (the origin of the `dx`, `dy` offsets) along `angle`:
    two halves of slightly different tone on either side of a pale midrib, over a faint shadow."""
    cos, sin = math.cos(angle), math.sin(angle)

    def shape(ox, oy, grow):
        u = (dx - ox) * cos + (dy - oy) * sin
        v = -(dx - ox) * sin + (dy - oy) * cos
        t = np.clip(u / length, 0, 1)
        v = v - bend * 4 * t * (1 - t)
        half = (width + grow) * t ** 0.75 * (1 - t) ** 1.15 / 0.274
        return np.clip(half - np.abs(v) + 0.5, 0, 1) * (u > 0) * (u < length) * mask, t, v

    canvas.paint(np.zeros(3), 0.28 * shape(0.6, 1.0, 1.0)[0])
    cover, t, v = shape(0, 0, 0)
    tone = 1 + 0.12 * np.clip(v * 2, -1, 1) + 0.12 * (t - 0.5)
    rib = np.clip(1 - np.abs(v) / 0.55, 0, 1) * (t < 0.8) * 0.35
    canvas.paint(np.clip(color * (tone + rib)[..., None], 0, 1), cover)


def vines(palette, radius):
    """A translucent dark band edged with two keylines and inlaid with a fine botanical line: two
    hairline stems twining in opposite phase, a slender leaf at each crest pointing the way the
    vine runs, a bud now and then, in muted sage.

    Each side is drawn in the frame of the top one, the image being turned a quarter each time,
    together with the corner at its left. The stems make a whole number of waves in a strip and
    one in a corner, and cross on the stem line wherever a strip starts."""
    # Opacity of the band behind the vine and of its keylines: 0 leaves only the vine over the
    # wallpaper.
    PLATE_OPACITY = 0
    thickness = 15
    stem = 7.25
    wave = 40
    amplitude = 2.4
    period = 4 * wave
    canvas = Canvas(thickness=thickness, inset=radius, period=period, radius=radius)
    size, corner_size = canvas.size, canvas.slice

    accent_hue = hls(palette.accent)[0]
    hue = 0.31 + (accent_hue - 0.31) * 0.15
    sage = np.array(colorsys.hls_to_rgb(hue, 0.56, 0.2))
    deep = np.array(colorsys.hls_to_rgb(hue, 0.44, 0.22))
    pale = np.array(colorsys.hls_to_rgb(hue - 0.05, 0.76, 0.2))
    bud = toned(palette.second, luminance=0.78, max_saturation=0.35)

    turns = [(canvas.x, canvas.y), (canvas.y, size - canvas.x),
             (size - canvas.x, size - canvas.y), (size - canvas.y, canvas.x)]

    along = np.zeros_like(canvas.d)
    region = np.zeros_like(canvas.d)
    for x, y in turns:
        strip = (x >= corner_size) & (x < corner_size + period) & (y < corner_size)
        corner = (x < corner_size) & (y < corner_size)
        turn = np.arctan2(corner_size - x, corner_size - y)
        along = np.where(strip, x - corner_size, along)
        along = np.where(corner, -turn / (math.pi / 2) * wave, along)
        region = np.where(strip | corner, 1.0, region)
    across = canvas.d - stem
    swing = amplitude * np.sin(2 * math.pi * along / wave)

    def line(offset, width, color, alpha):
        canvas.paint(color, alpha * np.clip(width - np.abs(across - offset) + 0.5, 0, 1) * region)

    canvas.paint(palette.background, PLATE_OPACITY * canvas.band(-0.5, thickness - 1))
    keyline = mix(deep, palette.background, 0.35)
    # The keylines edge the band and fade out with it.
    edge = 0.7 * min(1, PLATE_OPACITY / 0.3)
    canvas.paint(keyline, edge * canvas.band(1.6, 2.4))
    canvas.paint(keyline, edge * canvas.band(thickness - 3.2, thickness - 2.4))
    line(swing + 0.8, 1.5, np.zeros(3), 0.22)
    line(-swing + 0.8, 1.3, np.zeros(3), 0.18)
    line(-swing, 0.5, mix(pale, deep, 0.5), 1)
    line(swing, 0.75, pale, 1)

    def leaf(mask, dx, dy, tangent, normal, outward, length, width):
        tilt = math.radians(15)
        direction = math.cos(tilt) * tangent + (1 if outward else -1) * math.sin(tilt) * normal
        paint_blade(canvas, mask, dx, dy, math.atan2(direction[1], direction[0]), length, width,
                    sage if outward else deep, (0.9 if outward else -0.9))

    def dot(mask, dx, dy):
        canvas.paint(np.zeros(3), 0.25 * np.clip(2.2 - np.hypot(dx - 0.5, dy - 0.9), 0, 1) * mask)
        canvas.paint(bud, np.clip(1.25 - np.hypot(dx, dy) + 0.5, 0, 1) * mask)

    for x, y in turns:
        strip = (x >= corner_size) & (x < corner_size + period) & (y < corner_size)
        corner = (x < corner_size) & (y < corner_size)
        right, up = np.array([1.0, 0.0]), np.array([0.0, -1.0])
        for index in range(2 * period // wave):
            outward = index % 2 == 0
            position = wave / 4 + index * wave / 2
            dx = (x - corner_size - position + period / 2) % period - period / 2
            lift = amplitude if outward else -amplitude
            leaf(strip, dx, y - (thickness - stem - lift), right, up, outward, 13, 2.0)
            if index % 4 == 3:
                dot(strip, dx + wave / 4, y - (thickness - stem + amplitude + 1.4))
        for along_corner, outward in ((-0.75 * wave, True), (-0.25 * wave, False)):
            turn = -along_corner / wave * math.pi / 2
            tangent = np.array([math.cos(turn), -math.sin(turn)])
            normal = np.array([-math.sin(turn), -math.cos(turn)])
            lift = amplitude if outward else -amplitude
            anchor = corner_size + (radius + stem + lift) * normal
            leaf(corner, x - anchor[0], y - anchor[1], tangent, normal, outward,
                 15 if outward else 11, 2.3 if outward else 1.8)
    return canvas, 1, True


def cyber(palette, radius):
    """A neon head-up frame over the wallpaper: a glowing cyan line with cut corners and a magenta
    ghost, ruler ticks and a magenta dash along each side, a magenta slab on the top left and
    bottom right corners, three yellow marks on the two others."""
    thickness = 15
    margin = 9
    tick = 12
    period = 10 * tick
    canvas = Canvas(thickness=thickness, inset=radius, period=period, radius=radius)
    size, corner_size = canvas.size, canvas.slice
    # The cut passes 5 px outside the rounded corner of the native border.
    cut = round(2 * (thickness + radius * (1 - SQRT1_2)) - 5 / SQRT1_2)

    cyan = np.array(colorsys.hls_to_rgb(0.5, 0.62, 0.85))
    magenta = np.array(colorsys.hls_to_rgb(0.9, 0.6, 0.85))
    yellow = np.array(colorsys.hls_to_rgb(0.15, 0.6, 0.9))

    def edges(x, y):
        return np.minimum(x, size - x), np.minimum(y, size - y)

    def contour(x, y):
        """Distance to the frame line, positive towards the outside."""
        fx, fy = edges(x, y)
        return np.maximum(np.maximum(margin - fx, margin - fy), (cut - fx - fy) * SQRT1_2)

    fx, fy = edges(canvas.x, canvas.y)
    fade = np.clip(np.minimum(fx, fy) / 3, 0, 1)
    line = contour(canvas.x, canvas.y)
    ghost = contour(canvas.x - 1.4, canvas.y - 1.4)

    def stroke(field, width):
        return np.clip(width - np.abs(field) + 0.5, 0, 1)

    canvas.paint(cyan, 0.42 * np.exp(-np.abs(line) / 2.6) * fade)
    canvas.paint(magenta, 0.6 * stroke(ghost, 0.55))
    canvas.paint(mix(cyan, np.ones(3), 0.35), stroke(line, 0.7))

    # Sides: ruler ticks outside the line, every fifth one longer, and a dash inside it.
    for along, across in ((canvas.x, fy), (canvas.y, fx)):
        strip = (along >= corner_size) & (along < corner_size + period) & (across < corner_size)
        step = np.floor(along - corner_size)
        long_tick = step % (5 * tick) == 0
        reach = np.where(long_tick, 6.5, 4)
        ticks = (step % tick == 0) & (across > margin - reach) & (across < margin - 2)
        canvas.paint(cyan, 0.75 * ticks * strip)
        dash = (step >= 70) & (step < 104) & (across > margin + 2.5) & (across < margin + 4.5)
        canvas.paint(magenta, 0.4 * strip * (step >= 68) * (step < 106)
                     * np.exp(-np.abs(across - margin - 3.5) / 1.8))
        canvas.paint(magenta, 1.0 * dash * strip)

    # Corners.
    left, top = canvas.x < size / 2, canvas.y < size / 2
    slab_corner = (left & top) | (~left & ~top)
    outside = (cut - fx - fy) * SQRT1_2
    span = np.clip(9 - np.abs(fx - fy) * SQRT1_2 + 0.5, 0, 1)
    canvas.paint(magenta, 0.4 * np.exp(-np.abs(outside - 4.2) / 2) * span * slab_corner * fade)
    canvas.paint(magenta, stroke(outside - 4.2, 0.9) * span * slab_corner)
    marks = np.zeros_like(line, dtype=bool)
    for position in (13, 18, 23):
        marks |= (np.floor(fx) >= position) & (np.floor(fx) < position + 3)
    marks &= (np.floor(fy) >= 3) & (np.floor(fy) < 6)
    canvas.paint(yellow, 1.0 * marks * ~slab_corner)
    return canvas, 1, True


def machine(palette, radius):
    """Plumbing over the wallpaper: a gunmetal pipe and a thin copper tube run side by side around
    the window, held by riveted clamps and joined by copper flanges; each corner is an elbow
    between two flanges, with a cog on the top left and bottom right and a gauge on the others."""
    thickness = 15
    period = 120
    tube, tube_radius = 3.2, 1.4
    pipe, pipe_radius = 9.0, 3.0
    canvas = Canvas(thickness=thickness, inset=radius, period=period, radius=radius)
    size, corner_size = canvas.size, canvas.slice
    d, side = canvas.d, canvas.side

    steel = np.array(colorsys.hls_to_rgb(0.6, 0.27, 0.09))
    copper = np.array(colorsys.hls_to_rgb(0.065, 0.5, 0.46))
    dark = mix(steel, np.zeros(3), 0.7)

    fx = np.minimum(canvas.x, size - canvas.x)
    fy = np.minimum(canvas.y, size - canvas.y)
    corner = canvas.in_corner()

    def cylinder(centre, half, color, coverage):
        """A length of pipe seen from the side, lit from the top left."""
        profile = np.clip((d - centre) / half, -1, 1)
        body = 0.5 + 0.62 * (1 - profile ** 2)
        gleam = 0.75 * np.exp(-((profile - 0.42 * side) / 0.22) ** 2)
        tint = np.clip(color * body[..., None] + gleam[..., None] * (1 - color) * 0.6, 0, 1)
        canvas.paint(np.zeros(3), 0.3 * canvas.band(centre - half + 0.4, centre + half + 1.6)
                     * coverage)
        canvas.paint(tint, canvas.band(centre - half, centre + half) * coverage)
        canvas.paint(dark, 0.55 * coverage * np.clip(
            1.2 - np.abs(np.abs(d - centre) - half), 0, 1) * canvas.band(centre - half, centre + half))

    whole = np.ones_like(d)
    cylinder(tube, tube_radius, copper, whole)
    cylinder(pipe, pipe_radius, steel, whole)

    # Sides: two clamps across both pipes and a pair of copper flanges on the large one.
    for along, across in ((canvas.x, fy), (canvas.y, fx)):
        strip = (along >= corner_size) & (along < corner_size + period) & (across < corner_size)
        step = np.floor(along - corner_size)
        for start in (27, 87):
            clamp = strip * (step >= start) * (step < start + 6) * canvas.band(0.8, 13.6)
            canvas.paint(np.zeros(3), 0.3 * strip * (step >= start) * (step < start + 7)
                         * canvas.band(0.8, 14.6))
            relief = 1.25 - 0.4 * np.abs(step - start - 2.5) / 2.5
            canvas.paint(steel * 1.5 * (relief * (1 + 0.15 * side))[..., None], clamp)
            for rivet in (5.4, 12.6):
                distance = np.hypot(along - corner_size - start - 3, d - rivet)
                canvas.paint(copper * 1.15, strip * np.clip(1.15 - distance + 0.5, 0, 1))
        for start in (56, 61):
            cylinder(pipe, pipe_radius + 1.5, copper, strip * (step >= start) * (step < start + 3))

    # Corners: a flange where each pipe enters the elbow.
    joint = corner * (np.maximum(fx, fy) >= corner_size - 3)
    cylinder(pipe, pipe_radius + 1.5, copper, joint)
    cylinder(tube, tube_radius + 0.9, steel * 1.5, joint)

    # A cog or a gauge sits in the angle outside each elbow.
    left, top = canvas.x < size / 2, canvas.y < size / 2
    cog_corner = (left & top) | (~left & ~top)
    centre = corner_size - (radius + 19) * SQRT1_2
    dx, dy = fx - centre, fy - centre
    distance = np.hypot(dx, dy)
    canvas.paint(np.zeros(3), 0.3 * np.clip(7 - np.hypot(dx + 0.8, dy + 0.8), 0, 1) * corner)

    teeth = 4.7 + 1.5 * np.clip(np.cos(8 * np.arctan2(dy, dx)) * 2.2 + 0.5, 0, 1)
    cog = corner * cog_corner
    canvas.paint(steel * (1.25 + 0.3 * side)[..., None], np.clip(teeth - distance + 0.5, 0, 1) * cog)
    canvas.paint(dark, 0.6 * np.clip(1 - np.abs(distance - 3.6), 0, 1) * cog)
    canvas.paint(copper, np.clip(2.1 - distance + 0.5, 0, 1) * cog)
    canvas.paint(dark, np.clip(0.8 - distance + 0.5, 0, 1) * cog)

    gauge = corner * ~cog_corner
    canvas.paint(copper * (1 + 0.25 * side)[..., None], np.clip(6 - distance + 0.5, 0, 1) * gauge)
    canvas.paint(mix(palette.background, steel, 0.25), np.clip(4.5 - distance + 0.5, 0, 1) * gauge)
    marks = (np.cos(10 * np.arctan2(dy, dx)) > 0.75) & (distance > 3.2) & (distance < 4.4)
    canvas.paint(mix(steel, np.ones(3), 0.45), 0.8 * marks * gauge)
    needle = np.abs(dx * 0.6 - dy * 0.8)
    reach = dx * 0.8 + dy * 0.6
    canvas.paint(mix(copper, np.ones(3), 0.5),
                 np.clip(0.9 - needle, 0, 1) * (reach > -1) * (reach < 3.8) * gauge)
    canvas.paint(copper, np.clip(1.1 - distance + 0.5, 0, 1) * gauge)
    return canvas, 1, True


def mesh_phase(phase, teeth, bearing, other_teeth):
    """Phase of a gear of `other_teeth` teeth lying in the direction `bearing` from a gear of
    `teeth` teeth at `phase`, such that the teeth of one fall between those of the other. The
    phase of a gear is the direction of one of its teeth."""
    facing = ((bearing - phase) * teeth / (2 * math.pi) + 0.5) % 1
    return bearing + math.pi - facing * 2 * math.pi / other_teeth


def paint_gear(canvas, mask, dx, dy, teeth, pitch_radius, phase, color, spoked=False):
    """Draws a gear seen face-on, centred on the origin of the `dx`, `dy` offsets: bright rim,
    darker web (cut into spokes when `spoked`), dark hub and a pale axle, over a shadow."""
    def outline(ox, oy):
        distance = np.hypot(dx - ox, dy - oy)
        angle = np.arctan2(dy - oy, dx - ox)
        tooth = np.clip(np.cos(teeth * (angle - phase)) * 1.8 + 0.5, 0, 1)
        return pitch_radius - 0.8 + 1.6 * tooth - distance, distance, angle

    root = pitch_radius - 0.8
    edge, distance, angle = outline(0, 0)
    holes = 0
    if spoked:
        holes = (np.clip(distance - 2.9, 0, 1) * np.clip(root - 1.5 - distance, 0, 1)
                 * np.clip((0.6 - np.cos(4 * (angle - phase))) * 3, 0, 1))
    solid = mask * (1 - holes)
    canvas.paint(np.zeros(3), 0.38 * np.clip(outline(0.9, 1.4)[0] + 1.2, 0, 1) * solid)
    rim = np.exp(-((distance - root + 0.7) / 0.9) ** 2)
    web = np.clip(root - 1.4 - distance, 0, 1)
    shade = 0.95 + 0.4 * rim - 0.28 * web - 0.3 * np.clip(1.1 - edge, 0, 1)
    canvas.paint(np.clip(color * shade[..., None], 0, 1), np.clip(edge + 0.5, 0, 1) * solid)
    canvas.paint(color * 0.35, np.clip(2.3 - distance + 0.5, 0, 1) * mask)
    canvas.paint(mix(color, np.ones(3), 0.45), np.clip(1.0 - distance + 0.5, 0, 1) * mask)


def steam(palette, radius):
    """A brass and copper machine around the window. A large copper steam pipe fills most of the
    frame, in riveted lengths; a toothed iron rack runs along its outer edge. On each side two
    pinions ride the rack in front of the pipe, each driving a small idler, next to a valve
    wheel, a pair of flanges and a gauge mounted on the pipe. In each corner the two racks stop short and a large spoked gear,
    driven by a pinion on either rack, carries the motion around the pipe elbow; riveted
    bulkheads close the corner."""
    thickness = 20
    pitch = 4
    period = 40 * pitch
    canvas = Canvas(thickness=thickness, inset=radius, period=period, radius=radius)
    size, corner_size = canvas.size, canvas.slice
    d, side = canvas.d, canvas.side

    brass = np.array(colorsys.hls_to_rgb(0.105, 0.44, 0.33))
    bronze = np.array(colorsys.hls_to_rgb(0.085, 0.31, 0.3))
    copper = np.array(colorsys.hls_to_rgb(0.055, 0.47, 0.46))
    iron = np.array(colorsys.hls_to_rgb(0.08, 0.17, 0.1))
    cream = np.array(colorsys.hls_to_rgb(0.12, 0.8, 0.3))
    dark = iron * 0.4

    pipe, pipe_radius = 9.0, 6.5
    rack_line = thickness - 4.3
    pinion_teeth, idler_teeth, wheel_teeth = 8, 6, 12
    radius_of = lambda teeth: teeth * pitch / (2 * math.pi)
    pinion_line = rack_line - radius_of(pinion_teeth)

    fx = np.minimum(canvas.x, size - canvas.x)
    fy = np.minimum(canvas.y, size - canvas.y)
    corner = canvas.in_corner()
    rack_stop = 17

    def cylinder(centre, half, color, coverage):
        profile = np.clip((d - centre) / half, -1, 1)
        body = 0.5 + 0.62 * (1 - profile ** 2)
        gleam = 0.75 * np.exp(-((profile - 0.42 * side) / 0.22) ** 2)
        tint = np.clip(color * body[..., None] + gleam[..., None] * (1 - color) * 0.6, 0, 1)
        canvas.paint(np.zeros(3), 0.3 * canvas.band(centre - half + 0.4, centre + half + 1.6)
                     * coverage)
        canvas.paint(tint, canvas.band(centre - half, centre + half) * coverage)
        canvas.paint(dark, 0.5 * coverage * np.clip(
            1.2 - np.abs(np.abs(d - centre) - half), 0, 1) * canvas.band(centre - half, centre + half))

    def disc(mask, dx, dy, size_, color, alpha=1.0):
        canvas.paint(color, alpha * np.clip(size_ - np.hypot(dx, dy) + 0.5, 0, 1) * mask)

    cylinder(pipe, pipe_radius, copper, np.ones_like(d))

    # The racks are straight: they follow the sides and run into the corner squares, where
    # they stop. `along` counts from the start of the strip, so the teeth line up across it.
    def rack(mask, along, across):
        step = np.floor(along - corner_size)
        canvas.paint(np.zeros(3), 0.3 * mask * (across >= 1) * (across < 6.5))
        teeth = (across >= 3.5) & (across < 5) & (step % pitch >= 2)
        rail = (across >= 1.5) & (across < 3.5)
        canvas.paint(iron * 1.7, 1.0 * mask * teeth)
        canvas.paint(iron * np.where(across < 2.5, 2.6, 1.9)[..., None], 1.0 * mask * rail)
        canvas.paint(dark, 0.8 * mask * rail * (step % (2 * pitch) == 1) * (across >= 2) * (across < 3))

    for along, across in ((canvas.x, fy), (canvas.y, fx)):
        strip = (along >= corner_size) & (along < corner_size + period) & (across < corner_size)
        position = along - corner_size
        step = np.floor(position)
        depth = thickness - across

        # Riveted collars between the lengths of pipe, and a pair of flanges.
        for start in (20, 60, 100, 140):
            collar = strip * (step >= start) * (step < start + 3)
            cylinder(pipe, pipe_radius + 0.5, bronze, collar)
            for rivet in (-4.2, -1.5, 1.2, 4):
                disc(collar, position - start - 1.5, depth - pipe - rivet, 0.7, brass * 1.5)
        for start in (76, 81):
            cylinder(pipe, pipe_radius + 1.2, brass, strip * (step >= start) * (step < start + 3))
        rack(strip, along, across)

        # Valve wheel on the pipe.
        dx, dy = position - 9, depth - pipe + 1.5
        reach = np.hypot(dx, dy)
        canvas.paint(np.zeros(3), 0.35 * np.clip(6.6 - np.hypot(dx - 0.9, dy - 1.4), 0, 1)
                     * np.clip(np.hypot(dx - 0.9, dy - 1.4) - 3.4, 0, 1) * strip)
        spokes = np.minimum(np.abs(dx), np.abs(dy)) < 0.7
        canvas.paint(iron * 2.4, strip * np.clip(1.1 - np.abs(reach - 5) + 0.3, 0, 1))
        canvas.paint(iron * 2.0, strip * spokes * (reach < 5))
        disc(strip, dx, dy, 1.4, brass * 1.3)

        # Gauge on a stem.
        dx, dy = position - 94, depth - pipe + 1.5
        disc(strip, dx - 0.9, dy - 1.4, 5.4, np.zeros(3), 0.35)
        disc(strip, dx, dy, 4.8, brass)
        disc(strip, dx, dy, 3.6, cream)
        needle = np.abs(dx * 0.75 + dy * 0.66)
        along_needle = dx * 0.66 - dy * 0.75
        canvas.paint(dark, strip * np.clip(0.75 - needle, 0, 1) * (along_needle > -0.8)
                     * (along_needle < 3.2))
        disc(strip, dx, dy, 0.6, copper)

        # Pinions on the rack, each with an idler.
        for centre, direction in ((41, 1), (121, -1)):
            pinion_phase = math.pi / 2
            offset_x = direction * 8.58
            idler_depth = pinion_line - 2.4
            bearing = math.atan2(idler_depth - pinion_line, offset_x)
            paint_gear(canvas, strip, position - centre - offset_x, depth - idler_depth,
                       idler_teeth, radius_of(idler_teeth),
                       mesh_phase(pinion_phase, pinion_teeth, bearing, idler_teeth), copper)
            paint_gear(canvas, strip, position - centre, depth - pinion_line, pinion_teeth,
                       radius_of(pinion_teeth), pinion_phase, brass)

    # Corners.
    top_rack = corner * (fy < fx) * (fx >= rack_stop)
    left_rack = corner * (fx < fy) * (fy >= rack_stop)
    rack(top_rack, fx, fy)
    rack(left_rack, fy, fx)
    for along, across, mask in ((fx, fy, top_rack), (fy, fx, left_rack)):
        block = corner * (across < along) * (along >= rack_stop - 3) * (along < rack_stop) \
            * (across >= 0.5) * (across < 6.5)
        canvas.paint(iron * np.where(across < 1.5, 2.8, 2.0)[..., None], 1.0 * block)

    wheel_radius = radius_of(wheel_teeth)
    gap = wheel_radius + radius_of(pinion_teeth)
    pinion_at = np.array([26.0, thickness - pinion_line])
    # Centre of the large gear on the diagonal, at meshing distance from both pinions.
    total = pinion_at.sum()
    wheel_at = (total - math.sqrt(total ** 2 - 2 * (pinion_at @ pinion_at - gap ** 2))) / 2
    wheel_phase = -3 * math.pi / 4
    paint_gear(canvas, corner, fx - wheel_at, fy - wheel_at, wheel_teeth, wheel_radius,
               wheel_phase, bronze, spoked=True)
    for px, py in (pinion_at, pinion_at[::-1]):
        bearing = math.atan2(py - wheel_at, px - wheel_at)
        paint_gear(canvas, corner, fx - px, fy - py, pinion_teeth, radius_of(pinion_teeth),
                   mesh_phase(wheel_phase, wheel_teeth, bearing, pinion_teeth), brass)

    # Bulkheads where the sides enter the corner squares.
    for along, across in ((fx, fy), (fy, fx)):
        plate = corner * (along >= corner_size - 4) * (across < along) \
            * (across >= 0.5) * (across < thickness - 0.5)
        canvas.paint(np.zeros(3), 0.3 * corner * (along >= corner_size - 5.5)
                     * (across < along) * (across < thickness + 0.5))
        relief = np.where(along < corner_size - 3, 1.35, np.where(along >= corner_size - 1, 0.8, 1.05))
        canvas.paint(np.clip(bronze * 0.85 * relief[..., None], 0, 1), 1.0 * plate)
        for rivet in (3.5, 10, 16.5):
            disc(plate, along - (corner_size - 2), across - rivet, 0.8, brass * 1.4)
    return canvas, 1, True


def lights(palette, radius):
    """A string of fairy lights over the wallpaper: a thin pale wire lying loose around the
    window, with a warm round bulb on it now and then, each in a soft halo. A small clip holds
    the wire where each side enters a corner.

    Each side is drawn in the frame of the top one, the image being turned a quarter each time,
    together with the corner at its left. The wire wanders in whole waves along a strip and lies
    straight round a corner, so it is level wherever a strip starts; the clips cover the place
    where the far end of a strip is cut."""
    thickness = 15
    line = 7.5
    period = 240
    bulbs = ((38, 3.3), (118, 2.8), (196, 3.5))
    canvas = Canvas(thickness=thickness, inset=radius, period=period, radius=radius)
    size, corner_size = canvas.size, canvas.slice

    dusk_hue = hls(palette.accent)[0]
    wire = np.array(colorsys.hls_to_rgb(dusk_hue, 0.86, 0.3))
    clip = mix(wire, palette.background, 0.3)
    glow = np.array(colorsys.hls_to_rgb(0.045, 0.76, 0.82))
    deep = np.array(colorsys.hls_to_rgb(0.025, 0.6, 0.6))

    def wander(along):
        turn = 2 * math.pi * along / period
        return 2.3 * np.sin(2 * turn) + 1.1 * np.sin(5 * turn)

    turns = [(canvas.x, canvas.y), (canvas.y, size - canvas.x),
             (size - canvas.x, size - canvas.y), (size - canvas.y, canvas.x)]

    for x, y in turns:
        strip = (x >= corner_size) & (x < corner_size + period) & (y < corner_size)
        corner = (x < corner_size) & (y < corner_size)
        along = x - corner_size
        across = canvas.d - line - np.where(strip, wander(along), 0)
        region = strip | corner
        canvas.paint(np.zeros(3), 0.2 * np.clip(1.2 - np.abs(across + 0.9) + 0.5, 0, 1) * region)
        canvas.paint(wire, 0.85 * np.clip(0.55 - np.abs(across) + 0.5, 0, 1) * region)

        for position, bulb_radius in bulbs:
            dx = along - position
            dy = (thickness - y) - line - wander(position)
            distance = np.hypot(dx, dy)
            canvas.paint(glow, 0.4 * np.exp(-(np.maximum(distance - bulb_radius, 0) / 3.4) ** 2)
                         * strip)
            # Lit from the top left: a pale spot there, a deeper tone on the far rim.
            spot = np.hypot(dx + 0.35 * bulb_radius, dy - 0.4 * bulb_radius) / bulb_radius
            tint = mix(mix(glow, np.ones(3), 0.3), deep, 0.8 * np.clip(spot - 0.45, 0, 1)[..., None])
            canvas.paint(tint, np.clip(bulb_radius - distance + 0.5, 0, 1) * strip)

        # A clip across the wire just inside each end of the corner square.
        for u, v in ((x, y), (y, x)):
            dx = u - (corner_size - 2.5)
            dy = (thickness - v) - line
            shape = np.maximum(np.abs(dx) - 1.1, np.abs(dy) - 3.6)
            canvas.paint(np.zeros(3), 0.25 * np.clip(0.9 - shape, 0, 1) * corner)
            canvas.paint(clip, np.clip(0.5 - shape, 0, 1) * corner)
    return canvas, 1, True


def blossom(palette, radius):
    """A bare winter branch in blossom over the wallpaper: a thin pale line that wanders around
    the window and forks into twigs, outwards and inwards in turn, each with a short spur ending
    in a bud. Most twigs end in an uneven cluster of crimson blossom, dabbed in three tones, the
    others in a bud; a few petals drift off the clusters. In each corner a twig in blossom
    points outwards, and blossom sits on the branch where each side enters the corner.

    Each side is drawn in the frame of the top one, the image being turned a quarter each time,
    together with the corner at its left. The branch wanders in whole waves along a strip and
    lies straight round a corner, so it is level wherever a strip starts; the corner clusters
    stand by the place where the far end of a strip is cut."""
    thickness = 20
    line = 9.0
    period = 240
    # Each twig: where it leaves the branch, +1 outwards or -1 inwards, its length, its angle
    # to the branch in degrees, and whether it is in blossom.
    twigs = ((20, 1, 13, 30, True), (61, -1, 10, 30, False), (96, 1, 12, 38, True),
             (137, -1, 11, 32, True), (171, 1, 10, 42, False), (203, -1, 11, 28, True))
    # Loose petals: position along the strip, distance from the native border, turn in degrees.
    petals = ((48, 15.5, 20), (84, 4.2, -35), (126, 16, 50), (188, 3.6, -15), (228, 14.5, 70))
    canvas = Canvas(thickness=thickness, inset=radius, period=period, radius=radius)
    size, corner_size = canvas.size, canvas.slice

    ice_hue = hls(palette.accent)[0]
    bark = np.array(colorsys.hls_to_rgb(ice_hue, 0.87, 0.25))
    deep = np.array(colorsys.hls_to_rgb(0.965, 0.37, 0.58))
    crimson = np.array(colorsys.hls_to_rgb(0.975, 0.56, 0.68))
    blush = np.array(colorsys.hls_to_rgb(0.972, 0.8, 0.82))

    def wander(along):
        turn = 2 * math.pi * along / period
        return 1.3 * np.sin(2 * turn) + 0.7 * np.sin(3 * turn)

    def weight(along):
        """Half the width of the branch, which swells and thins like a brush line."""
        return 0.66 + 0.22 * np.cos(10 * math.pi * along / period)

    def dab(mask, dx, dy, reach, color, alpha=1.0):
        canvas.paint(color, alpha * np.clip(reach - np.hypot(dx, dy) + 0.5, 0, 1) * mask)

    def cluster(mask, dx, dy, reach, turn):
        """Blossom about the origin of the `dx`, `dy` offsets, `reach` in radius: deep dabs,
        crimson ones over them and a pale one nearer the light, over a faint shadow. `turn`
        spins the layout so that no two clusters look alike."""
        cos, sin = math.cos(turn), math.sin(turn)
        layout = ((0.45, 0.3, 0.58, deep), (-0.5, -0.25, 0.52, deep), (-0.15, 0.55, 0.46, crimson),
                  (0.4, -0.5, 0.42, crimson), (-0.05, -0.05, 0.4, crimson), (-0.42, 0.1, 0.24, blush))
        spots = [((ox * cos - oy * sin) * reach, (ox * sin + oy * cos) * reach, part * reach, color)
                 for ox, oy, part, color in layout]
        for rx, ry, spot, _ in spots[:4]:
            dab(mask, dx - rx - 0.6, dy - ry + 1.0, spot + 0.4, np.zeros(3), 0.22)
        for rx, ry, spot, color in spots:
            dab(mask, dx - rx, dy - ry, spot, color)

    def bud(mask, dx, dy):
        dab(mask, dx, dy, 1.2, deep)
        dab(mask, dx + 0.3, dy - 0.3, 0.5, crimson)

    def limb(mask, dx, dy, length, cos, sin, start, end):
        """A straight length of twig from the origin of the offsets, `start` to `end` in half
        width."""
        reach = np.clip((dx * cos + dy * sin) / length, 0, 1)
        fx, fy = dx - reach * length * cos, dy - reach * length * sin
        canvas.paint(np.zeros(3), 0.2 * np.clip(0.9 - np.hypot(fx - 0.5, fy + 0.9) + 0.5, 0, 1) * mask)
        canvas.paint(bark, np.clip(start + (end - start) * reach - np.hypot(fx, fy) + 0.5, 0, 1) * mask)

    def twig(mask, dx, dy, length, forward, sideways, angle, in_blossom, turn):
        """A twig from the origin of the offsets, leaving the `forward` direction by `angle`
        degrees towards `sideways`, with a spur ending in a bud halfway along."""
        def heading(degrees):
            direction = math.cos(math.radians(degrees)) * forward \
                + math.sin(math.radians(degrees)) * sideways
            return direction[0], direction[1]

        cos, sin = heading(angle)
        limb(mask, dx, dy, length, cos, sin, 0.62, 0.3)
        fork_x, fork_y = dx - 0.5 * length * cos, dy - 0.5 * length * sin
        spur_cos, spur_sin = heading(angle - 30)
        limb(mask, fork_x, fork_y, 5.5, spur_cos, spur_sin, 0.4, 0.25)
        bud(mask, fork_x - 5.5 * spur_cos, fork_y - 5.5 * spur_sin)
        tip_x, tip_y = dx - length * cos, dy - length * sin
        if in_blossom:
            cluster(mask, tip_x, tip_y, 3.5, turn)
            cluster(mask, dx - 0.72 * length * cos + 1.6 * sin, dy - 0.72 * length * sin - 1.6 * cos,
                    1.7, turn + 2)
        else:
            bud(mask, tip_x, tip_y)

    turns = [(canvas.x, canvas.y), (canvas.y, size - canvas.x),
             (size - canvas.x, size - canvas.y), (size - canvas.y, canvas.x)]
    right, up = np.array([1.0, 0.0]), np.array([0.0, 1.0])

    for x, y in turns:
        strip = (x >= corner_size) & (x < corner_size + period) & (y < corner_size)
        corner = (x < corner_size) & (y < corner_size)
        region = strip | corner
        along = np.where(strip, x - corner_size, 0)
        depth = thickness - y
        across = canvas.d - line - np.where(strip, wander(along), 0)
        canvas.paint(np.zeros(3), 0.22 * np.clip(1.3 - np.abs(across + 0.9) + 0.5, 0, 1) * region)
        canvas.paint(bark, np.clip(weight(along) - np.abs(across) + 0.5, 0, 1) * region)

        for index, (position, way, length, angle, in_blossom) in enumerate(twigs):
            base = line + wander(position)
            # A twig stops short of the edge of the frame and of the native border.
            room = (thickness - 3.9 - base) if way > 0 else (base - 3.9)
            length = min(length, room / math.sin(math.radians(angle)))
            twig(strip, along - position, depth - base, length, right, way * up, angle,
                 in_blossom, index * 1.9)

        for position, height, angle in petals:
            cos, sin = math.cos(math.radians(angle)), math.sin(math.radians(angle))
            dx, dy = along - position, depth - height
            u, v = dx * cos + dy * sin, -dx * sin + dy * cos
            canvas.paint(crimson, 0.9 * np.clip(2 * (1 - np.hypot(u / 1.9, v / 0.95)), 0, 1) * strip)

        # A twig in blossom leaves the branch halfway round the corner, pointing outwards.
        tangent = np.array([SQRT1_2, -SQRT1_2])
        normal = np.array([-SQRT1_2, -SQRT1_2])
        anchor = corner_size + (radius + line) * normal
        twig(corner, x - anchor[0], y - anchor[1], 10, tangent, normal, 34, True, 4.4)

        # Blossom on the branch just inside each end of the corner square.
        for index, (u, v) in enumerate(((x, y), (y, x))):
            cluster(corner, u - (corner_size - 3.8), (thickness - v) - line + (0.8 - 1.6 * index),
                    3.2, 2.4 + index * 2.2)
    return canvas, 1, True


def eaves(palette, radius):
    """The gilded trim of a cottage roof over the wallpaper: a thin line of gold around the
    window, crowned at intervals with a pair of scrolls back to back, each wound about a bead,
    over a hanging lozenge. Fireflies drift on both sides of it, and in each corner the line
    passes
    behind a small round stone whose carved swirl glows.

    Each side is drawn in the frame of the top one, the image being turned a quarter each time,
    together with the corner at its left. The line is straight, so it meets itself wherever a
    strip is cut; a bead sits on it where each side enters the corner."""
    thickness = 20
    line = 8.0
    period = 240
    # A pair of scrolls stands on the line every `gap`, back to back like the horns of a ram:
    # each is `reach` in radius and leaves the line `spread` from the middle of the pair,
    # heading away from it. A lozenge hangs under the middle of each pair, and a smaller one
    # sits on the line halfway between two pairs.
    gap = 80
    reach = 4.7
    spread = 5.5
    pairs = tuple(range(gap // 2, period, gap))
    # Each firefly: position along the strip, distance from the native border, size.
    fireflies = ((14, 15.2, 1.2), (66, 3.2, 0.95), (88, 16.2, 0.85), (158, 14.4, 1.15),
                 (181, 3.4, 0.8), (226, 16.6, 0.9))
    canvas = Canvas(thickness=thickness, inset=radius, period=period, radius=radius)
    size, corner_size = canvas.size, canvas.slice

    gold = np.array(colorsys.hls_to_rgb(0.112, 0.66, 0.62))
    pale_gold = np.array(colorsys.hls_to_rgb(0.125, 0.82, 0.7))
    glow_hue = hls(palette.glow)[0]
    glow = np.array(colorsys.hls_to_rgb(glow_hue, 0.68, 0.92))
    spark = np.array(colorsys.hls_to_rgb(glow_hue, 0.92, 1.0))
    stone_hue = hls(palette.background)[0]
    stone = np.array(colorsys.hls_to_rgb(stone_hue, 0.17, 0.26))
    stone_rim = np.array(colorsys.hls_to_rgb(stone_hue, 0.46, 0.24))

    def stroke(mask, dx, dy, points, start, end, color, alpha=1.0):
        """A line through `points`, measured from the origin of the offsets, going from
        `start` to `end` in half width."""
        # Only the pixels near the line are worth measuring.
        bound = max(max(abs(px), abs(py)) for px, py in points) + max(start, end) + 1
        near = mask & (np.abs(dx) < bound) & (np.abs(dy) < bound)
        nx, ny = dx[near], dy[near]
        best = np.zeros_like(nx)
        last = len(points) - 1
        for index in range(last):
            (x0, y0), (x1, y1) = points[index], points[index + 1]
            ex, ey = x1 - x0, y1 - y0
            reach = np.clip(((nx - x0) * ex + (ny - y0) * ey) / (ex * ex + ey * ey), 0, 1)
            distance = np.hypot(nx - x0 - reach * ex, ny - y0 - reach * ey)
            half = start + (end - start) * (index + reach) / last
            best = np.maximum(best, np.clip(half - distance + 0.5, 0, 1))
        coverage = np.zeros_like(dx)
        coverage[near] = best
        canvas.paint(color, alpha * coverage)

    def spiral(from_radius, to_radius, turns, from_angle, way, centre=(0.0, 0.0)):
        """The points of a spiral about `centre`, winding `turns` times in the `way` direction
        while its radius goes from `from_radius` to `to_radius`."""
        steps = int(turns * 26)
        points = []
        for step in range(steps + 1):
            part = step / steps
            angle = from_angle + way * part * turns * 2 * math.pi
            reach = from_radius + (to_radius - from_radius) * part
            points.append((centre[0] + reach * math.cos(angle), centre[1] + reach * math.sin(angle)))
        return points

    def disc(mask, dx, dy, reach, color, alpha=1.0):
        canvas.paint(color, alpha * np.clip(reach - np.hypot(dx, dy) + 0.5, 0, 1) * mask)

    def halo(mask, dx, dy, reach, strength):
        canvas.paint(glow, strength * np.exp(-(np.hypot(dx, dy) / reach) ** 2) * mask)

    turns = [(canvas.x, canvas.y), (canvas.y, size - canvas.x),
             (size - canvas.x, size - canvas.y), (size - canvas.y, canvas.x)]

    for x, y in turns:
        strip = (x >= corner_size) & (x < corner_size + period) & (y < corner_size)
        corner = (x < corner_size) & (y < corner_size)
        region = strip | corner
        along = np.where(strip, x - corner_size, 0)
        depth = thickness - y
        across = canvas.d - line

        for position, height, firefly in fireflies:
            dx, dy = along - position, depth - height
            halo(strip, dx, dy, 3.6 * firefly + 1.2, 0.5)
            disc(strip, dx, dy, firefly - 0.25, spark)

        canvas.paint(np.zeros(3), 0.22 * np.clip(1.25 - np.abs(across + 0.9) + 0.5, 0, 1) * region)
        canvas.paint(gold, np.clip(0.72 - np.abs(across) + 0.5, 0, 1) * region)

        def lozenge(mask, dx, dy, half_width, half_height):
            shape = np.abs(dx) / half_width + np.abs(dy) / half_height
            canvas.paint(gold, np.clip((1 - shape) * min(half_width, half_height) + 0.5, 0, 1) * mask)

        for middle in pairs:
            for forward in (-1, 1):
                # The scroll leaves the line level with it and winds in on its own centre.
                points = spiral(reach, 0.2 * reach, 1.45, -math.pi / 2, forward, centre=(0.0, reach))
                dx, dy = along - (middle + forward * spread), depth - line
                stroke(strip, dx - 0.5, dy + 0.9, points, 0.9, 0.5, np.zeros(3), 0.2)
                stroke(strip, dx, dy, points, 0.74, 0.42, gold)
                disc(strip, dx - points[-1][0], dy - points[-1][1], 0.8, pale_gold)
            lozenge(strip, along - middle, depth - (line - 3.3), 1.5, 3.0)
            lozenge(strip, along - (middle + gap / 2) % period, depth - line, 2.4, 1.7)

        # The stone sits on the line halfway round the corner, in the light of its own swirl.
        anchor = corner_size - (radius + line) * SQRT1_2
        dx, dy = x - anchor, y - anchor
        halo(corner, dx, dy, 9.5, 0.5)
        disc(corner, dx - 0.6, dy - 1.0, 6.9, np.zeros(3), 0.3)
        disc(corner, dx, dy, 6.6, stone_rim)
        disc(corner, dx, dy, 5.6, stone)
        swirl = spiral(0.5, 4.1, 1.6, 2.3, 1)
        stroke(corner, dx, dy, swirl, 1.5, 1.5, glow, 0.45)
        stroke(corner, dx, dy, swirl, 0.7, 0.7, glow)
        stroke(corner, dx, dy, swirl, 0.2, 0.2, spark)

        # A bead on the line just inside each end of the corner square.
        for u, v in ((x, y), (y, x)):
            bx, by = u - (corner_size - 2.6), (thickness - v) - line
            lozenge = np.abs(bx) + np.abs(by)
            canvas.paint(np.zeros(3), 0.25 * np.clip(3.0 - (np.abs(bx - 0.5) + np.abs(by + 0.8)) + 0.5, 0, 1)
                         * corner)
            canvas.paint(gold, np.clip(2.6 - lozenge + 0.5, 0, 1) * corner)
            canvas.paint(pale_gold, np.clip(1.1 - lozenge + 0.5, 0, 1) * corner)
    return canvas, 1, True


def waves(palette, radius):
    """A line of sea around the window, as a woodblock print draws it: a band of Prussian blue
    inside an ink line, whose outer edge rises in small crests leaning the way the side runs,
    each capped with foam. A small vermilion seal is set in each corner.

    Each side is drawn in the frame of the top one, the image being turned a quarter each time,
    together with the corner at its left. The sea lies level round a corner and at both ends of
    a strip, which holds a whole number of crests."""
    thickness = 14
    level = 6.0
    rise = 4.8
    crest = 24
    period = 4 * crest
    canvas = Canvas(thickness=thickness, inset=radius, period=period, radius=radius)
    size, corner_size = canvas.size, canvas.slice

    hue = hls(palette.accent)[0]
    if not 0.54 < hue < 0.7:
        hue = 0.62
    ink = np.array(colorsys.hls_to_rgb(hue, 0.15, 0.62))
    indigo = np.array(colorsys.hls_to_rgb(hue, 0.29, 0.6))
    blue = np.array(colorsys.hls_to_rgb(hue - 0.02, 0.5, 0.42))
    foam = np.array(colorsys.hls_to_rgb(0.12, 0.95, 0.6))
    seal = np.array(colorsys.hls_to_rgb(0.012, 0.47, 0.66))

    turns = [(canvas.x, canvas.y), (canvas.y, size - canvas.x),
             (size - canvas.x, size - canvas.y), (size - canvas.y, canvas.x)]

    for x, y in turns:
        strip = (x >= corner_size) & (x < corner_size + period) & (y < corner_size)
        corner = (x < corner_size) & (y < corner_size)
        region = strip | corner
        # Each crest swells slowly and falls short, like a wave about to break.
        phase = np.clip(((x - corner_size) % crest) / crest, 0, 1)
        edge = level + np.where(strip, rise * np.sin(math.pi * phase ** 1.8), 0)

        def cover(start, end):
            return np.clip(canvas.d - start + 0.5, 0, 1) * np.clip(end - canvas.d + 0.5, 0, 1) * region

        canvas.paint(ink, cover(0.6, edge + 1.1))
        canvas.paint(indigo, cover(1.6, edge))
        canvas.paint(blue, cover(1.6, 3.1))
        canvas.paint(foam, cover(edge - 2.0, edge))

    # The seal sits in the sea, on the diagonal of each corner.
    offset = thickness + radius - (radius + 3.4) * SQRT1_2
    fx = np.minimum(canvas.x, size - canvas.x)
    fy = np.minimum(canvas.y, size - canvas.y)
    lozenge = np.abs(fx - offset) + np.abs(fy - offset)
    canvas.paint(ink, np.clip(4.4 - lozenge + 0.5, 0, 1))
    canvas.paint(seal, np.clip(3.3 - lozenge + 0.5, 0, 1))
    return canvas, 1, True


def cards(palette, radius):
    """A strand of pink gum stretched round the window, glossy on its outer side, on which the
    four suits of a deck are stuck in turn along each side: the spade and the club in cream, the
    heart and the diamond in red, each standing with its head away from the window.

    Each side is drawn in the frame of the top one, the image being turned a quarter each time,
    together with the corner at its left."""
    thickness = 15
    line = 7.0
    pip = 4.7
    period = 176
    canvas = Canvas(thickness=thickness, inset=radius, period=period, radius=radius)
    size, corner_size = canvas.size, canvas.slice

    gum = np.array(colorsys.hls_to_rgb(0.895, 0.68, 0.82))
    deep = np.array(colorsys.hls_to_rgb(0.87, 0.44, 0.62))
    cream = np.array(colorsys.hls_to_rgb(0.1, 0.93, 0.45))
    red = np.array(colorsys.hls_to_rgb(0.965, 0.56, 0.8))

    # Each suit as a signed distance, about (0, 0), `v` growing away from the window.
    def heart(u, v):
        lobes = np.minimum(np.hypot(u - 0.5 * pip, v - 0.25 * pip),
                           np.hypot(u + 0.5 * pip, v - 0.25 * pip)) - 0.55 * pip
        point = np.maximum(0.78 * np.abs(u) - 0.62 * v - 0.62 * pip, v - 0.25 * pip)
        return np.minimum(lobes, point)

    def stem(u, v):
        return np.maximum(np.abs(u) - (0.1 * pip + 0.45 * (-v - 0.3 * pip)),
                          np.maximum(-v - pip, v + 0.3 * pip))

    def spade(u, v):
        return np.minimum(heart(u, 0.15 * pip - v), stem(u, v))

    def club(u, v):
        leaves = np.minimum(np.hypot(u, v - 0.5 * pip),
                            np.minimum(np.hypot(u - 0.52 * pip, v + 0.1 * pip),
                                       np.hypot(u + 0.52 * pip, v + 0.1 * pip))) - 0.45 * pip
        return np.minimum(leaves, stem(u, v))

    def diamond(u, v):
        return (1.3 * np.abs(u) + np.abs(v) - pip) * 0.6

    suits = ((22, spade, cream), (66, heart, red), (110, club, cream), (154, diamond, red))

    turns = [(canvas.x, canvas.y), (canvas.y, size - canvas.x),
             (size - canvas.x, size - canvas.y), (size - canvas.y, canvas.x)]

    for x, y in turns:
        strip = (x >= corner_size) & (x < corner_size + period) & (y < corner_size)
        corner = (x < corner_size) & (y < corner_size)
        region = strip | corner
        across = canvas.d - line
        canvas.paint(np.zeros(3), 0.25 * np.clip(1.9 - np.abs(across + 0.8) + 0.5, 0, 1) * region)
        canvas.paint(deep, np.clip(1.7 - np.abs(across) + 0.5, 0, 1) * region)
        canvas.paint(gum, np.clip(1.0 - np.abs(across - 0.3) + 0.5, 0, 1) * region)
        canvas.paint(np.ones(3), 0.55 * np.clip(0.35 - np.abs(across - 0.8) + 0.5, 0, 1) * region)

        for position, shape, tint in suits:
            distance = shape(x - corner_size - position, (thickness - y) - line)
            canvas.paint(np.zeros(3), 0.45 * np.clip(1.3 - distance + 0.5, 0, 1) * strip)
            canvas.paint(tint, np.clip(0.5 - distance, 0, 1) * strip)
    return canvas, 1, True


def neon(palette, radius):
    """A neon sign round the window: a thin orange tube with its halo, held clear of a rail of
    dark metal by a clip here and there along each side. The tube is made of lengths that end in
    blackened caps, with a gap between two of them in the middle of each strip. The rail widens
    into a gusset round each corner, which carries a short arc of cyan tube outside the orange
    one.

    Each side is drawn in the frame of the top one, the image being turned a quarter each time,
    together with the corner at its left. The rail and the tube are the same wherever a strip
    starts or ends; the gusset and the cyan arc lie wholly inside the corner square."""
    thickness = 14
    line = 5.5
    rail = 9.0
    gusset = 3.5
    period = 160
    clips = (40, 120)
    gap = 80
    canvas = Canvas(thickness=thickness, inset=radius, period=period, radius=radius)
    size, corner_size = canvas.size, canvas.slice

    metal = toned(palette.background, luminance=0.07, max_saturation=0.3)
    rim = toned(palette.background, luminance=0.3, max_saturation=0.25)
    ember = np.array(colorsys.hls_to_rgb(0.04, 0.57, 1.0))
    cool_hue = hls(palette.glow)[0]
    cyan = np.array(colorsys.hls_to_rgb(cool_hue if 0.44 < cool_hue < 0.6 else 0.5, 0.62, 0.85))

    def tube(color, distance, mask, girth, reach):
        """A lit tube where `distance` to its axis is small: its halo, which dies out `reach`
        away, its glass and its white-hot heart."""
        fade = np.clip(1 - distance / reach, 0, 1)
        canvas.paint(color, 0.55 * np.exp(-distance / (0.3 * reach)) * fade * mask)
        canvas.paint(color, np.clip(girth - distance + 0.5, 0, 1) * mask)
        canvas.paint(mix(color, np.ones(3), 0.65), np.clip(0.3 * girth - distance + 0.5, 0, 1) * mask)

    turns = [(canvas.x, canvas.y), (canvas.y, size - canvas.x),
             (size - canvas.x, size - canvas.y), (size - canvas.y, canvas.x)]

    for x, y in turns:
        strip = (x >= corner_size) & (x < corner_size + period) & (y < corner_size)
        corner = (x < corner_size) & (y < corner_size)
        region = strip | corner
        along = x - corner_size
        outside = canvas.d > 0.5

        # The rail, wider round the corner, with a worn rim along its outer edge.
        swell = np.clip(np.minimum(corner_size - x, corner_size - y) / 9, 0, 1) * corner
        swell = swell * swell * (3 - 2 * swell)
        edge = rail + gusset * swell
        canvas.paint(metal, 0.94 * np.clip(canvas.d - 1 + 0.5, 0, 1)
                     * np.clip(edge - canvas.d + 0.5, 0, 1) * region)
        canvas.paint(canvas.by_side(rim, mix(rim, metal, 0.5)),
                     0.8 * np.clip(0.5 - np.abs(canvas.d - edge + 0.5) + 0.5, 0, 1) * region)

        # The orange tube; in a strip it stops either side of the gap.
        across = np.abs(canvas.d - line)
        past_end = np.where(strip, np.maximum(4 - np.abs(along - gap), 0), 0)
        tube(ember, np.hypot(across, past_end), region * outside, 1.05, thickness - line)
        cap = strip & (np.abs(np.abs(along - gap) - 5.5) < 1.5)
        canvas.paint(metal, np.clip(1.6 - across + 0.5, 0, 1) * cap)

        for position in clips:
            clip = strip & (np.abs(along - position) < 1.5)
            canvas.paint(rim, np.clip(2.6 - across + 0.5, 0, 1) * clip)
            canvas.paint(metal, np.clip(1.0 - np.abs(canvas.d - line - 3.4) + 0.5, 0, 1) * clip)

        # The cyan arc, about the centre the corner is rounded from.
        turn = np.arctan2(corner_size - y, corner_size - x) - math.pi / 4
        arc = line + 5.0
        beyond = np.maximum(np.abs(turn) * (radius + arc) - 0.36 * (radius + arc), 0)
        tube(cyan, np.hypot(canvas.d - arc, beyond), corner * outside, 0.8, 4.0)
    return canvas, 1, True


def stars(palette, radius):
    """A star chart engraved in gold round the window: a band of night blue that carries a fine
    gold rule, doubled by a fainter one near its outer edge. Along each side the rule is a
    constellation: it breaks to let through small five-pointed stars and points, and a few
    stray points lie beside it. A larger star shines on the rule in the middle of each corner,
    between two points that close the ends of the sides.

    Each side is drawn in the frame of the top one, the image being turned a quarter each time,
    together with the corner at its left. The stars of a side are small and far apart, so that
    the far end of a strip, cut wherever the side ends, seldom falls on one."""
    thickness = 14
    line = 5.5
    period = 168
    # Each star of a side: where it stands along the strip, its radius and its turn in degrees.
    side_stars = ((30, 3.5, 8), (114, 2.8, -14))
    # Points on the rule, then stray ones: position along the strip and distance from the
    # native border.
    on_rule = (72, 150)
    strays = ((14, 9.0), (52, 2.2), (93, 8.6), (133, 2.4), (160, 9.2))
    canvas = Canvas(thickness=thickness, inset=radius, period=period, radius=radius)
    size, corner_size = canvas.size, canvas.slice
    d = canvas.d

    night_hue = hls(palette.background)[0] if hls(palette.background)[2] > 0.05 else 0.61
    night = np.array(colorsys.hls_to_rgb(night_hue, 0.07, 0.44))
    gold = np.array(colorsys.hls_to_rgb(0.118, 0.68, 0.44))
    pale = np.array(colorsys.hls_to_rgb(0.128, 0.85, 0.62))

    def star(u, v, reach, turn):
        """Coverage of a five-pointed star about the origin of the `u`, `v` offsets."""
        fifth = 2 * math.pi / 5
        angle = (np.arctan2(v, u) - math.radians(turn) + math.pi / 2) % fifth
        angle = np.minimum(angle, fifth - angle)
        inner = 0.44 * reach
        half = fifth / 2
        edge = reach * inner * math.sin(half) / (reach * np.sin(angle) + inner * np.sin(half - angle))
        return np.clip(edge - np.hypot(u, v) + 0.5, 0, 1)

    def dot(u, v, reach):
        return np.clip(reach - np.hypot(u, v) + 0.5, 0, 1)

    canvas.paint(night, 0.9 * canvas.band(-0.5, thickness - 3) + 0.9 * np.clip(1 - (d - thickness + 3.5) / 2.5, 0, 1) * (d > thickness - 3))
    canvas.paint(gold, 0.4 * canvas.band(thickness - 4.5, thickness - 3.7))

    turns = [(canvas.x, canvas.y), (canvas.y, size - canvas.x),
             (size - canvas.x, size - canvas.y), (size - canvas.y, canvas.x)]
    anchor = corner_size - (radius + line) * SQRT1_2

    for x, y in turns:
        strip = (x >= corner_size) & (x < corner_size + period) & (y < corner_size)
        corner = (x < corner_size) & (y < corner_size)
        along = x - corner_size
        depth = thickness - y

        # What stands on the rule, each with the room the rule leaves it.
        marks = [(along - position, depth - line, reach, turn, strip, gold)
                 for position, reach, turn in side_stars]
        marks.append((x - anchor, y - anchor, 6.4, 20, corner, pale))
        points = [(along - position, depth - line, 1.3, strip) for position in on_rule]
        points += [(u - (corner_size - 4.5), (thickness - v) - line, 1.3, corner)
                   for u, v in ((x, y), (y, x))]

        room = np.zeros_like(d)
        for u, v, reach, _, mask, _ in marks:
            room = np.maximum(room, dot(u, v, reach + 2.5) * mask)
        for u, v, reach, mask in points:
            room = np.maximum(room, dot(u, v, reach + 2.2) * mask)
        canvas.paint(gold, 0.9 * canvas.band(line - 0.5, line + 0.5) * (1 - room) * (strip | corner))

        for u, v, reach, turn, mask, tint in marks:
            canvas.paint(tint, star(u, v, reach, turn) * mask)
        for u, v, reach, mask in points:
            canvas.paint(gold, dot(u, v, reach) * mask)
        for position, height in strays:
            canvas.paint(gold, 0.75 * dot(along - position, depth - height, 0.9) * strip)
    return canvas, 1, True


def spectrum(palette, radius):
    """One fine line of light round the window, on a dark hairline: green along the top, yellow
    down the left, pink down the right and magenta along the bottom, each side running into the
    next through the colours between them round the corner they share."""
    canvas = Canvas(thickness=6, inset=radius, period=8, radius=radius)
    stops = np.array([from_hex(value) for value in ("#3fe38a", "#f1e44c", "#ff9c47", "#ff5b8d", "#cf4df2")])
    # Where each side stands in the run of colours, from 0 at the first to 1 at the last.
    top, left, right, bottom = 0.0, 0.3, 0.72, 1.0
    gy, gx = np.gradient(canvas.d)
    place = (top * np.maximum(-gy, 0) ** 2 + left * np.maximum(-gx, 0) ** 2
             + right * np.maximum(gx, 0) ** 2 + bottom * np.maximum(gy, 0) ** 2)
    place = np.clip(place, 0, 1) * (len(stops) - 1)
    index = np.minimum(place.astype(int), len(stops) - 2)
    amount = (place - index)[..., None]
    light = stops[index] * (1 - amount) + stops[index + 1] * amount

    hue = hls(palette.background)[0] if hls(palette.background)[2] > 0.04 else 0.6
    canvas.paint(np.array(colorsys.hls_to_rgb(hue, 0.07, 0.25)), 0.92 * canvas.band(-0.5, 4.6))
    canvas.paint(light, canvas.band(1.3, 3.3))
    return canvas, 1, True


def shards(palette, radius):
    """A plain dark turquoise fillet round the window, on a black hairline, with low-poly shards
    at the corners only: three flat triangles with straight edges stand behind the fillet round
    each corner, a tall vivid one pointing out along the diagonal between two lower dark ones
    that run a little way along both sides, over darker triangles that fill the gaps between
    their points. The tall shard of the bottom right corner is red.

    Each corner is drawn in the frame of the top left one, the image being turned a quarter
    each time, the same on both sides of its diagonal. Its shards lie wholly inside its corner
    square."""
    thickness = 24
    reach = 26
    base = 1.0
    fillet = 2.8
    joint = 0.9
    canvas = Canvas(thickness=thickness, inset=radius + reach, period=8, radius=radius)
    size, corner_size = canvas.size, canvas.slice
    centre = thickness + radius

    hue = hls(palette.glow)[0]
    hue = hue if 0.45 < hue < 0.56 else 0.505
    deep, dark, mid = (np.array(colorsys.hls_to_rgb(hue, lum, 0.55)) for lum in (0.13, 0.3, 0.26))
    vivid = np.array(colorsys.hls_to_rgb(hue, 0.5, 0.64))
    red = from_hex("#c22f24")

    def shard(x, y, points):
        """Coverage of the convex polygon `points`, drawn a little inside its outline so that
        two neighbours leave a joint between them."""
        count = len(points)
        turn = sum(points[i][0] * points[(i + 1) % count][1]
                   - points[(i + 1) % count][0] * points[i][1] for i in range(count))
        inside = np.full(x.shape, np.inf)
        for i in range(count):
            (x1, y1), (x2, y2) = points[i], points[(i + 1) % count]
            cross = (x2 - x1) * (y - y1) - (y2 - y1) * (x - x1)
            inside = np.minimum(inside, math.copysign(1, turn) * cross / math.hypot(x2 - x1, y2 - y1))
        return np.clip(inside + 0.5 - joint / 2, 0, 1)

    # The shards of the top side of a corner; those of its left side are their mirror images
    # in the diagonal. `foot` lies on the fillet where the tall shard meets the low one.
    foot = (centre - (radius + 1.5) * math.sin(math.radians(14)), centre - (radius + 1.5) * math.cos(math.radians(14)))
    peak = (3.0, 3.0)
    low = (centre + 2.0, 6.0)
    end = (corner_size, thickness - 1.5)
    mirrored = lambda points: [(py, px) for px, py in points]
    turns = [(canvas.x, canvas.y), (canvas.y, size - canvas.x),
             (size - canvas.x, size - canvas.y), (size - canvas.y, canvas.x)]
    for number, (x, y) in enumerate(turns):
        corner = (x < corner_size) & (y < corner_size)
        for points in ([peak, low, foot], [foot, low, end]):
            tone = deep if points[0] is peak else dark
            canvas.paint(tone, shard(x, y, points) * corner)
            canvas.paint(tone, shard(x, y, mirrored(points)) * corner)
        tall = red if number == 2 else vivid
        canvas.paint(tall, shard(x, y, [peak, foot, mirrored([foot])[0]]) * corner)

    canvas.paint(np.zeros(3), 0.9 * canvas.band(-0.5, fillet + 0.8))
    canvas.paint(mid, canvas.band(base, fillet))
    return canvas, 1, True


def pines(palette, radius):
    """A strip of night country round the window, between two fine rules: a night blue one that
    hugs the window and a violet hairline further out. Along the top, small pines stand on the
    blue rule in twos and threes, with a lookout cabin among them whose window is lit; along the
    bottom they stand on the violet one, so that every tree is upright. The sides carry the two
    rules and a few stars, and a lit window is set between the rules in the middle of each
    corner.

    Each side is drawn in the frame of the top one, the image being turned a quarter each time,
    together with the corner at its left. The rules are the same wherever a strip starts or ends;
    the trees stand in small groups far apart, so that the far end of a strip, cut wherever the
    side ends, seldom falls on one."""
    thickness = 17
    inner = 2.6
    outer = 14.6
    period = 320
    # Each pine: where it stands along the strip, its height and half its width.
    top_pines = ((34, 10.0, 4.0), (44, 7.0, 3.0), (55, 8.8, 3.6), (136, 8.0, 3.3), (146, 10.4, 4.2),
                 (226, 7.2, 3.0), (236, 9.6, 3.9), (247, 7.8, 3.2), (290, 8.6, 3.5))
    bottom_pines = ((56, 9.4, 3.8), (66, 7.0, 3.0), (118, 10.0, 4.0), (129, 8.2, 3.4),
                    (139, 6.8, 2.9), (206, 8.8, 3.6), (270, 10.2, 4.1), (281, 7.6, 3.2))
    cabin = 186
    # Stars on the sides: position along the strip and distance from the native border.
    stars = ((46, 10.4), (121, 6.4), (173, 11.2), (236, 7.0), (298, 9.4))
    canvas = Canvas(thickness=thickness, inset=radius, period=period, radius=radius)
    size, corner_size = canvas.size, canvas.slice

    night = np.array(colorsys.hls_to_rgb(0.645, 0.4, 0.55))
    violet = np.array(colorsys.hls_to_rgb(0.745, 0.58, 0.5))
    lamp = np.array(colorsys.hls_to_rgb(0.115, 0.61, 1.0))
    pale = np.array(colorsys.hls_to_rgb(0.6, 0.86, 0.6))

    def pine(u, v, height, half):
        """Coverage of a pine about the foot of the `u`, `v` offsets, `v` growing towards its
        tip: three tiers, each wider than the one above and narrow where it starts."""
        down = np.clip(1 - v / height, 0, 1)
        tier = np.minimum(np.floor(down * 3), 2)
        part = down * 3 - tier
        reach = half * (tier + 1) / 3 * np.where(tier == 0, part, 0.4 + 0.6 * part)
        return (np.clip(reach - np.abs(u) + 0.5, 0, 1) * np.clip(v + 0.5, 0, 1)
                * np.clip(height - v + 0.5, 0, 1))

    def roof(u, v, height, half):
        """Coverage of a roof about the middle of its eaves, `v` growing towards its peak."""
        reach = half * np.clip(1 - v / height, 0, 1)
        return np.clip(reach - np.abs(u) + 0.5, 0, 1) * np.clip(v + 0.5, 0, 1)

    def box(u, v, half_width, low, high):
        return (np.clip(half_width - np.abs(u) + 0.5, 0, 1) * np.clip(v - low + 0.5, 0, 1)
                * np.clip(high - v + 0.5, 0, 1))

    turns = [(canvas.x, canvas.y), (canvas.y, size - canvas.x),
             (size - canvas.x, size - canvas.y), (size - canvas.y, canvas.x)]
    anchor = corner_size - (radius + (inner + outer) / 2) * SQRT1_2

    for side, (x, y) in enumerate(turns):
        strip = (x >= corner_size) & (x < corner_size + period) & (y < corner_size)
        corner = (x < corner_size) & (y < corner_size)
        region = strip | corner
        along = x - corner_size
        depth = thickness - y

        canvas.paint(np.zeros(3), 0.25 * np.clip(1.6 - np.abs(canvas.d - inner + 0.6) + 0.5, 0, 1) * region)
        canvas.paint(night, np.clip(1.1 - np.abs(canvas.d - inner) + 0.5, 0, 1) * region)
        canvas.paint(violet, np.clip(0.5 - np.abs(canvas.d - outer) + 0.5, 0, 1) * region)

        if side == 0:
            for position, height, half in top_pines:
                canvas.paint(night, pine(along - position, depth - inner - 1, height, half) * strip)
            # The cabin: a wall under a roof wider than it, with one lit window.
            u, v = along - cabin, depth - inner - 1
            canvas.paint(night, box(u, v, 4.5, 0, 5.4) * strip)
            canvas.paint(night, roof(u, v - 4.6, 4.2, 8.0) * strip)
            canvas.paint(lamp, box(u, v, 2.0, 1.2, 3.8) * strip)
        elif side == 2:
            for position, height, half in bottom_pines:
                canvas.paint(violet, pine(along - position, outer - depth, height, half) * strip)
        else:
            for position, height in stars:
                canvas.paint(pale, 0.85 * np.clip(0.8 - np.hypot(along - position, depth - height) + 0.5, 0, 1) * strip)

        diamond = np.abs(x - anchor) + np.abs(y - anchor)
        canvas.paint(np.zeros(3), 0.3 * np.clip(3.6 - diamond + 0.5, 0, 1) * corner)
        canvas.paint(lamp, np.clip(2.4 - diamond + 0.5, 0, 1) * corner)
    return canvas, 1, True


STYLES = {"aurora": aurora, "bezel": bezel, "deco": deco, "ribbon": ribbon, "pixel": pixel,
          "vines": vines, "cyber": cyber,
          "machine": machine, "steam": steam, "lights": lights, "blossom": blossom,
          "eaves": eaves, "waves": waves, "cards": cards, "neon": neon,
          "stars": stars,
          "spectrum": spectrum,
          "shards": shards,
          "pines": pines}


# Output ------------------------------------------------------------------------------------------

def hypr_option(name, default):
    """Integer value of a Hyprland option, or `default` outside a session."""
    try:
        reply = subprocess.run(["hyprctl", "-j", "getoption", name], capture_output=True,
                               text=True, timeout=5)
        return int(json.loads(reply.stdout)["int"])
    except (OSError, subprocess.SubprocessError, ValueError, KeyError, TypeError):
        return default


def render(colors, rounding, border_size, names):
    """Returns {style: (image, meta)} for the `names` styles, where meta holds the plugin options
    of the style."""
    palette = Palette(colors)
    frames = {}
    for name in names:
        canvas, scale, smooth = STYLES[name](palette, rounding + border_size)
        frames[name] = (canvas.image(), {
            "image": os.path.join(OUTPUT_DIR, name + ".png"),
            "sizes": canvas.slice,
            "insets": canvas.inset,
            "scale": scale,
            "smooth": smooth,
        })
    return frames


LUA_ENTRY = re.compile(r"^  (\w+) = (\{ .* \}),$")


def read_lua_entries():
    """{style: its table in borders.lua, as written}, empty when the file is missing."""
    try:
        with open(META_PATH) as handle:
            matches = (LUA_ENTRY.match(line) for line in handle)
            return {m.group(1): m.group(2) for m in matches if m and m.group(1) in STYLES}
    except FileNotFoundError:
        return {}


def render_lua(frames, kept):
    """borders.lua for the `frames` just drawn and the `kept` entries of the previous file."""
    entries = dict(kept)
    for name, (_, meta) in frames.items():
        fields = ", ".join("%s = %s" % (key, json.dumps(value)) for key, value in meta.items())
        entries[name] = "{ %s }" % fields
    lines = ["return {\n"]
    lines += ["  %s = %s,\n" % (name, entries[name]) for name in STYLES if name in entries]
    lines.append("}\n")
    return "".join(lines)


def write_atomic(path, write):
    fd, tmp_path = tempfile.mkstemp(dir=os.path.dirname(path), prefix=".tmp-")
    try:
        with os.fdopen(fd, "wb") as handle:
            write(handle)
        os.chmod(tmp_path, 0o644)
        os.replace(tmp_path, path)
    except BaseException:
        if os.path.exists(tmp_path):
            os.unlink(tmp_path)
        raise


def main():
    names = sys.argv[1:]
    if names == ["--list"]:
        print("\n".join(STYLES))
        return 0
    unknown = [name for name in names if name not in STYLES]
    if unknown:
        print("gen-borders: unknown style %s; styles: %s" % (", ".join(unknown), " ".join(STYLES)),
              file=sys.stderr)
        return 2
    with open(COLORS_PATH) as handle:
        colors = json.load(handle)
    frames = render(colors,
                    hypr_option("decoration:rounding", DEFAULT_ROUNDING),
                    hypr_option("general:border_size", DEFAULT_BORDER_SIZE),
                    names or list(STYLES))
    kept = read_lua_entries() if names else {}
    os.makedirs(OUTPUT_DIR, exist_ok=True)
    for image, meta in frames.values():
        write_atomic(meta["image"], lambda handle: image.save(handle, "PNG"))
    write_atomic(META_PATH, lambda handle: handle.write(render_lua(frames, kept).encode()))


if __name__ == "__main__":
    sys.exit(main())
