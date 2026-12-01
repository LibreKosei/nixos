{
    description = "A very basic NixOS configuration";

    inputs = {
        nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

        kvim.url = "github:LibreKosei/kvim"; 

        nix-minecraft.url = "github:Infinidoge/nix-minecraft";

        icon-browser.url = "github:Aylur/icon-browser";
        
        pebble-icon-theme.url = "github:fleugle/Pebble-Icon-Theme-flake";

        freesmLauncher.url = "github:FreesmTeam/FreesmLauncher";

        noctalia.url = "github:noctalia-dev/noctalia/cachix";

        umbriel.url = "github:noctalia-dev/umbriel/cachix";

        hylki.url = "github:clementpoiret/hylki-flake";

        nix-flatpak.url = "github:gmodena/nix-flatpak";

        todav-flatpak = {
            url = "https://github.com/AperteDev/todav/releases/download/v2.9.0/dev.aperte.Todav-x86_64.flatpak";
            flake = false;
        };
    };

    outputs = { self, nixpkgs, noctalia, umbriel, kvim, nix-flatpak, ... }@inputs: 
    let
        system = "x86_64-linux";
        lib = nixpkgs.lib;
    in
    {
        # overlays.default = import ./overlays inputs;
        nixosConfigurations.nixos = lib.nixosSystem {
            inherit system;
            specialArgs = { inherit inputs; };
            modules = [
                noctalia.nixosModules.default
                umbriel.nixosModules.default
                kvim.nixosModules.default
                nix-flatpak.nixosModules.nix-flatpak
                ./hosts/laptop/configuration.nix                
                ./modules/default.nix
                # { nixpkgs.overlays = [ (import ./overlays inputs) ]; }
            ];
        };
    };
}
