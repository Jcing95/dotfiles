# Home Manager configuration for macbook
{ config, pkgs, username, ... }:

let
  dotfiles = "${config.home.homeDirectory}/dotfiles";
in
{
  imports = [
    ./common.nix
  ];

  home.username = username;
  home.homeDirectory = "/Users/${username}";
  home.stateVersion = "26.11";

  home.packages = with pkgs; [
    github-copilot-cli
    oms
    google-cloud-sdk
    cloudflared
    go

    jq
    yq-go
    gnumake

    gopls
    gotools
    go-tools
    typescript-language-server
    delve
    exercism

    fnm
    biome

    uv

    argocd
    crane
    oras
    cosign

    sops
    age
    lima

    ansible
    ansible-lint

    nix-update
    nixfmt
  ];

  home.file.".config/aerospace/aerospace.toml".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/darwin/aerospace.toml";
  home.file.".config/sketchybar".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/darwin/sketchybar";

  home.sessionPath = [
    "/opt/homebrew/opt/openjdk@21/bin"
    "/opt/homebrew/opt/openjdk/bin"
  ];

  home.sessionVariables = {
    KUBE_EDITOR = "nvim";
    CODESPHERE_DIRENV_AUTOSECRETS = "1";
  };

  programs.zsh.shellAliases = {
    cs = "cd ~/workspace/codesphere-monorepo";
    csp = "cd ~/workspace/codesphere-monorepo/packages";
    wsp = "cd ~/workspace/private/";
    yib = "yarn install && yarn build";
    rebuild = "sudo darwin-rebuild switch --flake $DOTFILES/nix#macbook-jcing";
    config = "cd $DOTFILES && nvim";
  };

  programs.zsh.initContent = ''
    # Krew PATH (needs runtime expansion of KREW_ROOT)
    export PATH="''${KREW_ROOT:-$HOME/.krew}/bin:$PATH"

    # Deno environment
    if [ -f "$HOME/.deno/env" ]; then
      . "$HOME/.deno/env"
    fi

    eval "$(${pkgs.fnm}/bin/fnm env --use-on-cd --version-file-strategy=recursive --corepack-enabled --shell zsh)"
  '';

  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;
    includes = [ "${config.home.homeDirectory}/.colima/ssh_config" ];
    matchBlocks = {
      "*" = {
        addKeysToAgent = "yes";
        identityFile = "~/.ssh/id_ed25519";
        extraOptions.UseKeychain = "yes";
      };
      lab = {
        hostname = "192.168.0.121";
        user = "jcing";
        port = 22420;
        controlMaster = "auto";
        controlPath = "~/.ssh/sockets/%r@%h:%p";
        controlPersist = "10m";
      };
      "lab.jcing.de".proxyCommand = "cloudflared access ssh --hostname %h";
    };
  };

  programs.home-manager.enable = true;
}
