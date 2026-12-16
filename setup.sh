#!/usr/bin/env bash
set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TARGET_DIR="${HOME}"

PACKAGES=("antigravity" "vim" "tmux" "nvim" "vscode")

echo "==> Setting up dotfiles from: ${DOTFILES_DIR}"
echo "==> Target directory: ${TARGET_DIR}"

# Ask separately before installing each missing application.
install_applications() {
    local to_install=()
    local app answer

    for app in vim tmux; do
        if command -v "${app}" >/dev/null 2>&1; then
            echo "==> ${app} is already installed; skipping."
            continue
        fi

        if [ ! -t 0 ]; then
            echo "==> No interactive terminal detected; skipping ${app} installation."
            continue
        fi

        read -r -p "Do you want to install ${app^}? (y/n) " answer
        case "${answer}" in
            [yY]|[yY][eE][sS])
                to_install+=("${app}")
                ;;
            *)
                echo "==> Skipping ${app}."
                ;;
        esac
    done

    if [ "${#to_install[@]}" -eq 0 ]; then
        echo "==> No applications selected for installation."
        return
    fi

    if ! command -v apt-get >/dev/null 2>&1; then
        echo "ERROR: apt-get was not found. This script expects Ubuntu." >&2
        return 1
    fi

    local sudo_cmd=()
    if [ "$EUID" -ne 0 ]; then
        if ! command -v sudo >/dev/null 2>&1; then
            echo "ERROR: sudo is required to install packages. Run as root or install sudo." >&2
            return 1
        fi
        sudo_cmd=("sudo")
    fi

    "${sudo_cmd[@]}" apt-get update
    "${sudo_cmd[@]}" apt-get install -y "${to_install[@]}"

    echo "==> Application installation completed."
}

install_applications

if command -v stow >/dev/null 2>&1; then
    echo "==> GNU Stow detected. Linking packages with stow..."
    for pkg in "${PACKAGES[@]}"; do
        if [ -d "${DOTFILES_DIR}/${pkg}" ]; then
            echo "    -> Stowing ${pkg}"
            stow -v -R -t "${TARGET_DIR}" -d "${DOTFILES_DIR}" "${pkg}"
        fi
    done
    echo "==> All packages stowed successfully!"
else
    echo "==> GNU Stow not found. Falling back to direct symlinks..."

    # Ensure parent directories exist
    mkdir -p "${TARGET_DIR}/.config/Code/User"
    mkdir -p "${TARGET_DIR}/.gemini/config"

    # Vim
    ln -sfn "${DOTFILES_DIR}/vim/.vimrc" "${TARGET_DIR}/.vimrc"
    echo "    -> Linked .vimrc"

    # Tmux
    ln -sfn "${DOTFILES_DIR}/tmux/.tmux.conf" "${TARGET_DIR}/.tmux.conf"
    echo "    -> Linked .tmux.conf"

    # Neovim
    ln -sfn "${DOTFILES_DIR}/nvim/.config/nvim" "${TARGET_DIR}/.config/nvim"
    echo "    -> Linked .config/nvim"

    # VS Code
    if [ -f "${DOTFILES_DIR}/vscode/.config/Code/User/settings.json" ]; then
        ln -sfn "${DOTFILES_DIR}/vscode/.config/Code/User/settings.json" "${TARGET_DIR}/.config/Code/User/settings.json"
        echo "    -> Linked VS Code settings.json"
    fi

    # Antigravity Skills
    ln -sfn "${DOTFILES_DIR}/antigravity/.gemini/config/skills" "${TARGET_DIR}/.gemini/config/skills"
    echo "    -> Linked Antigravity skills"

    echo "==> All symlinks created successfully!"
fi
