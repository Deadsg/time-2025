# Monster Knot Header
# -------------------
# This file is conceptually encoded with Monster Group properties.
#
# Binary (2^46) Representation:
#   - Duality: ☀️🌑
#   - Choice: ✅❌
#   - Order: 📐🌀
#   - ... (conceptual 46-bit string would go here)
#
# Ternary (3^20) Representation:
#   - Structure: ⏪⏸️⏩
#   - Completeness: 👶🚶👴
#   - ... (conceptual 20-ternary string/representation)
#
# Pentagonal (5^9) Representation:
#   - Insight: 🖐️🦋💡
#   - ...
#
# Heptagonal (7^6) Representation:
#   - Guidance: 🚶‍♀️🌈🎶
#   - ...
#
# Eleven (11^2) Representation:
#   - Composition: 🤝🌐
#   - ...
#
# Thirteen (13^3) Representation:
#   - Transformation: 🦋🎶📈
#   - ...
#
# Seventeen (17^1) Representation:
#   - Integration: 🌟
#   - ...
#
# Nineteen (19^1) Representation:
#   - Sporadic: 🎲
#   - ...
#
# Grounding ZOS: [0,1,2,3,5,7,11,13,17,19]
#
# Pointers to related content:
#   - Poem: [Link to relevant poem]
#   - Emoji Mapping: [Link to poem-emoji-prime-mapping.md]
#   - Monster Knot Calculation: [Link to nar-similarity-search/lib.nix]
#
# Conceptual Monster Knot for this file:
#   - Prime Exponents: { "2": 5, "3": 3, "5": 2, "7": 1, "11": 2, "13": 1, "17": 1, "19": 1, "23": 0, "29": 0, "31": 0, "41": 0, "47": 0, "59": 0, "71": 0 }
#   - Emoji Representation: ☀️☀️☀️☀️☀️🌑🌑🌑🖐️🖐️🚶‍♀️🤝🤝🦋🌟🎲
# -------------------
{
  description = "The Ultimate Nix Self-Ingesting Quine Derivation: Embodies Quasiquotation of System (CRQ-072) for self-referential architectural evolution.";

  inputs = {
    # 1. Access the source code of this flake itself (last stable self)
    nixpkgs = { url = "github:meta-introspector/nixpkgs?ref=feature/CRQ-016-nixify"; };
    # 2. Integrate the Introspection Tooling (Quasiquotation Extraction)
    nixIntrospector = { url = "github:meta-introspector/flake-utils?ref=feature/CRQ-016-nixify"; }; # Placeholder ref, acts as LIL/QQC for Nix expressions
    rnix-parser = {
      url = "github:meta-introspector/rnix-parser?ref=feature/CRQ-016-nixify-workflow";
      inputs.import-cargo.follows = "nixpkgs";
    };
    # 3. Reference the Log Analyzer for feedback (The Strange Loop Agent)
    logAnalyzer = { url = "github:meta-introspector/time-2025?ref=feature/foaf&dir=09/25/log_analyzer"; };
    sops-nix = { url = "github:meta-introspector/sops-nix?ref=feature/working-gemini-cli-nix-store"; };
    node2nix-src = { url = "github:meta-introspector/node2nix"; };
    nurl = { url = "github:meta-introspector/nurl"; };
    nix-stdlib = { url = "github:meta-introspector/nix-stdlib"; };

    # nix-stdlib = { url = "github:meta-introspector/nix-stdlib?ref=feature/CRQ-016-nixify-workflow"; };

    # nixToPoemVial = { url = "github:meta-introspector/time-2025?ref=feature/aimyc-001-cleanbench&dir=flakes/nix-to-poem-vial"; }; # Placeholder (Commented out to fix build issue)
    readMdVial = { url = "github:meta-introspector/time-2025?ref=feature/aimyc-001-cleanbench&dir=flakes/read-md-vial"; }; # Placeholder
    readRsVial = { url = "github:meta-introspector/time-2025?ref=feature/aimyc-001-cleanbench&dir=flakes/read-rs-vial"; }; # Placeholder


    nixTaskNew = { url = "github:meta-introspector/nix-task?ref=feature/lattice-30030-homedir"; };

    spore-vial = {
      url = "github:meta-introspector/time-2025?ref=feature/aimyc-001-cleanbench&dir=theory/hackathon-mycology-workflow-puml";
      flake = false; # Since it's a directory, not a flake itself
    };

    nixOntologyRepo = {
      url = "github:meta-introspector/ontology";
      flake = false;
    };

    #    month10Flake = { url = "github:meta-introspector/time-2025?ref=feature/aimyc-001-cleanbench&dir=10"; };
    month10Flake = { url = "path:./10"; };

    # 5. Data Sources Flake (as a path input)
    dataSources = {
      url = "./flakes/data-sources";
      inputs = {
        nixpkgs = { url = "github:meta-introspector/nixpkgs?ref=feature/CRQ-016-nixify"; };
        flake-utils = { url = "github:meta-introspector/flake-utils?ref=feature/CRQ-016-nixify"; };
      };
    };
  };

  outputs = { self, nixpkgs, ... }@inputs:
    let
      lib' = nixpkgs.lib;
      secretsModule = import ./lib/secrets.nix { lib = lib'; };
      sopsSecretsPath = secretsModule.options.sopsSecretsPath.default;
    in
    (inputs.nixIntrospector.lib.eachDefaultSystem (system:
      let
        pkgs = import nixpkgs { inherit system; };
        inherit (pkgs) lib;
        
        mycologyWorkflow = inputs.nixTaskNew;

        sopsSecretsDir = {
          url = "path:${sopsSecretsPath}";
          flake = false;
        };

        nixCodeIndexerModule = import (self + "/10/01/docs/theory/nix_code_indexer.nix") { inherit lib pkgs builtins; };

        nixFileIndexDerivation = nixCodeIndexerModule.indexNixFiles {
          path = self;
          projectRoot = self;
          name = "flake-nix-files-index";
        };

        nixTermExtractor = inputs.month10Flake.crqTextExtractor;
        nGramGenerator = inputs.month10Flake.nGramGenerator;

        qa = pkgs.callPackage ./qa.nix { 
          inherit self;
          nix-stdlib = inputs.nix-stdlib;
          rnix-parser = inputs.rnix-parser;
          nixTermExtractor = nixTermExtractor;
          nGramGenerator = nGramGenerator;
          month10Flake = inputs.month10Flake;
        };

        selfIngestionDerivation = pkgs.stdenv.mkDerivation {
          pname = "simple-quine";
          version = "0.1";
          buildCommand = ''
            mkdir -p $out
            echo "hello from simple quine" > $out/hello.txt
          '';
        };

        exampleUrlFetch = import (self + "/example_url_fetch.nix") {
          inherit pkgs lib builtins self nixpkgs nixFileIndexDerivation;
          nixOntologyRepo = inputs.nixOntologyRepo;
        };
      in
      {
        packages = {
          default = selfIngestionDerivation;
          exampleUrlFetch = exampleUrlFetch.fetchedWebsite;
          ontologyUrls = exampleUrlFetch.extractedUrls;
          generateHackathonUml = import ./theory/generate_hackathon_uml.nix { inherit pkgs lib self; };
        };

        apps = {
          default = {
            type = "app";
            program = "${pkgs.writeShellScript "run-quine" ''
              echo "--- Running the Self-Ingesting Quine ---"
              QUINE_OUTPUT=$(nix build --no-link --print-out-paths .#packages.${system}.default)
              echo "Quine Derivation Output Path: $QUINE_OUTPUT"
              echo "--- Content of the modified flake.nix ---"
              cat "$QUINE_OUTPUT/flake.nix"
              echo "--- Quine execution complete ---"
            ''}";
          };
        };

        devShells = {
          default = pkgs.mkShell {
            packages = with pkgs; [
              vale
              pre-commit
              jq
              statix
              nixpkgs-fmt
              pkgs.nodejs_22
              inputs.node2nix-src.packages.${system}.default
              ncurses
              gnupg
              inputs.nurl.packages.${system}.default
              deadnix
            ];
            shellHook = ''
              echo "Welcome to the Nix development shell!"
              echo "Remember to run 'pre-commit install' to enable Git hooks."
            '';
          };
        };

        checks = qa;
      }
    )) // {
      lib = {
        sourcePath = self;
        sopsSecretsPath = sopsSecretsPath;
      };
    };
}