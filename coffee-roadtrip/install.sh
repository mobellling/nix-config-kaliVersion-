#!/usr/bin/env bash
set -euo pipefail

source_directory=$(cd -- "$(dirname -- "$(realpath -- "$0")")" && pwd)
data_directory=${XDG_DATA_HOME:-"$HOME/.local/share"}
destination="$data_directory/coffee-roadtrip"
command_directory="$HOME/.local/bin"
launchers=(coffee-roadtrip xfce-tty1)
nix=${COFFEE_NIX:-$(command -v nix || true)}
if [[ -z $nix && -x /nix/var/nix/profiles/default/bin/nix ]]; then
    nix=/nix/var/nix/profiles/default/bin/nix
fi

if [[ ${1:-} != --files-only && -z $nix ]]; then
    printf '%s\n' '需要已启用的 Nix。' >&2
    exit 1
fi
for launcher in "${launchers[@]}"; do
    command_path="$command_directory/$launcher"
    if [[ -e $command_path || -L $command_path ]]; then
        if [[ $(readlink -- "$command_path") != "$destination/bin/$launcher" ]]; then
            printf '%s 已存在。\n' "$command_path" >&2
            exit 1
        fi
    fi
done
mkdir -p -- "$data_directory" "$command_directory"
if [[ ! -e $destination ]]; then
    staging=$(mktemp -d -- "$data_directory/.coffee-roadtrip.XXXXXX")
    trap 'rm -rf -- "$staging"' EXIT
    for item in assets bin config home-manager libexec vendor LICENSE-mimvoid README.md flake.nix flake.lock; do
        if [[ -e $source_directory/$item ]]; then cp -a -- "$source_directory/$item" "$staging/"; fi
    done
    "$staging/bin/coffee-download-assets" "$staging/assets"
    mv -T -- "$staging" "$destination"
    trap - EXIT
fi

if [[ ${1:-} != --files-only ]]; then
    extra=()
    if [[ -n ${COFFEE_NIXPKGS:-} ]]; then
        extra=(--override-input nixpkgs "$COFFEE_NIXPKGS" --no-write-lock-file)
    fi
    "$nix" --extra-experimental-features 'nix-command flakes' build \
        "path:$destination" --out-link "$destination/runtime" "${extra[@]}"
fi
for launcher in "${launchers[@]}"; do
    command_path="$command_directory/$launcher"
    if [[ ! -L $command_path ]]; then
        ln -s -- "$destination/bin/$launcher" "$command_path"
    fi
done
"$command_directory/coffee-roadtrip" --check
