#!/usr/bin/env bash
# Run wallust with the config that matches its version: `WallustRun.sh <image> [wallust run options]`.
# wallust 4 refuses v3 configs, and its palette makes color0/color8 and the text colours darker than v3 did.
# On v4 it uses wallust-v4.toml and a copy of the templates lightened to match the v3 look
# (amounts measured against v3 output on several wallpapers).
W="$HOME/.config/wallust"
[[ $(wallust --version 2>/dev/null) =~ ([0-9]+)\. ]] || exit 1
(( BASH_REMATCH[1] >= 4 )) || exec wallust run "$@"

T4="$HOME/.cache/wallust-v4-templates"
if [[ ! -d $T4 || -n $(find "$W/templates" -newer "$T4" -print -quit) ]]; then
    rm -rf "$T4" && cp -r "$W/templates" "$T4" && touch "$T4"
    sed -i -E 's/\{\{(color0)( \| strip)?\}\}/{{\1 | lighten(0.15)\2}}/g
               s/\{\{(color8)( \| strip)?\}\}/{{\1 | lighten(0.3)\2}}/g
               s/\{\{(color7|color15)( \| strip)?\}\}/{{\1 | lighten(0.2)\2}}/g
               s/\{\{(foreground)( \| strip)?\}\}/{{\1 | lighten(0.4)\2}}/g' "$T4"/*
fi
exec wallust run -C "$W/wallust-v4.toml" --templates-dir "$T4" "$@"
