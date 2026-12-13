# SPDX-FileCopyrightText: 2026 Nitesh Kumar Debnath <nitkdnath@gmail.com>
#
# SPDX-License-Identifier: GPL-3.0-or-later

_: {

  config.flake = {
    wrappers.umbriel =
      { wlib, lib, ... }:
      let
        term = "ghostty";
      in
      {

        imports = [
          wlib.wrapperModules.umbriel
        ];
        config = {
          includeOptional = [
            "~/.config/umbriel/config.toml"
          ];
          settings = {
            general.autostart = [ "noctalia" ];
            include.files = [ "${lib.placeholder "out"}/share/umbriel/config.toml" ];
            input.mouse = {
              accel_profile = "flat";
            };
            output."Microstep MSI G244F BB4H113A00079" = {
              mode = "1920x1080@165";
              vrr = "fullscreen";
            };
            keybinds = {
              "Mod+Return" = {
                action = "spawn ${term}";
                repeat = false;
              };
              "Mod+Slash" = "cheatsheet-toggle";
              "Mod" = "spawn noctalia msg panel-toggle launcher";
              "Mod+V" = "spawn noctalia msg panel-toggle clipboard";
              "Mod+W" = "spawn noctalia msg panel-toggle wallpaper";
              "Mod+Print" = "spawn noctalia msg screenshot-fullscreen";
              "Print" = "spawn noctalia msg screenshot-annotate";
              "Mod+Escape" = "spawn noctalia msg panel-toggle session";
            };
          };
        };
      };

    modules.nixos = {
      graphical = { config, ... }: {
        programs.umbriel = {
          enable = true;
          package = config.wrappers.umbriel.wrapper;
        };
      };
      tjmaxxer = {
        wrappers.umbriel.settings.input.mouse = {
          sensitivity = -0.8;
        };
      };
    };

  };

}
