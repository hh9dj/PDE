{
  description = "khalil's PDE - NixOS + macOS + WSL workstation configs";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-darwin = {
      url = "github:nix-darwin/nix-darwin/nix-darwin-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-homebrew.url = "github:zhaofengli/nix-homebrew";
    musnix = {
      url = "github:musnix/musnix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    disko = {
      url = "github:nix-community/disko/latest";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    flake-utils.url = "github:numtide/flake-utils";
    llm-agents.url = "github:numtide/llm-agents.nix";
    hints = {
      url = "github:AlfredoSequeida/hints/stable";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      nixpkgs,
      home-manager,
      nix-darwin,
      nix-homebrew,
      musnix,
      flake-utils,
      ...
    }@inputs:
    (flake-utils.lib.eachDefaultSystem (
      system:
      let
        pkgs = nixpkgs.legacyPackages.${system};
      in
      {
        devShells.default = pkgs.mkShell {
          packages = with pkgs; [
            yq-go
            bun
            gum
            # test tools for the windows/ dotfiles
            zellij
            powershell
            nushell
            (writeShellScriptBin "clone-projects" (builtins.readFile ./common/git/clone-projects))
          ];
        };
      }
    ))
    // {
      nixosConfigurations.nixos = nixpkgs.lib.nixosSystem {
        specialArgs = { inherit inputs; };
        modules = [
          ./nixos/configuration.nix
          inputs.disko.nixosModules.disko
          inputs.hints.nixosModules.default
          musnix.nixosModules.musnix
          home-manager.nixosModules.home-manager
          ./nixos/home.nix
        ];
      };
      diskoConfigurations.default = import ./nixos/disko.nix;

      darwinConfigurations.macbook = nix-darwin.lib.darwinSystem {
        specialArgs = { inherit inputs; };
        modules = [
          nix-homebrew.darwinModules.nix-homebrew
          ./macos/configuration.nix
          home-manager.darwinModules.home-manager
          ./macos/home.nix
        ];
      };

      homeConfigurations.khalil = home-manager.lib.homeManagerConfiguration {
        pkgs = nixpkgs.legacyPackages.x86_64-linux;
        modules = [ ./wsl/home.nix ];
        extraSpecialArgs = { inherit inputs; };
      };
    };
}
