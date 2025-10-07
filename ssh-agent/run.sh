#!/bin/env bash

cd "$(dirname "$0")" || exit 1

### prompt target user

read -rp "Target user [$USER]: " input_user
if [ -n "$input_user" ]; then
  USER="$input_user"
fi

ansible-playbook ./playbook.yml -i ../inventory.ini -K -e "target_user=$USER"