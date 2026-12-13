{ pkgs, inputs, ... }:

let
  appsPkgs = import inputs.nixpkgs-apps {
    system = pkgs.stdenv.hostPlatform.system;
    config.allowUnfree = true;
  };
  sunsama = let
    pname = "sunsama";
    version = "3.5.24";
    src = appsPkgs.fetchurl {
      url = "https://desktop.sunsama.com/linux/appImage/x64";
      hash = "sha256-vpYNZp+NHQV0cTcuNXcjjIuI/uG+MdInsP/WLRsgnBE=";
    };
    appimageContents = appsPkgs.appimageTools.extract { inherit pname version src; };
  in appsPkgs.appimageTools.wrapType2 {
    inherit pname version src;
    extraInstallCommands = ''
      install -Dm444 ${appimageContents}/sunsama.desktop $out/share/applications/sunsama.desktop
      install -Dm444 {${appimageContents}/usr,$out}/share/icons/hicolor/512x512/apps/sunsama.png
      substituteInPlace $out/share/applications/sunsama.desktop \
        --replace-fail 'Exec=AppRun' 'Exec=sunsama'
    '';
    meta = appsPkgs.sunsama.meta;
  };
in
{
  imports = [
    ./common.nix
  ];

  # Sunsama atualizado exclusivamente no frieren, com AppImage oficial fixada por hash.
  # Celluloid usa o nixpkgs base para reproduzir videos locais.
  home.packages = [
    sunsama
    pkgs.celluloid

    # Herdr Desktop e Core exclusivos do frieren, gerenciados pelo Nix.
    appsPkgs.herdr-desktop
    appsPkgs.herdr-core
  ];

  # Abrir episodios .mkv pelo Celluloid no Waydir e em outros gerenciadores.
  # A associacao de pastas continua definida pelo modulo compartilhado Waydir.
  xdg.mimeApps.defaultApplications."video/x-matroska" = [
    "io.github.celluloid_player.Celluloid.desktop"
  ];

  # Recuperado do backup do Bluefin (EasyEffects 8.3.0) em 2026-10-12.
  # Aplicado apenas no frieren; nao altera o pipeline do bocchi.
  services.easyeffects = {
    enable = true;
    preset = "Bluefin-Microfone";

    extraPresets."Bluefin-Microfone".input = {
      blocklist = [ ];
      plugins_order = [
        "rnnoise#0"
        "deepfilternet#0"
      ];

      # O banco antigo nao continha parametros customizados do RNNoise.
      # Usamos seu modelo padrao, com bypass desligado para processar o audio.
      "rnnoise#0" = {
        bypass = false;
        "use-standard-model" = true;
      };

      # Desativado apos testes de chiado/estouros no Discord.
      # Mantemos o efeito e os parametros recuperados para comparacao futura.
      "deepfilternet#0" = {
        bypass = true;
        "attenuation-limit" = 91.0;
        "post-filter-beta" = 0.019999999552965164;
      };
    };
  };
}
