{
  description = "Inline JPEG XL images in Org mode";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-parts.url = "github:hercules-ci/flake-parts";
    treefmt-nix = {
      url = "github:numtide/treefmt-nix";
      # One nixpkgs closure: the formatter shares our package set.
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # The house Emacs package build, ERT run, lint gate and formatter.
    common.url = "github:nagy/common";
  };

  outputs =
    inputs@{
      flake-parts,
      treefmt-nix,
      common,
      ...
    }:
    flake-parts.lib.mkFlake { inherit inputs; } {
      imports = [
        treefmt-nix.flakeModule
        common.flakeModules.treefmt
        common.flakeModules.emacs
      ];

      systems = [ "x86_64-linux" ];

      perSystem = _: {
        # Version, description, licence, homepage and maintainers come from
        # the header of org-jxl-images.el; so do the djxl/cjxl store paths,
        # via the `;; NIX-EMACS-PROGRAM:' annotations above their defcustoms.
        nagy.emacs = {
          enable = true;
          src = ./.;
          name = "org-jxl-images";

          # Symbols are `org-jxl-', the file name is longer, so package-lint
          # has to be told the shorter prefix is deliberate.
          lint.prefixes = [ "org-jxl" ];

          # package-lint assumes online ELPA, so a dependency that normally
          # resolves from an ELPA archive needs a stub entry. The stub rides
          # `package-initialize', which rebuilds its package state on every
          # call.
          lint.extraEval = [
            ''
              (advice-add (quote package-initialize) :after
                (lambda (&rest _)
                  (push (cons (quote org) (list (package-desc-create :name (quote org) :version (quote (9 8 7)) :reqs nil :kind (quote single) :archive "stub" :summary "stub"))) package-alist)))''
          ];
        };
      };
    };
}
