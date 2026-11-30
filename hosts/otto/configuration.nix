{ config, pkgs, lib, inputs, ... }:
{
  # ── ブート（UEFI + systemd-boot）─────────────────────────────
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  # LUKSのアンロック設定は disko.nix から自動生成される（ここには書かない）

  # ── ホスト名 / 時刻 / ロケール ───────────────────────────────
  networking.hostName = "otto";
  time.timeZone = "Asia/Tokyo";
  i18n.defaultLocale = "ja_JP.UTF-8";
  console.keyMap = "us";

  # ── ネットワーク（現環境と同じ NetworkManager）──────────────
  networking.networkmanager.enable = true;
  # WiFi 省電力を無効化（iwlwifi の省電力起因のレイテンシ跳ね/取りこぼし対策）。
  # バッテリー消費は 0.1〜0.5W 程度増えるが、回線安定を優先。
  networking.networkmanager.wifi.powersave = false;

  # ── CPU マイクロコード（Intel）──────────────────────────────
  hardware.cpu.intel.updateMicrocode = true;

  # ── オーディオ（pipewire）───────────────────────────────────
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    pulse.enable = true;
  };
  security.rtkit.enable = true;
  # pipewire の x11-bell モジュールが Xwayland に繋ぐのを防ぐ（DISPLAY を空に）。
  # これで端末ベル(X11)機能は無効化されるが、Xwayland を常駐させない。
  systemd.user.services.pipewire.environment.DISPLAY = "";

  # ── Bluetooth ───────────────────────────────────────────────
  hardware.bluetooth.enable = true;
  hardware.bluetooth.powerOnBoot = true;
  hardware.bluetooth.settings = {
    General = {
      JustWorksRepairing = "always";
      Experimental = true;
      Privacy = "device";
    };
    LE = {
      MinConnectionInterval = 7;
      MaxConnectionInterval = 9;
      ConnectionLatency = 0;
      ConnectionSupervisionTimeout = 500;
    };
  };
  # ZMKキーボードのBLE接続安定化
  boot.extraModprobeConfig = "options bluetooth disable_ertm=1";

  virtualisation.libvirtd.qemu.vhostUserPackages = [ pkgs.virtiofsd ];

  # ── 日本語入力（fcitx5-mozc）────────────────────────────────
  i18n.inputMethod = {
    enable = true;
    type = "fcitx5";
    fcitx5.addons = [ pkgs.fcitx5-mozc ];
    fcitx5.waylandFrontend = true;
  };

  # ── コンポジタ mango（flake の NixOS モジュール）─────────────
  programs.mango.enable = true;

  programs.thunar = {
    enable = true;
    plugins = with pkgs; [
        thunar-volman
        thunar-archive-plugin
    ];
  };

  services.gvfs.enable = true;
  services.udisks2.enable = true;



  # ── ログイン（ly）────────────────────────────────────────────
  services.displayManager.ly.enable = true;
  services.displayManager.ly.settings = {
    animate = true;
    animation = "matrix";
  };

  # ── polkit / xdg-portal ─────────────────────────────────────
  security.polkit.enable = true;
  security.pam.services.swaylock = {};
  xdg.portal = {
    enable = true;
    extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
  };

  # ── フォント（日本語 + Nerd Fonts + 汎用）───────────────────
  fonts.packages = with pkgs; [
    noto-fonts
    noto-fonts-cjk-sans
    noto-fonts-color-emoji
    dejavu_fonts
    open-sans
    roboto
    roboto-mono
    font-awesome
    # Nerd Fonts（細分化attr。必要なものだけ）
    nerd-fonts.fira-code
    nerd-fonts.hack
    nerd-fonts.jetbrains-mono
    nerd-fonts.iosevka
    nerd-fonts.symbols-only
  ];

  # ── シェル（fish）───────────────────────────────────────────
  programs.fish.enable = true;

  # ── ユーザー ────────────────────────────────────────────────
  users.users.ota2525 = {
    isNormalUser = true;
    description = "ota2525";
    extraGroups = [ "wheel" "networkmanager" "video" "audio" "docker" "libvirtd" "dialout" ];
    shell = pkgs.fish;
    # 初回インストール時に passwd で設定。後で hashedPassword 等に変更可
  };


  # ── swap（現環境と同じ zram）────────────────────────────────
  zramSwap.enable = true;

  # ── Nix 設定（flakes 常用）──────────────────────────────────
  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };

  # unfree アプリ（slack/spotify/zoom/typora/steam 等）を許可
  nixpkgs.config.allowUnfree = true;

  programs.nix-ld.enable = true;

  # ── 仮想化 / サービス
  virtualisation.docker.enable = true;
  # dockerd を boot 時に起動せず、docker コマンド使用時にソケット起動（アイドル時のメモリ節約）
  virtualisation.docker.enableOnBoot = false;
  virtualisation.libvirtd = {
    enable = true;
    # 起動時に前回シャットダウン時点で動作中だったVMを自動復元しない
    # （autostartを明示したVMのみ起動）。再起動時はサスペンドせず正常停止。
    onBoot = "ignore";
    onShutdown = "shutdown";
  };
  programs.virt-manager.enable = true;
  # libvirtd.service を boot 起動から外す。libvirtd.socket が有効なので
  # winboat/virsh 等が接続した時に自動起動する（アイドル時のメモリ節約）。
  systemd.services.libvirtd.wantedBy = lib.mkForce [ ];

  services.tailscale.enable = false;
  services.flatpak.enable = true;
  services.blueman.enable = true;

  # ── SSH ─────────────────────────────────────────────────────
  # クライアント + ssh-agent（git@github 等で使う）。
  # 秘密鍵 ~/.ssh はユーザーデータなのでバックアップから復元すること。
  programs.ssh.startAgent = true;
  # otto へ外部から SSH ログインしたい場合は ↓ を true に
  services.openssh.enable = false;

  programs.steam.enable = true;   # lib32/driver 周りも面倒を見てくれる

  # ── システム最小パッケージ（ユーザーアプリは home.nix）──────
  environment.systemPackages = with pkgs; [ git vim wget ];

  # ── Wayland ネイティブ優先（Xwayland を極力使わない / メモリ・レイテンシ節約）──
  environment.sessionVariables = {
    NIXOS_OZONE_WL = "1";            # Electron/Chromium 系（Spotify/VSCode/Slack/vesktop/zoom 等）を Wayland で
    MOZ_ENABLE_WAYLAND = "1";        # Firefox / zen-browser を Wayland で
    QT_QPA_PLATFORM = "wayland;xcb"; # Qt は Wayland 優先、失敗時のみ xcb にフォールバック
  };

  # 一度決めたら変えない（このマシンの初期NixOSバージョン）
  system.stateVersion = "26.05";

  # avahi は旧システム(gomi-cam)用だったが解体済みのため無効化（常駐メモリ節約）。
  services.avahi.enable = false;
networking.firewall.allowedTCPPorts = [ 8765 ];

}
