{ pkgs, lib, config, ... }:

# Self-contained module: copy this file to any home-manager repo and import it.
#
# Installs `connect-airpods` on PATH (~/.nix-profile/bin/connect-airpods).
#
# One-time manual steps per Mac:
#   1. Find the address of your AirPods:
#        system_profiler SPBluetoothDataType
#      and save it outside the repo, so it never ends up in git:
#        mkdir -p ~/.config/connect-airpods
#        echo 'aa-bb-cc-dd-ee-ff' > ~/.config/connect-airpods/mac-address
#   2. In Alfred, create a workflow: Keyword trigger (e.g. `arp`) connected
#      to a Run Script action (/bin/zsh) containing:
#        $HOME/.nix-profile/bin/connect-airpods
#   3. Grant Alfred access in System Settings > Privacy & Security > Bluetooth.
{
  options.programs.airpods.enable = lib.mkEnableOption "connect-airpods script";

  config = lib.mkIf config.programs.airpods.enable {
    home.packages = [
      (pkgs.writeShellApplication {
        name = "connect-airpods";
        runtimeInputs = [ pkgs.blueutil ];
        text = ''
          mac_file="$HOME/.config/connect-airpods/mac-address"
          if [[ ! -s "$mac_file" ]]; then
            echo "connect-airpods: put your AirPods' Bluetooth address in $mac_file" >&2
            exit 1
          fi
          blueutil --connect "$(<"$mac_file")"
        '';
      })
    ];
  };
}
