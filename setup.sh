#!/usr/bin/env bash
set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TARGET_DIR="${HOME}"

PACKAGES=("antigravity" "vim" "tmux" "nvim" "vscode")

echo "==> Setting up dotfiles from: ${DOTFILES_DIR}"
echo "==> Target directory: ${TARGET_DIR}"

# Install the applications whose configuration is managed by this repository.
install_applications() {
    local missing=()

    command -v vim >/dev/null 2>&1 || missing+=("vim")
    command -v tmux >/dev/null 2>&1 || missing+=("tmux")

    if [ "${#missing[@]}" -eq 0 ]; then
        echo "==> Vim and Tmux are already installed."
        return
    fi

    echo "==> Installing: ${missing[*]}"

    case "$(uname -s)" in
        Darwin)
            if ! command -v brew >/dev/null 2>&1; then
                echo "ERROR: Homebrew is required to install Vim and Tmux on macOS." >&2
                echo "Install Homebrew from https://brew.sh and run this script again." >&2
                exit 1
            fi
            brew install "${missing[@]}"
            ;;
        Linux)
            local package_manager=""
            for manager in apt-get dnf pacman zypper apk; do
                if command -v "$manager" >/dev/null 2>&1; then
                    package_manager="$manager"
                    break
                fi
            done

            if [ -z "$package_manager" ]; then
                echo "ERROR: Could not find a supported package manager (apt, dnf, pacman, zypper, apk)." >&2
                echo "Please install Vim and Tmux manually, then run this script again." >&2
                exit 1
            fi

            local sudo_cmd=()
            if [ "$EUID" -ne 0 ]; then
                if ! command -v sudo >/dev/null 2>&1; then
                    echo "ERROR: sudo is required to install packages. Run as root or install sudo." >&2
                    exit 1
                fi
                sudo_cmd=("sudo")
            fi

            case "$package_manager" in
                apt-get)
                    "${sudo_cmd[@]}" apt-get update
                    "${sudo_cmd[@]}" apt-get install -y "${missing[@]}"
                    ;;
                dnf)
                    "${sudo_cmd[@]}" dnf install -y "${missing[@]}"
                    ;;
                pacman)
                    "${sudo_cmd[@]}" pacman -Sy --needed --noconfirm "${missing[@]}"
                    ;;
                zypper)
                    "${sudo_cmd[@]}" zypper --non-interactive install "${missing[@]}"
                    ;;
                apk)
                    "${sudo_cmd[@]}" apk add "${missing[@]}"
                    ;;
            esac
            ;;
        *)
            echo "ERROR: Unsupported operating system: $(uname -s)" >&2
            exit 1
            ;;
    esac

    echo "==> Vim and Tmux installation completed."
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
