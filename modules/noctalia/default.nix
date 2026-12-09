# SPDX-FileCopyrightText: 2026 Nitesh Kumar Debnath <nitkdnath@gmail.com>
#
# SPDX-License-Identifier: GPL-3.0-or-later

{
  # inputs,
  lib,
  ...
}:
{
  flake.wrappers = {
    noctalia-v5 =
      {
        wlib,
        pkgs,
        ...
      }:
      {
        imports = [ wlib.wrapperModules.noctalia ];
        config = {
          runtimePkgs = [
            pkgs.ddcutil
            pkgs.glib
            pkgs.kdePackages.kdialog
            pkgs.satty
            pkgs.wl-screenrec
            pkgs.slurp
            pkgs.grim
            pkgs.hyprpicker
            pkgs.zbar
            pkgs.tesseract
          ];
          settings = lib.readFile ./noctalia-config.toml |> lib.fromTOML;
        };
      };

    niri-pc =
      let
        noctaliaExe = "noctalia";
      in
      {
        config = {
          extraSettings = [
            {
              include = [
                { optional = true; }
                "~/.config/niri/noctalia.kdl"
              ];
            }
          ];
          settings = {
            spawn-at-startup = [
              noctaliaExe
            ];
            binds."Mod+Space" = _: {
              props = {
                hotkey-overlay-title = "Toggle launcher";
              };
              content.spawn = [
                noctaliaExe
                "msg"
                "panel-toggle"
                "launcher"
              ];
            };
            binds."Mod+E" = _: {
              props = {
                hotkey-overlay-title = "Toggle control center";
              };
              content.spawn = [
                noctaliaExe
                "msg"
                "panel-toggle"
                "control-center"
              ];
            };
            binds."Mod+A" = _: {
              props = {
                hotkey-overlay-title = "Noctalia annotate";
              };
              content.spawn = [
                noctaliaExe
                "msg"
                "annotate"
              ];
            };
            binds."Mod+Delete" = _: {
              props = {
                hotkey-overlay-title = "Toggle logout menu";
              };
              content.spawn = [
                noctaliaExe
                "msg"
                "panel-toggle"
                "session"
              ];
            };

            layer-rules = [
              {
                matches = [ { namespace = "^noctalia-wallpaper*"; } ];
                place-within-backdrop = true;
              }
            ];

            debug = {
              honor-xdg-activation-with-invalid-serial = _: { };
            };

            layout = {
              background-color = "transparent";
            };

            overview = {
              workspace-shadow.off = _: { };
            };
          };
        };
      };
  };

  flake.modules.nixos.lightMode = _: {
    wrappers.noctalia-v5.settings = {
      theme.mode = lib.mkForce "light";
    };
  };
  flake.modules.nixos.graphical =
    { pkgs, ... }:
    {
      wrappers.noctalia-v5.enable = true;
      environment.systemPackages = [
        pkgs.wtype
        pkgs.ffmpeg
        pkgs.imagemagick
      ];
    };
}
