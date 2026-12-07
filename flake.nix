{
  description = "Home Manager Configuration";

  inputs = {
    nixpkgs.follows = "nixpkgs-stable";
    nixpkgs-unstable.url = "https://channels.nixos.org/nixos-unstable/nixexprs.tar.zst";
    nixpkgs-stable.url = "https://channels.nixos.org/nixos-26.11/nixexprs.tar.zst";
    nixpkgs-bleeding.url = "github:nixos/nixpkgs/master";
    llm-agents.url = "github:numtide/llm-agents.nix";
    treefmt-nix = {
      url = "github:numtide/treefmt-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    flake-parts.url = "github:hercules-ci/flake-parts";

    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixvim-config = {
      url = "github:skyethepinkcat/nixvim/release-26.11";
      inputs = {
        skyepkgs.follows = "skyepkgs";
        nixpkgs.follows = "nixpkgs";
      };
    };

    claude-prompt = {
      url = "github:skyethepinkcat/claude-prompt";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    skyepkgs = {
      url = "github:skyethepinkcat/skyepkgs";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.flake-parts.follows = "flake-parts";
    };
    nix-hosts = {
      url = "github:skyethepinkcat/nix-hosts";
      flake = false;
    };
    nur = {
      url = "github:nix-community/NUR";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.flake-parts.follows = "flake-parts";
    };
    discord_tee = {
      url = "github:skye-random-crap/discord_tee";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  nixConfig = {
    extra-substituters = [
      "https://cache.numtide.com"
      "https://skyethepinkcat.cachix.org"
    ];
    extra-trusted-public-keys = [
      "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
      "skyethepinkcat.cachix.org-1:N9c9/ovsKf24kIgQpGvU6+wjYyGNjPPESgM6gP7weKk="
    ];
  };

  outputs =
    inputs@{
      flake-parts,
      home-manager,
      ...
    }:
    flake-parts.lib.mkFlake { inherit inputs; } {
      imports = [
        ./flake
        inputs.home-manager.flakeModules.home-manager
      ];

      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "aarch64-darwin"
      ];

      debug = true;

      perSystem =
        {
          pkgs,
          system,
          ...
        }:
        {
          # devShells.${system}.default
          devShells.default = pkgs.mkShell {
            packages = with pkgs; [
              nixfmt
              just
              shfmt
              age
              sops
              treefmt
              (ruby.withPackages (
                ps: with ps; [
                  rubocop
                  rainbow
                  minitest
                ]
              ))
            ];
          };
        };
    };
}
