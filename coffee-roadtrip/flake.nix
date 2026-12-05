{
  description = "Coffee Roadtrip session for Kali Linux";

  inputs.ags.url = "tarball+https://codeload.github.com/Aylur/ags/tar.gz/12e0bfefd2051c43d7450123fcb095f655b891e8";
  inputs.astal.url = "tarball+https://codeload.github.com/aylur/astal/tar.gz/684dd1c7313c40777bc3c63391d7e27659793af6";
  inputs.nixpkgs.url = "tarball+https://codeload.github.com/nixos/nixpkgs/tar.gz/7ffd9ae656aec493492b44d0ddfb28e79a1ea25d";
  inputs.ags.inputs.astal.follows = "astal";
  inputs.ags.inputs.nixpkgs.follows = "nixpkgs";
  inputs.astal.inputs.nixpkgs.follows = "nixpkgs";

  outputs = { ags, astal, nixpkgs, ... }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
      # Older Astal and AGS use the original name of Nixpkgs' GTK 3 hook.
      compat = nixpkgs // {
        legacyPackages = nixpkgs.legacyPackages // {
          ${system} = pkgs.extend (_: prev: {
            wrapGAppsHook = prev.wrapGAppsHook3 or prev.wrapGAppsHook;
          });
        };
      };
      astalOutputs = (import "${astal}/flake.nix").outputs {
        self = astalOutputs;
        nixpkgs = compat;
      };
      agsOutputs = (import "${ags}/flake.nix").outputs {
        self = agsOutputs;
        astal = astalOutputs;
        nixpkgs = compat;
      };
      desktop = agsOutputs.packages.${system};
      originalAgs = desktop.ags.override {
        extraPackages = with desktop; [
          hyprland tray network bluetooth wireplumber battery notifd mpris
        ];
      };
      fletchling = pkgs.stdenv.mkDerivation {
        pname = "fletchling";
        version = "0.1.0";
        src = ./vendor/fletchling;
        nativeBuildInputs = [ pkgs.nim ];
        buildPhase = ''
          runHook preBuild
          nim c -d:release --nimcache:"$TMPDIR/nimcache" --out:fletchling src/fletchling.nim
          runHook postBuild
        '';
        installPhase = ''
          install -Dm755 fletchling "$out/bin/fletchling"
          install -Dm644 LICENSE "$out/share/licenses/fletchling/LICENSE"
        '';
      };
    in {
      packages.${system} = {
        default = pkgs.buildEnv {
          name = "coffee-roadtrip-desktop";
          paths = with pkgs; [
            originalAgs fletchling swww dart-sass brightnessctl adwaita-icon-theme papirus-icon-theme
          ];
        };
        ags = originalAgs;
        inherit fletchling;
        tools = pkgs.buildEnv {
          name = "coffee-roadtrip-tools";
          paths = with pkgs; [ kitty eza fuzzel grim weston swww ];
        };
      };
    };
}
