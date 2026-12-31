#!/usr/bin/env python3
"""
Reproducible binary patches for Samsung Galaxy M13 (SM-M135M, Binary E M135MUBSEEZE2)
running 64-bit LineageOS 23.2 (Android 16) on top of a21s-common 64-bit vendor HALs.

1. libexynoscamera3.so:
   - Adjusts sensor capabilities/geometry and sets 1.039mm focal length for the
     5MP Ultrawide GC5035 (0.5x) alongside 50MP S5KJN1 (1x), 2MP GC02M1 (depth),
     and 8MP GC08A3 (front).

2. libbauthserver.so:
   - Works around a heap overflow in Samsung Binary E Goodix TA
     (00000000-0000-0000-0000-46494e474502 v8.0.0.3), where opCode=2 / 0x24
     writes 79,556 bytes of calibration data into a 40,960-byte TEE_Malloc(0xa000)
     buffer -> SIGSEGV in /lib64/libtzsl.so. Forces opCode=1 (normal init,
     which still runs gf_milan_update_base and saves a valid 23KB calib.dat in
     fpSessionClose) and zeros out_data_len in ~FPBAuthService cleanup.
   - Bypasses the 9 Metadata v2-only header size checks (be32(buf) + 0x74 == len)
     so Binary E Metadata v3 templates/calibration enroll, store, and verify cleanly.
"""

import argparse
import pathlib
import struct
import sys

CAMERA_PATCHES = [
    (0xEC05D, bytes.fromhex("42"), bytes.fromhex("4a")),
    (0xEC065, bytes.fromhex("4e"), bytes.fromhex("6e")),
    (0xEC0A1, bytes.fromhex("f600"), bytes.fromhex("2201")),
    (0xEC0B0, bytes.fromhex("a207"), bytes.fromhex("0209")),
    (0xEC0BC, bytes.fromhex("3201"), bytes.fromhex("f0d4")),
    (0xEC0D4, bytes.fromhex("02"), bytes.fromhex("42")),
    (0xEC0E4, bytes.fromhex("b2b2"), bytes.fromhex("f4c8")),
    (0xEC0E8, bytes.fromhex("2bfcffb0601943fd2b"), bytes.fromhex("a8f0a752a80e04b923")),
    (0xEC0F4, bytes.fromhex("615941fd2bfcffd0"), bytes.fromhex("63a005918f000014")),
    (0xEC1F9, bytes.fromhex("1a"), bytes.fromhex("1b")),
    (
        0xEC6FC,
        bytes.fromhex("ffc301d1fd7b04a9f65705a9f44f06a9fd03019155d03bd5a81640f9f403012af30300aa16200791"),
        bytes.fromhex("fd7bbea9f30b00f9f30300aaadd400947fc61039c821805268be05b9f30b40f9fd7bc2a8c0035fd6"),
    ),
]

BAUTH_PATCHES = [
    # Avoid 79KB -> 40KB Goodix TA heap overflow on opCode=2 / 0x24 / ~FPBAuthService
    (0x4AE84, 0x5280005C, 0x5280003C),  # common_prepare: mov w28, #2 -> mov w28, #1
    (0x4AF08, 0x5280005C, 0x5280003C),  # common_prepare: mov w28, #2 -> mov w28, #1
    (0x4B1BC, 0x5280049C, 0x5280003C),  # common_prepare: mov w28, #0x24 -> mov w28, #1
    (0x45AA0, 0x52940016, 0x2A1F03F6),  # ~FPBAuthService: mov w22, #0xa000 -> mov w22, wzr
    # Accept Binary E Metadata v3 templates/calibration (bypass v2-only size checks)
    (0x29D24, 0x54000721, 0xD503201F),  # readATemplate: b.ne -> nop
    (0x2A430, 0x54000801, 0xD503201F),  # readAllTemplates: b.ne -> nop
    (0x43E9C, 0x54000081, 0xD503201F),  # check_file_size: b.ne -> nop
    (0x45BAC, 0x54000341, 0xD503201F),  # ~FPBAuthService: b.ne -> nop
    (0x46904, 0x54008881, 0xD503201F),  # check_opcode: b.ne -> nop
    (0x4A0F0, 0x54000561, 0xD503201F),  # fp_sig_handler: b.ne -> nop
    (0x4B058, 0x54000BA1, 0xD503201F),  # common_prepare: b.ne -> nop
    (0x61784, 0x54001CE1, 0xD503201F),  # update_matcher: b.ne -> nop
    (0x61E48, 0x54000501, 0xD503201F),  # update_qfs_calib: b.ne -> nop
]


def patch_camera(path: pathlib.Path) -> None:
    data = bytearray(path.read_bytes())
    for off, old, new in CAMERA_PATCHES:
        cur = bytes(data[off : off + len(old)])
        if cur == new:
            continue
        if cur != old:
            raise ValueError(
                f"{path.name}@{off:#x}: unexpected bytes {cur.hex()} (expected {old.hex()})"
            )
        data[off : off + len(new)] = new
    path.write_bytes(data)
    print(f"[OK] Patched {path}")


def patch_bauth(path: pathlib.Path) -> None:
    data = bytearray(path.read_bytes())
    for off, old, new in BAUTH_PATCHES:
        cur = struct.unpack_from("<I", data, off)[0]
        if cur == new:
            continue
        if cur != old:
            raise ValueError(
                f"{path.name}@{off:#x}: unexpected insn {cur:#010x} (expected {old:#010x})"
            )
        struct.pack_into("<I", data, off, new)
    path.write_bytes(data)
    print(f"[OK] Patched {path}")


def main() -> int:
    parser = argparse.ArgumentParser(description="Patch SM-M135M vendor HAL blobs")
    parser.add_argument("vendor_root", type=pathlib.Path, help="Extracted /vendor directory")
    args = parser.parse_args()

    cam = args.vendor_root / "lib64" / "libexynoscamera3.so"
    bauth = args.vendor_root / "lib64" / "libbauthserver.so"

    if cam.exists():
        patch_camera(cam)
    else:
        print(f"[WARN] Not found: {cam}", file=sys.stderr)

    if bauth.exists():
        patch_bauth(bauth)
    else:
        print(f"[WARN] Not found: {bauth}", file=sys.stderr)

    return 0


if __name__ == "__main__":
    raise SystemExit(main())
