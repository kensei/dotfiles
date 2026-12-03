#!/bin/sh

while true; do
  /bin/sh "$HOME/dotfiles/scripts/mac-show-status.sh" || exit 1
  sleep 10
done
