"""Local release candidate. The public v1.3c prerelease builder stays reproducible."""
import json
import struct
import subprocess

from build_v13a import main, ROOT, sha
from build_v13c import build as build_c
from v13b_preservation import verify
from v13b_small_runtime import bl

BASE = '8a01b00d4bba41909583ead9cbe71451f5ff8756e497243ee0412f1b6ac1fc38'
TARGET = '34fbde0b2685cfb9f167c24ac8873d5146648c0c59f85c77eb2fbe88820fb8d4'
# Start and exact byte count. This includes the literal pools.
SLOTS = dict(guard=(0x12b8, 40), emit=(0x1338, 22), head=(0x1398, 116),
             formatter=(0x140c, 8), ascii=(0x15b4, 8), mode=(0x162c, 16),
             unit=(0xd157e, 6), total=(0xd164e, 28), draw=(0xfbce44, 164),
             finish=(0xfbcf3c, 40), decimal=(0xfbd20c, 52), sale=(0xfd8b00, 96))
CALLERS = (0xce14b, 0xcabcf, 0xd9349, 0xd1493, 0xd9831, 0xd9845)
WAITS = (0xcd6fa, 0xcd894, 0xd2e76, 0xd2f76, 0xce9b6, 0xd14f2)


def apply(base, toolchain, out):
    if len(base) != 0x1000000 or sha(base) != BASE:
        raise ValueError('Expected the exact v1.3c prerelease')
    out.mkdir(parents=True, exist_ok=False)
    rom, writes, used = bytearray(base), [], set()

    def write(at, data, why):
        span = range(at, at + len(data))
        if not data or at < 0 or span.stop > len(base) or at % 2 or used.intersection(span):
            raise ValueError(f'Invalid or overlapping write at {at:x}')
        used.update(span)
        rom[at:span.stop] = data
        writes.append(dict(offset=at, size=len(data), before=sha(base[at:span.stop]),
                           after=sha(data), purpose=why))

    def run(tool, *args):
        subprocess.run([toolchain / f'arm-none-eabi-{tool}.exe', *args], check=True)

    layout = out / 'final.ld'
    layout.write_text('SECTIONS {\n' + ''.join(
        f' .{s} {0x08000000+at:#x} : {{ *(.{s}) }}\n' for s, (at, _) in SLOTS.items()) + '}\n', 'ascii')
    run('as', '-mcpu=arm7tdmi', '-mthumb', '-o', out/'final.o', ROOT/'source/v13c/final.s')
    run('ld', '-T', layout, '-o', out/'final.elf', out/'final.o')
    for section, (at, length) in SLOTS.items():
        binary = out / (section + '.bin')
        run('objcopy', '-O', 'binary', '-j', '.' + section, out/'final.elf', binary)
        payload = binary.read_bytes()
        if len(payload) != length:
            raise ValueError(f'{section} expected {length} bytes, got {len(payload)}')
        write(at, payload, section)

    for at in WAITS:
        if base[at:at+4] != bl(at, 0x4ec):
            raise ValueError('Unexpected wait')
        write(at, bytes.fromhex('c046c046'), 'remove redundant list wait')
    write(0xcc562, bl(0xcc562, 0x1398) + bytes.fromhex('c046'), 'bestiary title')
    for at, code in [(0xcd800, '207901302071c046'), (0xceab2, '287901302871c046')]:
        write(at, bytes.fromhex(code), 'advance over cleared spacer')
    write(0x1652, bl(0x1652, 0x140c), 'classify a formatted string once')
    write(0xfbcee8, struct.pack('<6I', *(0x08000000 + a for a in CALLERS)), 'cleared windows')
    # Retain the internal 0xd172c entry and use the vacated tail for the price writer.
    write(0xd17ac, bytes.fromhex('0a1c011c0020bbe7004b18470dd2fb08'), 'price bridge')
    for width, at, call in [(4, 0xd176e, 0xd1778), (5, 0xd90b0, 0xd90be)]:
        write(at, bytes([width, 0x21]), 'price field width')
        write(call, bl(call, 0xd17b4), 'price formatter')
    for at, entry in [(0xd11e8, 0xfd8b00), (0xd8efc, 0xfd8b14)]:
        write(at, bytes.fromhex('004b1847') + struct.pack('<I', 0x08000001 + entry),
              'cancel before removing stock if sale exceeds cap')

    if sha(rom) != TARGET:
        raise ValueError(f'Unexpected candidate identity {sha(rom)}')
    return bytes(rom), writes


def build(base, toolchain, out):
    previous, history = build_c(base, toolchain, out)
    result, writes = apply(previous, toolchain, out/'final')
    metadata = json.loads((ROOT/'source/v13b/preservation.json').read_text('utf8'))
    metadata['baseline_sha256'] = BASE
    checked = verify(previous, result, metadata)
    if checked['changed_string_spans']:
        raise ValueError('Stored text changed')
    return result, dict(v13c=history, writes=writes, preservation=checked,
                        input_sha256=BASE, output_sha256=sha(result))


if __name__ == '__main__':
    main('1.3c-final-rc1', build)
