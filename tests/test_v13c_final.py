"""Guard the fixed layout and run actual Thumb code when the private RC is present."""
import os
from pathlib import Path
import struct
import sys
import unittest

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / 'tools'))
import build_v13c_final as rc


class FixedLayout(unittest.TestCase):
    def test_wrong_input_stops_before_assembly(self):
        with self.assertRaises(ValueError):
            rc.apply(bytes(0x1000000), None, None)

    def test_reservations(self):
        used = set()
        for start, size in rc.SLOTS.values():
            span = range(start, start + size)
            self.assertTrue(0 <= start < span.stop <= 0x1000000 and not start % 2)
            self.assertTrue(used.isdisjoint(span))
            used.update(span)
        self.assertEqual(sum(rc.SLOTS['draw']), 0xfbcee8)
        self.assertEqual(0xfbcee8 + 4 * len(set(rc.CALLERS)), 0xfbcf00)


@unittest.skipUnless(os.getenv('ND3_FINAL_ROM'), 'private candidate required')
class InstalledCode(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        from unicorn import Uc, UC_ARCH_ARM, UC_MODE_THUMB
        cls.rom = Path(os.environ['ND3_FINAL_ROM']).read_bytes()
        if rc.sha(cls.rom) != rc.TARGET:
            raise ValueError('Unexpected candidate')
        cls.u = Uc(UC_ARCH_ARM, UC_MODE_THUMB)
        cls.u.mem_map(0x08000000, len(cls.rom))
        cls.u.mem_write(0x08000000, cls.rom)
        cls.u.mem_map(0x02000000, 0x40000)
        cls.u.mem_map(0x03000000, 0x8000)

    def execute(self, start, stop):
        from unicorn.arm_const import UC_ARM_REG_PC
        self.u.emu_start(0x08000001 + start, 0x08000000 + stop, count=64)
        self.assertEqual(self.u.reg_read(UC_ARM_REG_PC), 0x08000000 + stop)

    def test_price_rounds_after_multiplication(self):
        from unicorn.arm_const import UC_ARM_REG_R0, UC_ARM_REG_R5, UC_ARM_REG_R7, UC_ARM_REG_R9
        for item in range(1, 123):
            price = struct.unpack_from('<I', self.rom, 0x105760 + 24*item)[0]
            for sale in (0, 1):
                self.u.reg_write(UC_ARM_REG_R7, price)
                self.u.reg_write(UC_ARM_REG_R9, sale)
                self.execute(0xd157a, 0xd1584)
                self.assertEqual(self.u.reg_read(UC_ARM_REG_R0), price >> sale)
                for n in range(1, 16):
                    self.u.reg_write(UC_ARM_REG_R5, n)
                    self.execute(0xd1664, 0xd166a)
                    self.assertEqual(self.u.reg_read(UC_ARM_REG_R0), price*n >> sale)

    def test_sale_only_before_inventory_update(self):
        from unicorn.arm_const import (UC_ARM_REG_R0, UC_ARM_REG_R4, UC_ARM_REG_R5,
                                       UC_ARM_REG_R6, UC_ARM_REG_LR)
        for entry, ok, cancel, amount in [(0xfd8b04, 0xd11f8, 0xd11f0, 25),
                                          (0xfd8b18, 0xd8f04, 0xd8f1c, 24)]:
            for room in (0, amount-1, amount, amount+1, 9999999):
                for declined in (0, 1):
                    gald = struct.pack('<I', 9999999-room)
                    self.u.mem_write(0x02002758, gald)
                    self.u.mem_write(0x02000008, struct.pack('<I', 25))
                    self.u.reg_write(UC_ARM_REG_R0, declined)
                    self.u.reg_write(UC_ARM_REG_R4, 2)
                    self.u.reg_write(UC_ARM_REG_R5, amount)
                    self.u.reg_write(UC_ARM_REG_R6, 0x02000000)
                    self.execute(entry, cancel if declined else ok if room >= amount else 0xdbecc)
                    self.assertEqual(self.u.mem_read(0x02002758, 4), gald)
                    if not declined and room < amount:
                        self.assertEqual(self.u.reg_read(UC_ARM_REG_LR), 0x08000001 + cancel)
                        self.assertEqual(self.u.reg_read(UC_ARM_REG_R0), 0x43)

    def test_formatter_classifies_only_scoped_returns(self):
        from unicorn.arm_const import UC_ARM_REG_R6, UC_ARM_REG_SP
        for ret in (*rc.CALLERS, 0x123457, *(x+2 for x in rc.CALLERS)):
            for mode in (0, 11):
                self.u.reg_write(UC_ARM_REG_SP, 0x03007e00)
                self.u.mem_write(0x03007e00 + 28, struct.pack('<I', 0x08000000+ret))
                self.u.mem_write(0x03001462, bytes([mode]))
                self.execute(0x140c, 0x14fc)
                self.assertEqual(self.u.reg_read(UC_ARM_REG_SP), 0x03007de8)
                self.assertEqual(self.u.reg_read(UC_ARM_REG_R6),
                                 2 if mode == 0 and ret in rc.CALLERS else 0)
