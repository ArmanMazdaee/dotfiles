{ pkgs, inputs, ... }:

let
  emacsPkgs = pkgs.extend inputs.emacs-overlay.overlays.package;

  emacsPackages = (emacsPkgs.emacsPackagesFor emacsPkgs.emacs).overrideScope (
    _: prev: {
      ghostel = prev.ghostel.overrideAttrs (_: {
        # Skip building Ghostel's native module and install its Elisp and support files.
        zig = null;
        zigDeps = null;
        preBuild = "";
        files = ''
          (:defaults "etc")
        '';
      });
    }
  );

  emacs = emacsPackages.emacsWithPackages (
    epkgs:
    (with epkgs; [
      modus-themes
      vertico
      orderless
      marginalia
      consult
      embark
      embark-consult
      corfu
      jinx
      ghostel
      consult-ghostel
      magit
      transient
      diff-hl
      gptel
      agent-shell
      nix-ts-mode
      protobuf-mode

      (treesit-grammars.with-grammars (
        g: with g; [
          tree-sitter-python
          tree-sitter-typescript
          tree-sitter-tsx
          tree-sitter-go
          tree-sitter-gomod
          tree-sitter-dockerfile
          tree-sitter-yaml
          tree-sitter-json
          tree-sitter-toml
          tree-sitter-bash
          tree-sitter-elisp
          tree-sitter-markdown
          tree-sitter-markdown-inline
          tree-sitter-nix
        ]
      ))
    ])
    ++ [ pkgs.rassumfrassum ]
  );

  initDir = pkgs.runCommand "emacs-init" { nativeBuildInputs = [ emacsPkgs.emacs ]; } ''
    mkdir -p "$out"
    cp ${../../config/emacs/config.org} config.org
    emacs -Q --batch \
      --eval "(require 'org)" \
      --eval '(org-babel-tangle-file "config.org" "init.el")'
    cp init.el "$out/init.el"
  '';

  configuredEmacs = pkgs.symlinkJoin {
    pname = "emacs-with-config";
    inherit (emacsPkgs.emacs) version;
    paths = [ emacs ];
    nativeBuildInputs = [ pkgs.makeWrapper ];
    postBuild = ''
      wrapProgram "$out/bin/emacs" \
        --add-flags "--init-directory=${initDir}"
    '';
  };
in
{
  programs.emacs = {
    enable = true;
    package = configuredEmacs;

    # This package already includes the Emacs packages and startup wrapper.
    overrides = _: prev: {
      emacsWithPackages = _: prev.emacs;
    };
  };

  services.emacs = {
    enable = true;
    socketActivation.enable = true;
    client.enable = true;
  };
}
