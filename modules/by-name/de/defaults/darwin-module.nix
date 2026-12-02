{ inputs, ... }:
{
  imports = [
    inputs.determinate.darwinModules.default
  ];

  determinateNix = {
    enable = true;
    # Any registry entry makes the Determinate module replace the global
    # flake registry with /etc/nix/registry.json, so pin nixpkgs explicitly.
    registry.nixpkgs.flake = inputs.nixpkgs;
    customSettings = {
      extra-substituters = [ "https://cache.numtide.com" ];
      extra-trusted-public-keys = [
        "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
      ];
    };
  };

  nixpkgs.config.allowUnfree = true;
}
