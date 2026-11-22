#!/bin/bash

# Pre-creating paths since `nono` policy rules can't operate on things that don't exist yet
# Not doing this in Dockerfile during build or during post-create since:
# 1. `/tmp` gets wiped every time the container spins-down since `/tmp` on `debian:trixie`
#   is mounted as an in-memory, tmpfs
# 2. prefer to keep all the related "pre-created" stuff together
mkdir -p /home/$USER/.docker
# `gh` command sandbox write grants (see `command_policies` in `utils/claude-with-docker.jsonc`)
mkdir -p /home/$USER/.config/gh /home/$USER/.local/state/gh /home/$USER/.cache/gh
# `ssh` command sandbox read grant (only trusts hosts accepted here, outside the sandbox)
mkdir -p -m 700 /home/$USER/.ssh
touch /home/$USER/.ssh/known_hosts
mkdir -p "$NONO_SANDBOX_DIR"
mkdir -p "$NONO_SANDBOX_TMPDIR"

DEVCONTAINER_VOLUME_SUBDIR=devcontainer-volume
DEVCONTAINER_VOLUME_DIR=/home/${USER}/${DEVCONTAINER_VOLUME_SUBDIR}

# Point ~/.claude to the bind-mount if provided, otherwise to the volume
if [ -n "$CLAUDE_CONFIG_MOUNT_DIR" ]; then
    ln -sfn /home/${USER}/.claude-mount /home/${USER}/.claude
    echo -e "\e[96m~/.claude\e[0m" linked to "\e[94m~/.claude-mount\e[0m" "(host path: \e[93m${CLAUDE_CONFIG_MOUNT_DIR}\e[0m)"
else
    mkdir -p ${DEVCONTAINER_VOLUME_DIR}/.claude
    ln -sfn ${DEVCONTAINER_VOLUME_DIR}/.claude /home/${USER}/.claude
    echo -e "\e[96m~/.claude\e[0m" linked to "\e[94m~/${DEVCONTAINER_VOLUME_SUBDIR}/.claude\e[0m"
fi

HERDR_CONFIG_SUBDIR=.config/herdr
HERDR_CONFIG_DIR=/home/${USER}/${HERDR_CONFIG_SUBDIR}

# Point ~/.config/herdr/config.toml to the bind-mount if provided, otherwise to the volume
if [ -n "$HERDR_CONFIG_FILE_MOUNT_PATH" ]; then
    ln -sfn ${HERDR_CONFIG_DIR}/config.mount.toml ${HERDR_CONFIG_DIR}/config.toml
    echo -e "\e[96m~/${HERDR_CONFIG_SUBDIR}/config.toml\e[0m" linked to "\e[94m~/${HERDR_CONFIG_SUBDIR}/config.mount.toml\e[0m" "(host path: \e[93m${HERDR_CONFIG_FILE_MOUNT_PATH}\e[0m)"
else
    mkdir -p ${DEVCONTAINER_VOLUME_DIR}/herdr/
    touch ${DEVCONTAINER_VOLUME_DIR}/herdr/config.toml
    ln -sfn ${DEVCONTAINER_VOLUME_DIR}/herdr/config.toml ${HERDR_CONFIG_DIR}/config.toml
    echo -e "\e[96m~/${HERDR_CONFIG_SUBDIR}/config.toml\e[0m" linked to "\e[94m~/${DEVCONTAINER_VOLUME_SUBDIR}/herdr/config.toml\e[0m"
fi
