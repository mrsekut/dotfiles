{ lib, ... }:
{
  # Option+Space で Orca をトグルする Karabiner のルール。Karabiner の画面で Enable する。
  home.file.".config/karabiner/assets/complex_modifications/orca_toggle.json".text =
    builtins.toJSON (lib.importJSON ./karabiner_toggle.json);
}
