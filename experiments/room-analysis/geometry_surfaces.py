"""Yerel oda deneyi ve önizleme için ortak yüzey işlemleri."""

import cv2
import numpy as np


def color_at(source, x, y, radius=5):
    return np.median(source[y-radius:y+radius+1, x-radius:x+radius+1], axis=(0, 1))


def surface(source, x, y, samples, falloff=90):
    """Temiz örneklerle duvarın renk ve ışık geçişini devam ettir."""
    result = np.zeros((*x.shape, 3), np.float32)
    weight_sum = np.zeros(x.shape, np.float32)
    for sx, sy in samples:
        weight = 1 / (((x-sx)**2 + (y-sy)**2 + falloff**2) ** 1.65)
        result += weight[..., None] * color_at(source, sx, sy)
        weight_sum += weight
    return result / weight_sum[..., None]


def parquet(source, x, y, donor, light, stretch=(1.0, 1.0), soften_repeat=False):
    # Temiz parke dörtlüsünü düz dokuya aç, sonra oda perspektifine geri
    # projekte et. Yansıtmalı tekrar, örnek sınırındaki keskin dikişi azaltır.
    quad = np.float32(donor)
    tile_size = (256, 128)
    tile_quad = np.float32([(0, 0), (255, 0), (255, 127), (0, 127)])
    transform = cv2.getPerspectiveTransform(quad, tile_quad)
    tile = cv2.warpPerspective(source, transform, tile_size).astype(np.float32)
    smooth = cv2.GaussianBlur(tile, (0, 0), 24)
    tile = tile - 0.78 * (smooth - np.mean(smooth, axis=(0, 1)))
    d = transform[2, 0]*x + transform[2, 1]*y + transform[2, 2]
    d = np.maximum(d, 0.35)
    u = (transform[0, 0]*x + transform[0, 1]*y + transform[0, 2]) / d
    v = (transform[1, 0]*x + transform[1, 1]*y + transform[1, 2]) / d
    mapped = cv2.remap(
        tile, (u*stretch[0]).astype(np.float32), (v*stretch[1]).astype(np.float32),
        cv2.INTER_LINEAR, borderMode=cv2.BORDER_REFLECT_101,
    )
    if soften_repeat:
        u2 = (u * .63 + 40*np.sin(v/310)).astype(np.float32)
        v2 = (v * .81 + 57*np.sin(u/470)).astype(np.float32)
        second = cv2.remap(tile, u2, v2, cv2.INTER_LINEAR, borderMode=cv2.BORDER_REFLECT_101)
        mapped = .55*mapped + .45*second
    return mapped + light[..., None]


def compose_surfaces(y, boundary, trim_top, wall, board, floor):
    # Süpürgelik ayrı bir şerit. Yatay kalınlık perspektifte daralır.
    depth = np.maximum(1, boundary-trim_top)
    profile = (boundary-y) / depth
    shade = 12*np.exp(-((profile-.88)/.17)**2) - 18*np.exp(-((profile-.08)/.16)**2)
    rendered = np.where((y < trim_top)[..., None], wall, board + shade[..., None])
    return np.where((y >= boundary)[..., None], floor, rendered)
