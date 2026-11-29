{
  description = "Haakez Niri Flake System";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    # This revision provides the Vesktop build verified to stream on Niri.
    nixpkgs-vesktop.url = "github:NixOS/nixpkgs/2786a2a72088ecf32aea5b3ec52099e6a7cff78f";
    nix-flatpak.url = "github:gmodena/nix-flatpak";
    radmin-vpn-linux = {
      url = "github:baptisterajaut/radmin-vpn-linux";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    spicetify-nix = {
      url = "github:Gerg-L/spicetify-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    textfox.url = "github:adriankarlen/textfox";
  };

  outputs = { self, nixpkgs, home-manager, nix-flatpak, ... } @ inputs:
  let
    vesktopModule = { pkgs, ... }: {
      environment.systemPackages = [
        inputs.nixpkgs-vesktop.legacyPackages.${pkgs.stdenv.hostPlatform.system}.vesktop
      ];
    };
  in {
    nixosConfigurations = {
      "nixos_laptop" = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        specialArgs = { inherit inputs; };
        modules = [
          ./hosts/nixos_laptop/configuration.nix
          vesktopModule
          nix-flatpak.nixosModules.nix-flatpak
          home-manager.nixosModules.home-manager
          {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.extraSpecialArgs = { inherit inputs; };
            home-manager.users.haakez = import ./hosts/nixos_laptop/home.nix;
          }
        ];
      };
      "nixos" = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        specialArgs = { inherit inputs; };
        
        modules = [
          ./hosts/nixos/configuration.nix
          vesktopModule
          { nixpkgs.overlays = [ inputs.radmin-vpn-linux.overlays.default ]; }
          nix-flatpak.nixosModules.nix-flatpak 
          home-manager.nixosModules.home-manager
          {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.extraSpecialArgs = { inherit inputs; };
            
            home-manager.users.haakez = import ./home.nix;
          }
        ];
      };
    };
  };
}
