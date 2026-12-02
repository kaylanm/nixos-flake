{ config, inputs, lib, pkgs, ... }:

{
  config = lib.mkIf config.programs.llm-agents.enable {
    environment.systemPackages = [ pkgs.bubblewrap ];
    nix.registry.llm-agents.flake = inputs.llm-agents;
  };
}
