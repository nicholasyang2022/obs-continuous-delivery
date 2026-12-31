#!/bin/bash

OSCRC_FILE=${OSCRC_FILE:-/root/.config/osc/oscrc}
SSH_KEY_FILE=${SSH_KEY_FILE:-/root/.ssh/obs_key}

function cleanup_creds {
  rm -f "$OSCRC_FILE" "$SSH_KEY_FILE" "${SSH_KEY_FILE}.pub"
}

function check_user {
  if [ -z "$OBS_USER" ] || [ -z "$OBS_SSH_KEY" ]; then
    echo "OBS_USER or OBS_SSH_KEY not set..."
    return 1
  fi

  local ssh_dir
  ssh_dir=$(dirname "$SSH_KEY_FILE")
  mkdir -p "$ssh_dir"
  chmod 0700 "$ssh_dir"

  printf '%s\n' "$OBS_SSH_KEY" > "$SSH_KEY_FILE"
  unset OBS_SSH_KEY
  chmod 0600 "$SSH_KEY_FILE"

  if ! ssh-keygen -y -P "" -f "$SSH_KEY_FILE" > "${SSH_KEY_FILE}.pub" 2>/dev/null; then
    echo "Failed to derive public key from OBS_SSH_KEY (must be a valid unencrypted private key)."
    rm -f "$SSH_KEY_FILE" "${SSH_KEY_FILE}.pub"
    return 1
  fi
  chmod 0644 "${SSH_KEY_FILE}.pub"

  sed -i "s|# user =|user = $OBS_USER|g" "$OSCRC_FILE"
  sed -i "s|# pass =|pass =|g" "$OSCRC_FILE"
  sed -i "s|# sshkey =|sshkey = ${SSH_KEY_FILE}.pub|g" "$OSCRC_FILE"
  return 0
}

function check_params {
  if [ -z $OBS_PROJECT -o -z $PACKAGE_NAME ]; then
    echo "OBS_PROJECT or PACKAGE_NAME not set..."
    return 1
  else
    return 0
  fi
}
