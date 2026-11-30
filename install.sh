#!/bin/sh
set -e
set -u

DOTFILES="$HOME/.dotfiles"
PACKAGES="git gh zsh curl fastfetch btop ffmpeg fzf neovim ripgrep"
LAZYGIT_FAILED=""

# Detect package manager and install
if command -v dnf >/dev/null 2>&1; then
  sudo dnf install -y $PACKAGES fd-find
  if ! { sudo dnf copr enable -y dejan/lazygit && sudo dnf install -y lazygit; }; then
    LAZYGIT_FAILED=1
  fi
elif command -v apt >/dev/null 2>&1; then
  sudo apt update
  sudo apt install -y $PACKAGES fd-find
  sudo apt install -y lazygit || LAZYGIT_FAILED=1
else
  echo "Unsupported package manager. Install manually: $PACKAGES fd lazygit"
  exit 1
fi

# Install oh-my-zsh if not already installed
if [ ! -d ~/.oh-my-zsh ]; then
  sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
fi

# Install mise
if ! command -v mise >/dev/null 2>&1; then
  curl https://mise.run | sh
fi
MISE="$(command -v mise || echo "$HOME/.local/bin/mise")"

# Node.js (copilot.lua) and Go (Mason builds gopls & co. with it) for nvim
for tool in node go; do
  if ! command -v "$tool" >/dev/null 2>&1; then
    "$MISE" use -g "$tool@latest"
  fi
done

# Clone or update dotfiles
if [ -d "$DOTFILES/.git" ]; then
  git -C "$DOTFILES" pull --rebase --autostash
else
  git clone https://github.com/solumath/.dotfiles.git "$DOTFILES"
fi
git -C "$DOTFILES" submodule update --init --recursive

# link <src> <dst>: symlink, replacing any existing file/dir
link() {
  mkdir -p "$(dirname "$2")"
  rm -rf "$2"
  ln -s "$1" "$2"
}

link "$DOTFILES/fonts/MesloNerdFont" ~/.local/share/fonts/MesloNerdFont
fc-cache -f ~/.local/share/fonts

link "$DOTFILES/lazygit/config.yml" ~/.config/lazygit/config.yml
link "$DOTFILES/git/.gitconfig" ~/.gitconfig
link "$DOTFILES/git/.gitignore_global" ~/.gitignore_global
link "$DOTFILES/zsh/.zshrc" ~/.zshrc
link "$DOTFILES/zsh/.p10k.zsh" ~/.p10k.zsh
link "$DOTFILES/nvim" ~/.config/nvim

# Default git identity for this machine
if [ ! -f ~/.gitconfig_local ]; then
  printf "Git profile for this machine: (w)ork / (p)ersonal? "
  read -r choice
  case "$choice" in
  w | W) profile=dfajmon ;;
  p | P) profile=solumath ;;
  *) profile="" ;;
  esac
  if [ -n "$profile" ]; then
    printf '[include]\n\tpath = %s/git/.gitconfig_%s\n' "$DOTFILES" "$profile" >~/.gitconfig_local
  fi
fi

# Link konsole files individually, keep the rest of the dir (konsolestaterc, ...)
# *.in files are templates (@HOME@ -> $HOME), generated instead of linked
mkdir -p ~/.local/share/konsole
for f in "$DOTFILES"/konsole/*; do
  case "$f" in
  *.in) sed "s|@HOME@|$HOME|g" "$f" >~/.local/share/konsole/"$(basename "${f%.in}")" ;;
  *) link "$f" ~/.local/share/konsole/"$(basename "$f")" ;;
  esac
done

# Optionally allow SSH login with GitHub keys
printf "Add solumath/dfajmon GitHub keys to ~/.ssh/authorized_keys? (y/N) "
read -r choice
case "$choice" in
y | Y)
  mkdir -p ~/.ssh
  touch ~/.ssh/authorized_keys
  for user in solumath dfajmon; do
    curl -s "https://github.com/$user.keys" | while IFS= read -r key; do
      [ -n "$key" ] && { grep -qxF "$key" ~/.ssh/authorized_keys || echo "$key" >>~/.ssh/authorized_keys; }
    done
  done
  chmod 700 ~/.ssh
  chmod 600 ~/.ssh/authorized_keys
  ;;
esac

if [ -n "$LAZYGIT_FAILED" ]; then
  printf "\e[33mWarning: lazygit install failed. Install it manually.\e[0m\n"
fi

printf "Done! Run \e[32mexec zsh\e[0m to apply changes.\n"
