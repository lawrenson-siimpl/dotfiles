#!/usr/bin/env bash
# set -eux

TOP="$(dirname $(realpath $0))" # $HOME/dotfiles
FILES=(
  ~/.bashrc
  ~/.tmux.conf
  ~/.gitconfig
  ~/.config/git/ignore
  ~/.config/nvim/init.lua
  ~/Library/Application\ Support/Code/User/settings.json
  ~/Library/Application\ Support/Code/User/keybindings.json
)

sync_cmd() {
  for file in "${FILES[@]}"; do
    # Get relative path from $HOME (strip leading ~/)
    rel="${file#~/}"

    # Isolate subdir path (everything except the filename)
    subdir="${rel%/*}"
    if [ "$subdir" = "$rel" ]; then
      subdir=""
    fi

    # Create subdir under repo's literal '~' dir if needed
    if [ -n "$subdir" ]; then
      mkdir -p "${TOP}/~/${subdir}"
    fi

    # Copy file from $HOME into repo under literal '~' dir
    src="${HOME}/${rel}"
    dst="${TOP}/~/${rel}"
    cp "${src}" "${dst}"
  done
}

diff_cmd() {
  any=0
  for file in "${FILES[@]}"; do
    rel="${file#~/}"
    src="${HOME}/${rel}"
    dst="${TOP}/~/${rel}"

    if [ ! -f "$src" ] || [ ! -f "$dst" ]; then
      continue
    fi

    if ! diff -q "$src" "$dst" > /dev/null 2>&1; then
      echo "=== $file differs ==="
      diff "$src" "$dst" || true
      any=1
    fi
  done

  if [ "$any" -eq 0 ]; then
    echo "all files match repo"
  fi
}

case "${1:-}" in
  --sync) sync_cmd ;;
  --diff) diff_cmd ;;
  *) echo "usage: $0 --sync | --diff" >&2; exit 1 ;;
esac
