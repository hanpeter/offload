# -*- coding: utf-8 -*-
"""Write a minimal MP4 dated 2026-03-15 to the given path, for the Docker image smoke test."""
import struct
import sys

# 2026-03-15 in QuickTime time, which counts seconds from 1904
TIMESTAMP = 1773570030 + 2082844800


def box(box_type, body):
    return struct.pack('>I4s', len(body) + 8, box_type) + body


matrix = (0x10000, 0, 0, 0, 0x10000, 0, 0, 0, 0x40000000)
mvhd = (struct.pack('>IIIII', 0, TIMESTAMP, TIMESTAMP, 1000, 1000) + struct.pack('>IH10x', 0x10000, 0x100)
        + struct.pack('>9I', *matrix) + bytes(24) + struct.pack('>I', 2))

with open(sys.argv[1], 'wb') as f:
    f.write(box(b'ftyp', b'isom\0\0\2\0isommp41') + box(b'moov', box(b'mvhd', mvhd)) + box(b'mdat', bytes(16)))
