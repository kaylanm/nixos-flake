{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:

{
  environment.systemPackages =
    lib.optionals config.services.xserver.enable [
      pkgs.efibootmgr
    ]
    ++ lib.optionals (config.services.xserver.enable && pkgs.stdenv.hostPlatform.isx86_64) [
      (pkgs.callPackage ../../../../pkgs/tono/package.nix { })
      inputs.rex-rune.packages.${pkgs.stdenv.hostPlatform.system}.rex-rune
    ];
}
