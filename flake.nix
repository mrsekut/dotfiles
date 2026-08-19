{
  description = "my dotfiles";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs?ref=nixos-unstable";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-darwin = {
      url = "github:LnL7/nix-darwin";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    agenix = {
      url = "github:ryantm/agenix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-homebrew = {
      url = "github:zhaofengli-wip/nix-homebrew";
    };
    homebrew-cask = {
      url = "github:homebrew/homebrew-cask";
      flake = false;
    };
    homebrew-bundle = {
      url = "github:homebrew/homebrew-bundle";
      flake = false;
    };
    stablyai-orca-tap = {
      url = "github:stablyai/homebrew-orca";
      flake = false;
    };

    codex = {
      url = "github:herp-inc-hq/codex/release-26.05";
    };

    # mrsekut's libraries
    git-fixup = {
      url = "github:mrsekut/git-fixup";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # nix-index-database (for comma)
    nix-index-database = {
      url = "github:Mic92/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-claude-code = {
      url = "github:ryoppippi/nix-claude-code";
    };

    crit = {
      url = "github:tomasz-tomczyk/crit";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Agent Skills
    agent-skills = {
      url = "github:Kyure-A/agent-skills-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    anthropic-skills = {
      url = "github:anthropics/skills";
      flake = false;
    };
    intellectronica-skills = {
      url = "github:intellectronica/agent-skills";
      flake = false;
    };
    mrsekut-skills = {
      url = "github:mrsekut/agent-skills";
      flake = false;
    };
    mrsekut-private-skills = {
      url = "git+ssh://git@github.com/mrsekut/agent-skills-private";
      flake = false;
    };
    openai-skills = {
      url = "github:openai/skills";
      flake = false;
    };
    playwriter-skills = {
      url = "github:remorses/playwriter";
      flake = false;
    };
    cosense-skills = {
      url = "github:helpfeel/cosense-cli";
      flake = false;
    };
    gh-stack-skills = {
      url = "github:github/gh-stack";
      flake = false;
    };
    cognitive-rhythm-writing-skill = {
      url = "git+https://gist.github.com/k16shikano/eb2929f13ed19c97188393d297be8432";
      flake = false;
    };
    japanese-tech-writing-skill = {
      url = "git+https://gist.github.com/k16shikano/fd287c3133457c4fd8f5601d34aa817d";
      flake = false;
    };
    grove-deep-research-skills = {
      url = "github:foxn2000/grove-deep-research";
      flake = false;
    };
  };

  outputs =
    {
      nixpkgs,
      home-manager,
      codex,
      nix-darwin,
      agenix,
      nix-homebrew,
      homebrew-cask,
      homebrew-bundle,
      stablyai-orca-tap,
      git-fixup,
      nix-index-database,
      nix-claude-code,
      crit,
      agent-skills,
      anthropic-skills,
      intellectronica-skills,
      mrsekut-skills,
      mrsekut-private-skills,
      openai-skills,
      playwriter-skills,
      cosense-skills,
      gh-stack-skills,
      cognitive-rhythm-writing-skill,
      japanese-tech-writing-skill,
      grove-deep-research-skills,
      ...
    }:
    let
      system = "aarch64-darwin";
      # system = "x86_64-darwin";

      pkgs = import nixpkgs {
        inherit system;
        overlays = [
          nix-claude-code.overlays.default
          codex.overlays.default
        ];
        config.allowUnfreePredicate =
          pkg:
          builtins.elem (nixpkgs.lib.getName pkg) [
            "1password-cli"
            "claude"
            "terraform"
          ];
      };

      commonHomeModules = [
        nix-index-database.homeModules.nix-index
        agent-skills.homeManagerModules.default
        agenix.homeManagerModules.default
        ./modules/ai/agent-skills.nix
        ./modules/home-manager.nix
      ];

      commonExtraSpecialArgs = {
        git-fixup = git-fixup.packages.${system}.default;
        agenix = agenix.packages.${system}.default;
        # crit はバイナリと skill の両方を flake source から取り出すため、
        # package ではなく flake input そのものを渡し、module 側で導出する。
        inherit crit;
        # codex の skills/ を agent-skills の source として使うため flake input を渡す。
        inherit codex;
        inherit anthropic-skills intellectronica-skills mrsekut-skills mrsekut-private-skills openai-skills playwriter-skills cosense-skills gh-stack-skills cognitive-rhythm-writing-skill japanese-tech-writing-skill grove-deep-research-skills;
      };

      commonDarwinModules = [
        ./modules/options.nix
        ./modules/nix-darwin.nix
        nix-homebrew.darwinModules.nix-homebrew
        ./modules/homebrew.nix
        ./modules/apps
        ./modules/keyboard/karabiner/app.nix
        ./modules/1password/app.nix
        ./modules/terminals/warp/app.nix
        ./modules/ai/claude/app.nix
        ./modules/editors/cursor/app.nix
        ./modules/orbstack/app.nix
        ./modules/orca/app.nix
        ./modules/herdr/app.nix
      ];
    in
    {
      homeConfigurations = {
        "mrsekut@personal" = home-manager.lib.homeManagerConfiguration {
          inherit pkgs;
          extraSpecialArgs = commonExtraSpecialArgs;
          modules = commonHomeModules ++ [
            { dotfiles.profile = "personal"; }
          ];
        };

        "mrsekut@work" = home-manager.lib.homeManagerConfiguration {
          inherit pkgs;
          extraSpecialArgs = commonExtraSpecialArgs;
          modules = commonHomeModules ++ [
            { dotfiles.profile = "work"; }
            codex.homeModules.default
            {
              codex.standardPackages.enable = true;
              # cosense は modules/cosense-cli の自作ラッパー (PAT router) を使うため、
              # codex の標準パッケージが入れる公式 cosense-cli (bin/cosense 衝突) は除外する。
              codex.standardPackages.ignore = [ "cosense-cli" ];
            }
          ];
        };
      };

      darwinConfigurations = {
        "mrsekut@personal" = nix-darwin.lib.darwinSystem {
          specialArgs = { inherit homebrew-cask homebrew-bundle stablyai-orca-tap; };
          system = system;
          modules = commonDarwinModules ++ [
            { dotfiles.profile = "personal"; }
          ];
        };

        "mrsekut@work" = nix-darwin.lib.darwinSystem {
          specialArgs = { inherit homebrew-cask homebrew-bundle stablyai-orca-tap; };
          system = system;
          modules = commonDarwinModules ++ [
            { dotfiles.profile = "work"; }
          ];
        };
      };
    };
}
