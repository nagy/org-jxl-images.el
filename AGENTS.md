# AGENTS.md — org-jxl-images.el

## Purpose

`org-jxl-images.el`: Emacs Lisp package, a minor mode that renders base64-encoded
JPEG XL images in `#+BEGIN_JXL ... #+END_JXL` Org blocks. Shells out to `djxl` and
`cjxl` from libjxl.

## Build and test

- `nix build` — build the package; the ERT suite runs inside it.
- `nix flake check` — the gate: package with its tests, lint, treefmt.
- `nix fmt` — format the flake through treefmt (nixfmt).
- `nix develop` — Emacs and libjxl.

The flake imports `github:nagy/common` and configures `nagy.emacs`, which
supplies `melpaBuild`, the ERT run, the lint gate and the dev shell. No
`default.nix`.

## Rules

- Do not hand-bump the version. The format stays
  `<version>-unstable-<YYYY-MM-DD of last commit>` until a tag lands. The date
  derives from `self.sourceInfo.lastModifiedDate`.
- Keep `Version:`, the `;;; <file> --- <summary>` line,
  `SPDX-License-Identifier:`, `URL:` and `Author:` in `org-jxl-images.el`
  accurate: `nagy.emacs` reads the package metadata from the header, not from
  `flake.nix`, and fails evaluation when a field it needs is missing.
- Keep the `;; NIX-EMACS-PROGRAM:` annotation directly above each
  `*-program` defcustom. It is what rewrites the default to the libjxl store
  path, and a moved defcustom fails the build instead of shipping a bare
  program name.
- Keep the `flake.nix` comments that explain a non-obvious Nix line.
