"""Build v1.3c from the same clean inputs as v1.3b."""
import json
import struct
import subprocess

from build_v13a import main, ROOT, sha
from v13b_changes import build as build_b
from v13b_preservation import verify
from v13b_small_runtime import bl

BASE = '957002b13e0b2d669ad93cc6598b50ebd9888455768164c6a9b05d1260955886'
# Reuse the old scoped tile, cache, pin, and cursor allocations only.
SLOTS = dict(match=(0xfbbd40, 128), half=(0xfbbdc0, 64), cache=(0xfbbf78, 244),
             map=(0xfbcc78, 112), clear=(0xfbcce8, 68), quantity=(0xfbcf00, 100), protect=(0xfbd000, 128),
             dispatch=(0xfbd280, 68), quick=(0xfbd2c4, 144))


def apply(base, toolchain, out):
    if len(base) != 0x1000000 or sha(base) != BASE:
        raise ValueError('Expected the exact published v1.3b ROM')
    out.mkdir(parents=True, exist_ok=False)
    rom, writes = bytearray(base), []

    def write(at, data, why):
        before = base[at:at+len(data)]
        if not data or len(before) != len(data) or rom[at:at+len(data)] != before:
            raise ValueError(f'Invalid or overlapping write at {at:x}')
        rom[at:at+len(data)] = data
        writes.append(dict(offset=at, size=len(data), before=sha(before), after=sha(data), purpose=why))

    def run(tool, *args):
        subprocess.run([toolchain / f'arm-none-eabi-{tool}.exe', *args], check=True)

    layout = out / 'cache.ld'
    layout.write_text('SECTIONS {\n' + ''.join(
        f' .{s} {0x08000000+at:#x} : {{ *(.{s}) }}\n' for s, (at, _) in SLOTS.items()) + '}\n', 'ascii')
    run('as', '-mcpu=arm7tdmi', '-mthumb', '-o', out/'cache.o', ROOT/'source/v13c/cache.s')
    run('ld', '-T', layout, '-o', out/'cache.elf', out/'cache.o')
    for s, (at, limit) in SLOTS.items():
        binary = out / (s + '.bin')
        run('objcopy', '-O', 'binary', '-j', '.' + s, out/'cache.elf', binary)
        payload = binary.read_bytes()
        if len(payload) > limit:
            raise ValueError(f'{s} exceeds its {limit}-byte reservation')
        write(at, payload, s)

    def word(at, value, why):
        write(at, struct.pack('<I', value), why)

    # A shop callback runs at 03007E04. Its whole 92-byte frame is below SYS top 03007EA0.
    for at in (0xfbcb24, 0xfbd26c):
        word(at, 0x03007e08, 'scoped context upper bound')
    write(0xfbd1a8, bytes.fromhex('004b1847'), 'redraw callback dispatch')
    word(0xfbd1ac, 0x08fbd281, 'dispatch entry')
    for at in (0xfbbd28, 0xfbd274, 0xfbcac4):
        word(at, 0x08fbd2c7, 'validated stream cache')
    write(0xfbd1e6, struct.pack('<H', 0xe000 | ((0xfbd2c4 - 0xfbd1ea) // 2)), 'validated item cache')
    write(0xfbbe82, bl(0xfbbe82, 0xfbcce8) + bytes.fromhex('01e0'), 'bounded row clear')
    write(0xcae40, bytes.fromhex('004b1847'), 'inventory quantity')
    word(0xcae44, 0x08fbcf01, 'quantity entry')
    for at in (0xfc6bca, 0xfc6c44):
        write(at, bytes.fromhex('0536'), 'skip AE..B2 in native match and allocation')
    for at in (0xfbc3a4, 0xfbcac0):
        word(at, 0x08fbcb9d, 'existing unrolled glyph expander')
    for at in (0xfc6af0, 0xfc6d14):
        write(at, bl(at, 0xfbcb9c), 'native glyph expansion')
    for at in (0xfbc2c4, 0xfbc9e8):
        write(at, bl(at, 0xfbbdc0) + bytes.fromhex('03e0'), 'unrolled half-cell copy')
    return bytes(rom), writes


def build(base, toolchain, out):
    previous, history = build_b(base, toolchain, out)
    result, writes = apply(previous, toolchain, out/'cache')
    metadata = json.loads((ROOT/'source/v13b/preservation.json').read_text('utf8'))
    metadata['baseline_sha256'] = BASE
    preservation = verify(previous, result, metadata)
    if preservation['changed_string_spans']:
        raise ValueError('Stored text changed')
    return result, dict(v13b=history, cache=writes, preservation=preservation,
                        input_sha256=BASE, output_sha256=sha(result))


if __name__ == '__main__':
    main('1.3c', build)
