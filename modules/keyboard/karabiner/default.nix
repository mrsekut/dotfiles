{ config, ... }:

let
  here = "${config.home.homeDirectory}/dev/github.com/mrsekut/dotfiles/modules/keyboard/karabiner";
in
{
  # Karabiner は GUI での変更を karabiner.json に書き込むので、Nix store ではなく dotfiles 内の実ファイルへリンクする。
  # karabiner.json 単体を symlink にすると変更を検知できないため、ディレクトリごとリンクする (公式ドキュメントの推奨)。
  home.file.".config/karabiner".source = config.lib.file.mkOutOfStoreSymlink "${here}/config";
}
