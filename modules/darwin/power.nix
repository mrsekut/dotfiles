{ ... }:

{
  # nix-darwin の power モジュールは AC / バッテリーを区別できないため、pmset を直接叩く
  # 確認: pmset -g custom
  system.activationScripts.postActivation.text = ''
    pmset -c sleep 0          # 電源接続時：システムスリープしない（画面オフ中も処理を継続）
    pmset -c displaysleep 10  # 電源接続時：10分で画面オフ
    pmset -b sleep 15         # バッテリー時：15分でシステムスリープ
  '';
}
