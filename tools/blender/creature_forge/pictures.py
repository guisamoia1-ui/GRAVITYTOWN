"""PNG in and out with numpy and zlib only (Blender ships no imaging library that is always there)."""
import struct
import zlib

import numpy as np


def save(path, a):
    a = np.clip(np.round(np.asarray(a)), 0, 255).astype(np.uint8)
    if a.ndim == 2:
        a = a[..., None]
    h, w, k = a.shape
    kind = {1: 0, 2: 4, 3: 2, 4: 6}[k]
    # "up" filter: good for smooth pictures, simple to write
    up = np.zeros_like(a)
    up[1:] = a[:-1]
    d = (a.astype(int) - up.astype(int)).astype(np.uint8).reshape(h, -1)
    raw = np.concatenate([np.full((h, 1), 2, np.uint8), d], axis=1).tobytes()

    def chunk(tag, data):
        return struct.pack(">I", len(data)) + tag + data + struct.pack(">I", zlib.crc32(tag + data))

    with open(path, "wb") as f:
        f.write(b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", w, h, 8, kind, 0, 0, 0)) + chunk(b"IDAT", zlib.compress(raw, 9)) + chunk(b"IEND", b""))


def load(path):
    data = open(path, "rb").read()
    at, idat, head = 8, b"", None
    while at < len(data):
        n, tag = struct.unpack(">I4s", data[at:at + 8])
        body = data[at + 8:at + 8 + n]
        if tag == b"IHDR":
            head = struct.unpack(">IIBBBBB", body)
        elif tag == b"IDAT":
            idat += body
        at += 12 + n
    w, h, depth, kind = head[:4]
    assert depth == 8
    k = {0: 1, 2: 3, 4: 2, 6: 4}[kind]
    raw = np.frombuffer(zlib.decompress(idat), np.uint8).reshape(h, 1 + w * k)
    out = np.zeros((h, w * k), np.uint8)
    for y in range(h):
        f, line = raw[y, 0], raw[y, 1:].astype(int)
        up = out[y - 1].astype(int) if y else np.zeros(w * k, int)
        if f == 0:
            out[y] = line
        elif f == 2:
            out[y] = (line + up) & 255
        else:
            cur = np.zeros(w * k, int)
            for x in range(w * k):
                a = cur[x - k] if x >= k else 0
                b, c = up[x], (up[x - k] if x >= k else 0)
                if f == 1:
                    p = a
                elif f == 3:
                    p = (a + b) // 2
                else:
                    q = a + b - c
                    pa, pb, pc = abs(q - a), abs(q - b), abs(q - c)
                    p = a if pa <= pb and pa <= pc else (b if pb <= pc else c)
                cur[x] = (line[x] + p) & 255
            out[y] = cur
    return out.reshape(h, w, k)
