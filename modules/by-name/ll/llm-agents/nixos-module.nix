{ config, lib, pkgs, ... }:

{
  config = lib.mkIf config.programs.llm-agents.enable {
    environment.systemPackages = [ pkgs.bubblewrap ];
  };
}
