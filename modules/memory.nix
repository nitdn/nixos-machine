# SPDX-FileCopyrightText: 2026 Nitesh Kumar Debnath <nitkdnath@gmail.com>
#
# SPDX-License-Identifier: GPL-3.0-or-later

_: {
  flake.modules.nixos.pc = _: {
    boot.zswap = {
      enable = true;
      # And optionally configure further:
      maxPoolPercent = 50;
      shrinkerEnabled = true;
      compressor = "zstd";
      acceptThresholdPercent = 90;
    };
    systemd.oomd = {
      enableSystemSlice = true;
      enableUserSlices = true;
    };
  };
}
