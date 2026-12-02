{ config, inputs, lib, ... }:

{
  config = lib.mkIf config.programs.llm-agents.enable {
    determinateNix.registry.llm-agents.flake = inputs.llm-agents;
  };
}
