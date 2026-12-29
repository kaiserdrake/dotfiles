#!/bin/bash

# neovim installation
# requires version >= 5.0

packageList=(
    universal-ctags
    clangd
    python3
    python3-virtualenv
    python3-pip
    ninja-build
)

pipModules=(
    compiledb
    pynvim
    python-lsp-server[all]
)

npmModules=(
    bash-language-server
    dockerfile-language-server-nodejs
    yarn
)

download()
{
    # Download neovim via appimage
    echo "Download neovim appimage..."
    mkdir -p ~/.bin
    rm -rf ~/.bin/nvim-linux-x86_64.appimage
    NVIM_URL=https://github.com/neovim/neovim/releases/download/stable/nvim-linux-x86_64.appimage
    wget $NVIM_URL -P ~/.bin --quiet
    chmod u+x ~/.bin/nvim-linux-x86_64.appimage
}

install()
{
    download
    for i in "${packageList[@]}"; do
        echo "Installing '$i'..."
        sudo apt-get install --yes $i > /dev/null
    done

    # Install python3 pip modules
    for i in "${pipModules[@]}"; do
        echo "Installing '$i'..."
        yes | pip3 install --break-system-packages $i 2> /dev/null
    done

    # install rust (needed to build blink.cmp's native fuzzy matcher; apt's
    # cargo is too old to read newer Cargo.lock formats)
    if ! command -v rustup > /dev/null 2>&1; then
        curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y
    fi
    export PATH="$HOME/.cargo/bin:$PATH"

    # install tree-sitter-cli (nvim-treesitter's `main` branch shells out to the
    # `tree-sitter` binary to compile parsers -- without it, `ensure_installed`
    # in treesitter.lua silently fails to install any parser, e.g. yaml/markdown,
    # which breaks CodeCompanion's markdown prompt library among other things)
    if ! command -v tree-sitter > /dev/null 2>&1; then
        cargo install tree-sitter-cli
    fi

    # install nodejs
    curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.39.1/install.sh | bash
    export NVM_DIR="$HOME/.nvm"
    [ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"  # This loads nvm
    [ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"  # This loads nvm bash_completion
    nvm install node
    nvm alias default node
    # install npm modules
    for i in "${npmModules[@]}"; do
        echo "Installing '$i'..."
        npm i -g $i 2> /dev/null
    done

    # install sumneko language server
    # (an existing checkout is updated: old ones fail to build with newer GCC)
    if [ -d ~/.lua/sumneko_lua/.git ]; then
        ( cd ~/.lua/sumneko_lua \
            && git pull --ff-only \
            && git submodule sync --recursive \
            && git submodule update --init --recursive; )
    else
        mkdir -p ~/.lua
        git clone https://github.com/LuaLS/lua-language-server ~/.lua/sumneko_lua --recursive
    fi
    pushd ~/.lua/sumneko_lua > /dev/null
    cd 3rd/luamake
    ./compile/install.sh
    cd ../..
    ./3rd/luamake/luamake rebuild
    popd > /dev/null

    # Install plugins
    rm -rf ~/.local/share/nvim
    ~/.bin/nvim-linux-x86_64.appimage
}

uninstall()
{
    if command -v rustup > /dev/null 2>&1; then
        rustup self uninstall -y
    fi
    for i in "${npmModules[@]}"; do
        echo "Removing '$i'..."
        npm uninstall -g $i > /dev/null
    done
    for i in "${pipModules[@]}"; do
        echo "Removing '$i'..."
        pip uninstall --yes $i > /dev/null
    done
    for i in "${packageList[@]}"; do
        echo "Removing '$i'..."
        sudo apt-get remove --yes $i > /dev/null
    done
}

if [ "$1" = "uninstall" ]; then
    uninstall
elif [ "$1" = "download" ]; then
    download
else
    install
fi
