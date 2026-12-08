#!/bin/bash

#
# Replace current settings with config from this repository.
# Attempts to keep backups of existing Vim config, etc..
# Step 1: Clone $GIT_URL into $HOME.
# Step 2: Run this script.
#

GIT_URL="https://github.com/ajfabbri/dotfiles.git"
DOT_INSTALL_DIR=dotfiles
NVIM_SITE="$HOME/.local/share/nvim/site"
NVIM_UNDO_DIR="$HOME/.vim/undodir"


die() {
    printf >&2 -- '%s\n' "$1"
    exit ${2:-1}
}

warn () {
    printf >&2 -- '%s\n' "$1"
}

info () {
     echo "==> $1"
}

do_link() {
	ln -s $(pwd)/${DOT_INSTALL_DIR}/$1 "$(pwd)/$1" || die "error linking $1"
}

install_python_tools() {
    command -v uv >/dev/null 2>&1 || die "Install uv first: https://docs.astral.sh/uv/getting-started/installation/"
    local tool
    for tool in ruff ty; do
        info "Installing Python editor tool: $tool"
        uv tool install "$tool" || die "Could not install $tool"
    done
    local tool_bin
    tool_bin=$(uv tool dir --bin) || die "Could not find uv's tool bin directory"
    info "Python editor tools installed in $tool_bin"
    info "Make sure that directory is on PATH, then restart Neovim."
    info "In a Python buffer, :LspInfo should show ruff and ty."
}

print_hints() {
    info "Finished install."
    info "Note:"
    echo "- Make sure you have a recent version of neovim."
    echo "- Install packages for fd-find ripgrep clangd clang"
    echo "- Python editing: run $HOME/$DOT_INSTALL_DIR/install.sh --python-tools (requires uv)"
    echo "- Place github MCP PAT in ~/.config/github_mcp_pat.txt"
    # if running on Mac print extra hints
    if [ "$(uname)" == "Darwin" ]; then
        echo "On mac, consider adding this to ~/.asdfrc:"
        echo "  java_macos_integration_enable=yes"
    fi
}

# This mode only installs tools; it does not back up or relink dotfiles.
if [ "$#" -gt 0 ]; then
    if [ "$#" -ne 1 ] || [ "$1" != "--python-tools" ]; then
        die "Usage: $0 [--python-tools]"
    fi
    install_python_tools
    exit 0
fi

pushd $HOME || die chdir

if [ ! -d "$DOT_INSTALL_DIR" ]
then
	echo "Missing dotfiles dir.  Try running this in $HOME"
	echo "  git clone $GIT_URL $DOT_INSTALL_DIR"
	echo "Exiting."
	exit
fi


# general config
ALL=".gitconfig .ideavimrc .tmux.conf .config/nvim .zshrc .bashrc .profile .editorconfig"
ALL+=" .wezterm.lua .config/opencode"

info "Backing up existing stuff to .dotfilesbackup"
rsync -abL $ALL .dotfilesbackup/ || info "Ignoring missing files; new install"
rm -r $ALL || info "Ignoring missing files; new install"

mv -f .vimrc .dotfilesbackup

info "Symlinking to new goodness in $DOT_INSTALL_DIR."
mkdir $HOME/.config || info "Ignoring existing .config dir"
mkdir $HOME/.config/opencode || info "Ignoring existing opencode dir"

for f in $ALL
do
    do_link $f
done


print_hints
popd
