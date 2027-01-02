# SPDX-FileCopyrightText: 2025 Nitesh Kumar Debnath <nitkdnath@gmail.com>
#
# SPDX-License-Identifier: GPL-3.0-or-later

{
  lib,
  config,
  inputs,
  ...
}:
let
  nixosModules = config.flake.modules.nixos;
in
{

  flake.modules.nixos.msi-colgate = { config, modulesPath, ... }: {
    imports = [
      (modulesPath + "/installer/scan/not-detected.nix")
    ];
    boot.initrd.availableKernelModules = [
      "xhci_pci"
      "ahci"
      "usbhid"
      "sd_mod"
    ];
    boot.initrd.kernelModules = [ ];
    boot.kernelModules = [ "kvm-amd" ];
    boot.extraModulePackages = [ ];
    nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
    hardware.cpu.amd.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;
    hardware.facter.reportPath = ./facter.json;
    hardware.enableRedistributableFirmware = true;
    hardware.amdgpu.opencl.enable = true;
    hardware.gpgSmartcards.enable = true;
    services.pcscd.enable = true;
    system.stateVersion = "25.05"; # Did you read the comment?
    networking = {
      hostName = "msi-colgate";
      interfaces = {
        enp34s0 = {
          wakeOnLan.enable = true;
        };
      };
      firewall = {
        allowedUDPPorts = [ 9 ];
      };
    }; # Define your hostname.

  };

  flake.nixosConfigurations.msi-colgate = inputs.nixpkgs.lib.nixosSystem {
    modules = lib.attrValues {
      inherit (nixosModules)
        pc
        graphical
        work
        msi-colgate
        ;
    };
  };
}
