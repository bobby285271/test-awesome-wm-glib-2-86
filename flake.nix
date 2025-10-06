{
  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  outputs =
    inputs@{ self, nixpkgs }:
    {
      nixosConfigurations.vm = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        modules = [
          (
            { pkgs, ... }:
            {
              imports = [ "${inputs.nixpkgs}/nixos/modules/virtualisation/qemu-vm.nix" ];

              system.replaceDependencies.replacements =
                let
                  glib_test = pkgs.glib.overrideAttrs (_: {
                    version = "2.86.0";
                    src = pkgs.fetchurl {
                      url = "mirror://gnome/sources/glib/2.86/glib-2.86.0.tar.xz";
                      hash = "sha256-tXOZctc3z7DW/R5/Fj3+ZQ4uA3QLs7jUCOTR+upYDW0=";
                    };
                  });
                in
                (
                  (builtins.map
                    (output: {
                      oldDependency = pkgs.glib.${output};
                      newDependency = glib_test.${output};
                    })
                    [
                      "bin"
                      "out"
                      "dev"
                      "devdoc"
                    ]
                  )
                );

              environment = {
                # enableDebugInfo = true;
                systemPackages = with pkgs; [
                  # ashpd-demo
                  # d-spy
                  gdb
                  binutils
                  file
                  glib
                  htop
                  less
                ];
              };
              services.xserver = {
                enable = true;
                windowManager.awesome.enable = true;
              };
              users.users.test = {
                isNormalUser = true;
                uid = 1000;
                extraGroups = [
                  "wheel"
                  "networkmanager"
                ];
                password = "test";
              };
              virtualisation = {
                qemu.options = [ "-device intel-hda -device hda-duplex" ];
                memorySize = 2048;
                diskSize = 8192;
              };
              system.stateVersion = "25.05";
            }
          )
        ];
      };
      packages.x86_64-linux.default = self.nixosConfigurations.vm.config.system.build.vm;
      apps.x86_64-linux.default = {
        type = "app";
        program = "${self.packages.x86_64-linux.default}/bin/run-nixos-vm";
      };
    };
}
