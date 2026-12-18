# I do this so I can update config files in place where the app expects,
# see the results immediately, then git add/commit changes in this repo.
{ config, lib, mylib, ... }:
let
  # symlink a path in this repo to a destination.
  mkLink = src: config.lib.file.mkOutOfStoreSymlink "${mylib.var.repo}/${src}";

  # initial config for applications that write more stuff to the target file.
  cpOnce = {src, dest}: lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    if [ ! -e "${dest}" ]; then
      mkdir -p "$(dirname "${dest}")"
      cp "${mylib.var.repo}/${src}" "${dest}"
      chmod u+w "${dest}"
    fi
  '';

  # just make sure the file exists
  touch = path: lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    if [ ! -e "${path}" ]; then
      mkdir -p "$(dirname "${path}")"
      touch -a "${path}"
    fi
  '';
in
{
  home.sessionVariables = {
    # ibm puts bs in gitconfig, both ~ and /etc
    GIT_CONFIG_GLOBAL = "${mylib.var.homeDir}/.gitconfig-bespoke";
    GIT_CONFIG_NOSYSTEM = "1";
  };

  # ~
  home.file = lib.mapAttrs (_: src: { source = mkLink src; }) {
    ".gitconfig-bespoke" = "files/gitconfig";
    ".bashrc.d" = "files/bashrc.d";
    "code/go/Makefile" = "files/go-Makefile";
  };

  # ~/.config
  xdg.configFile = lib.mapAttrs (_: src: { source = mkLink src; }) {
    "ghostty/config"       = "files/ghostty";
    "hunk/config.toml"     = "files/hunk.toml";
    "nvim/lua/bespoke.lua" = "files/nvim.lua";
    "starship.toml"        = "files/starship.toml";
    "tmux/bespoke.conf"    = "files/tmux.conf";
    "zed/keymap.json"      = "files/zed/keymap.json";
    "zed/settings.json"    = "files/zed/settings.json";
  };

  # other

  home.activation = {

    # start with empty bookmarks
    vivaldiBookmarks = touch "$HOME/.config/vivaldi/Default/Bookmarks";
    # set initial preferences
    vivaldiPrefs = cpOnce {
      # https://www.chromium.org/administrators/configuring-other-preferences/
      src = "files/vivaldi-prefs.json";
      # preferred file is `initial_preferences` next to the program binary,
      # but that's read-only on nix, and I don't wanna wrap it, so instead write
      # directly to the default profile's prefs.
      dest = "$HOME/.config/vivaldi/Default/Preferences";
    };

    vlcRC = cpOnce {
      src = "files/vlcrc";
      dest = "${config.xdg.configHome}/vlc/vlcrc";
    };

  };
}
