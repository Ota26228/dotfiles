#!/usr/bin/env bash
# Shortcut cheat sheet for mango. Bound to Super+?.
# Parses the live config so the list never drifts from the real keybindings.

CONF="$HOME/.config/mango/config.conf"
THEME="$HOME/dotfiles/rofi/cheatsheet.rasi"

format() {
    grep -E '^(bind|mousebind)=' "$CONF" | while IFS= read -r line; do
        line="${line#bind=}"
        line="${line#mousebind=}"
        mods="${line%%,*}"; rest="${line#*,}"
        key="${rest%%,*}";  action="${rest#*,}"

        # Humanise the action.
        case "$action" in
            spawn,*)            desc="起動  ${action#spawn,}" ;;
            killclient*)        desc="ウィンドウを閉じる" ;;
            togglefullscreen*)  desc="全画面切替" ;;
            togglefloating*)    desc="フロート切替" ;;
            focusdir,left)      desc="フォーカス ←" ;;
            focusdir,right)     desc="フォーカス →" ;;
            focusdir,down)      desc="フォーカス ↓" ;;
            focusdir,up)        desc="フォーカス ↑" ;;
            exchange_client,*)  desc="ウィンドウ移動 ${action#exchange_client,}" ;;
            view,*)             desc="タグ表示 ${key}" ;;
            tag,*)              desc="タグへ送る ${key}" ;;
            zoom*)              desc="マスターと入替" ;;
            reload_config*)     desc="設定リロード" ;;
            switch_layout*)     desc="レイアウト切替" ;;
            *)                  desc="$action" ;;
        esac

        # Humanise the modifier/key string.
        keys="${mods}+${key}"
        keys="${keys//SUPER/Super}"
        keys="${keys//SHIFT/Shift}"
        keys="${keys//CTRL/Ctrl}"
        keys="${keys//ALT/Alt}"
        keys="${keys//NONE+/}"

        printf '%-26s %s\n' "$keys" "$desc"
    done
}

format | rofi -dmenu -i -p "ショートカット" -theme "$THEME" \
    -no-custom -format s >/dev/null
