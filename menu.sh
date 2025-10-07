#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
INVENTORY_FILE="$ROOT_DIR/inventory.ini"

mapfile -t PLAYBOOKS < <(find "$ROOT_DIR" -maxdepth 2 -type f -name 'playbook.yml' | sort)

if (( ${#PLAYBOOKS[@]} == 0 )); then
  echo "No playbook.yml files found under $ROOT_DIR."
  exit 1
fi

echo "Select a playbook to run:"
for i in "${!PLAYBOOKS[@]}"; do
  rel_path="${PLAYBOOKS[$i]#"$ROOT_DIR/"}"
  printf "%2d) %s\n" "$((i+1))" "$rel_path"
done
printf " 0) Exit\n"

read -rp "Enter choice [0-${#PLAYBOOKS[@]}]: " CHOICE

if ! [[ "$CHOICE" =~ ^[0-9]+$ ]]; then
  echo "Invalid choice."
  exit 1
fi

if (( CHOICE == 0 )); then
  echo "Exiting."
  exit 0
fi

INDEX=$((CHOICE - 1))
if (( INDEX < 0 || INDEX >= ${#PLAYBOOKS[@]} )); then
  echo "Invalid choice."
  exit 1
fi

SELECTED_PLAYBOOK="${PLAYBOOKS[$INDEX]}"
SELECTED_DIR="$(dirname "$SELECTED_PLAYBOOK")"

if [[ -x "$SELECTED_DIR/run.sh" ]]; then
  echo "Running $SELECTED_DIR/run.sh ..."
  exec "$SELECTED_DIR/run.sh"
fi

if [[ ! -f "$INVENTORY_FILE" ]]; then
  echo "Inventory file not found at $INVENTORY_FILE"
  exit 1
fi

read -rp "Use privilege escalation (-K)? [y/N]: " USE_K
KFLAG=""
if [[ "$USE_K" =~ ^[Yy]$ ]]; then
  KFLAG="-K"
fi

set -x
exec ansible-playbook "$SELECTED_PLAYBOOK" -i "$INVENTORY_FILE" $KFLAG
