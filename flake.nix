{
  description = "LaTeX (pLaTeX) build/watch/preview tools and packaged textlint";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs =
    {
      self,
      nixpkgs,
      flake-utils,
    }:
    flake-utils.lib.eachDefaultSystem (
      system:
      let
        pkgs = import nixpkgs {
          inherit system;
        };
        nixpkgsRev = self.inputs.nixpkgs.rev or "unknown";

        texRuntimeInputs = [
          pkgs.texliveFull
          pkgs.coreutils
          pkgs.gnugrep
        ];

        texEnvironment = ''
          export REPO_ROOT="$PWD"
          export TEXMFVAR="$REPO_ROOT/.texlive-var"
          export TEXMFHOME="$REPO_ROOT/.texlive-home"
          export TEXMFCONFIG="$REPO_ROOT/.texlive-config"
          mkdir -p "$TEXMFVAR" "$TEXMFHOME" "$TEXMFCONFIG"

          KANJI_UPDMAP_STAMP="$TEXMFVAR/.kanji-config-updmap-ipaex"
          KANJI_CURRENT="$(kanji-config-updmap status 2>/dev/null | grep -m1 'CURRENT family for ja:' || true)"
          if [ ! -f "$KANJI_UPDMAP_STAMP" ] \
             || [ "$(cat "$KANJI_UPDMAP_STAMP" 2>/dev/null)" != "${nixpkgsRev}" ] \
             || ! printf '%s' "$KANJI_CURRENT" | grep -q 'CURRENT family for ja: ipaex'; then
            kanji-config-updmap --user ipaex
            printf '%s\n' "${nixpkgsRev}" > "$KANJI_UPDMAP_STAMP"
          fi

          export LATEXMKRCSYS="${./.latexmkrc}"
        '';

        zathuraConfig = pkgs.writeTextDir "zathurarc" ''
          set synctex true
          set filemonitor glib
        '';

        textlintSrc = pkgs.linkFarm "textlint-src" [
          { name = "package.json"; path = ./package.json; }
          { name = "package-lock.json"; path = ./package-lock.json; }
          {
            name = "lint_rules/no_raw_japanese_period";
            path = ./lint_rules/no_raw_japanese_period;
          }
          {
            name = "lint_rules/one_sentence_per_line";
            path = ./lint_rules/one_sentence_per_line;
          }
        ];

        textlintDeps = pkgs.buildNpmPackage {
          pname = "cytex-textlint";
          version = "1.0.0";
          src = textlintSrc;
          npmDepsHash = "sha256-SUExinMtw/onkUd2KgNdhQpKs5rqYiL7NWPVSMdudIU=";
          dontNpmBuild = true;
          installPhase = ''
            runHook preInstall
            mkdir -p "$out/lib"
            cp -r node_modules "$out/lib/node_modules"
            rm -f "$out/lib/node_modules/textlint-rule-no-raw-japanese-period"
            cp -RL lint_rules/no_raw_japanese_period "$out/lib/node_modules/textlint-rule-no-raw-japanese-period"
            rm -f "$out/lib/node_modules/textlint-rule-one-sentence-per-line"
            cp -RL lint_rules/one_sentence_per_line "$out/lib/node_modules/textlint-rule-one-sentence-per-line"
            runHook postInstall
          '';
        };
      in
      {
        formatter = nixpkgs.legacyPackages.${system}.nixfmt-tree;

        devShells.default = pkgs.mkShell {
          buildInputs = [ pkgs.nodejs_22 ];
        };

        packages.textlintDeps = textlintDeps;

        packages.lint = pkgs.writeShellApplication {
          name = "textlint-check";
          runtimeInputs = [ pkgs.nodejs_22 ];
          text = ''
            if [ "$#" -gt 0 ]; then
              targets=("$@")
            else
              targets=("${self}/2025/**/*.tex" "${self}/2026/**/*.tex")
            fi
            exec node "${textlintDeps}/lib/node_modules/textlint/bin/textlint.js" \
              -c "${./.textlintrc.json}" \
              "''${targets[@]}"
          '';
        };

        packages.build = pkgs.writeShellApplication {
          name = "tex-build";
          runtimeInputs = texRuntimeInputs;
          text = ''
            ${texEnvironment}
            exec latexmk -view=none "$@"
          '';
        };

        packages.watch = pkgs.writeShellApplication {
          name = "tex-watch";
          runtimeInputs = texRuntimeInputs;
          text = ''
            ${texEnvironment}
            exec latexmk -pvc -view=none "$@"
          '';
        };

        packages.preview = pkgs.writeShellApplication {
          name = "tex-preview";
          runtimeInputs = [ pkgs.zathura ];
          text = ''
            exec zathura --config-dir "${zathuraConfig}" "$@"
          '';
        };
      }
    );
}
