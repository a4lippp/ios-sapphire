#!/usr/bin/env python3
"""Check the Sapphire 4 KiB early framebuffer address across boot inputs."""
from pathlib import Path
import unittest


ROOT = Path(__file__).resolve().parents[1]


def added_lines(path):
    return [
        line[1:]
        for line in (ROOT / path).read_text().splitlines()
        if line.startswith("+") and not line.startswith("+++")
    ]


class SapphireFramebufferTests(unittest.TestCase):
    def test_shim_and_adt_use_live_framebuffer(self):
        self.assertIn("#define FB_PHYS\t0x5c000000UL", (ROOT / "shim/mmu.h").read_text())
        self.assertIn("#define FB_BASE\t\t0x5c000000UL", (ROOT / "shim/console.h").read_text())
        self.assertIn("FB, FB_SIZE = 0x5c000000, 0xf00000", (ROOT / "tools/mkadt.py").read_text())

    def test_4k_kernel_mapping_matches_shim_and_adt(self):
        base_patch = added_lines("xnu/patches/0218-sapphire-topaz-4k-early-console.patch")
        self.assertTrue(any("l2[first + i] = (0x5c000000ULL" in line for line in base_patch))
        self.assertTrue(any("MOV64\tx10, 0x5c000000" in line for line in base_patch))
        self.assertTrue(any("early_fb =" in line and "0x5c000000" in line for line in base_patch))

        sapphire_patch = added_lines("xnu/patches/0219-sapphire-4k-framebuffer-silver-cpufreq.patch")
        self.assertTrue(any("MOV64\tx0, (0x5c000000" in line for line in sapphire_patch))
        self.assertFalse(any("0x9c000000" in line for line in sapphire_patch))


if __name__ == "__main__":
    unittest.main()
