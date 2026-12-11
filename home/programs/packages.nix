{ pkgs, inputs, hostname, ... }:

let
  # Atualizacoes pontuais de aplicativos. O sistema usa nixos-26.05 fixado.
  # Evitar importar o canal novo para servicos, drivers ou Niri.
  appsPkgs = import inputs.nixpkgs-apps {
    system = pkgs.stdenv.hostPlatform.system;
    config.allowUnfree = true;
  };

  # Brave estavel, com fonte e SHA-256 oficiais por host.
  # Bocchi recebe as atualizacoes primeiro; frieren fica na versao validada.
  braveVersion = if hostname == "bocchi" then "1.99.56" else "1.99.57";
  braveHash =
    if hostname == "bocchi" then
      "sha256-W1r00Qh1j+XoK3yxGa8gOXepD8s0ubBzGTF/hj84vHI="
    else
      "sha256-jNFMV/f9bXnf2aJUUBdbVDihsRtWX/XQitmRtwLen9U=";

in
{
  home.packages = with pkgs; [
    # Editores de desenvolvimento.
    # Cursor 3.24.9 do input de apps, testado inicialmente no bocchi.
    # Frieren usa o mesmo pacote sem alterar a base do sistema.
    appsPkgs.code-cursor
    appsPkgs.zed-editor

    # Comunicacao.
    # Aplicativos mais recentes do input separado, sem alterar o NixOS base.
    # Discord usa a receita corrigida do Nixpkgs, isolada dos outros apps.
    (if hostname == "frieren" then
      (import (builtins.getFlake "github:NixOS/nixpkgs/6199c76f81d2ab0d375f9202e4fbbb65eac20d17").outPath {
        system = pkgs.stdenv.hostPlatform.system;
        config.allowUnfree = true;
      }).discord
    else appsPkgs.discord)
    appsPkgs.telegram-desktop

    # Aplicativos do dia a dia.
    appsPkgs.spotify
    # Todoist 9.20.0 aguarda hash verificado da AppImage oficial mais recente.
    # Nao substituir sem teste de abertura, fuso e sincronizacao no frieren.
    todoist-electron
    # Brave estavel com hash fixado para ambos os hosts.
    (appsPkgs.brave.overrideAttrs (_: {
      version = braveVersion;
      src = pkgs.fetchurl {
        url = "https://github.com/brave/brave-browser/releases/download/v${braveVersion}/brave-browser_${braveVersion}_amd64.deb";
        hash = braveHash;
      };
    }))
    appsPkgs.proton-vpn

    # Utilitarios.
    btop
    fd
    gh
    jq
    libnotify
    playerctl
    ripgrep
  ];
}
