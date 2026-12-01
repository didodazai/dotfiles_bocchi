{ pkgs, inputs, ... }:

let
  # Pacote Linux .deb oficial, com hash verificado.
  # A mesma versao ja foi preparada para o bocchi; frieren passa a utiliza-la.
  grokBot = inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.grok-bot.overrideAttrs (_: {
    version = "1.4.0";
    src = pkgs.fetchurl {
      url = "https://downloads.cursor.com/grokbot/stable/8ef34a36b025f83373979ccacad03c8db4a01324/linux/x64/grok-bot_1.4.0_amd64.deb";
      hash = "sha256-JT+VmT1Iku0/4CqIPdRbEwt7C99R6FIGHTCXCxDNUEY=";
    };
  });
in
{
  home.packages = [ grokBot ];
}
