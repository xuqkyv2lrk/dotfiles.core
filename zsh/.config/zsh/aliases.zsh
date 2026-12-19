alias work="cd ${WORK}"
alias projects="cd ${WORK}/projects"
alias notes="cd ${NOTES}"
alias cdots="cd ${COREDOTS}"
alias didots="cd ${DIDOTS}"

alias zshconfig="${EDITOR} ${HOME}/.zshrc"
alias envconfig="${EDITOR} ${HOME}/.zshenv"
alias aliasconfig="${EDITOR} ${HOME}/.config/zsh/aliases.zsh"
alias helperconfig="${EDITOR} ${HOME}/.config/zsh/helpers.zsh"
alias keybindconfig="${EDITOR} ${HOME}/.config/zsh/keybinds.zsh"
alias functionconfig="${EDITOR} ${HOME}/.config/zsh/functions.zsh"

# ****
# tmux
# ****
alias tmain="~/.tmux/tmux-bootstrap.sh ethicz"

# ****
# bat
# ****
if command -v bat &> /dev/null; then
  alias cat="bat -pp"
  alias catt="bat"
fi

# ****
# glow
# ****
if command -v glow &> /dev/null; then
  alias glow='command glow --style "${HOME}/.config/glow/catppuccin-mocha.json"'
fi



# ****
# git
# ****
alias g="git"

# ****
# zoxide
# ****
alias j="z"
alias x="zi"

# ****
# kubernetes
# ****
alias k="kubectl"
compdef __start_kubectl k
alias kgn="kubectl get nodes -L karpenter.sh/nodepool,eks.amazonaws.com/nodegroup"

# ****
# gnome
# ****

# ****
# dotfiles git command
# ****
alias gdots="g --git-dir=${COREDOTS}/.git --work-tree=${COREDOTS}"
alias gconfig="g --git-dir=${DIDOTS}/.git --work-tree=${DIDOTS}"
# autostash: noctalia writes runtime state into .dotfiles.di
alias dpull='for r in ~/.dotfiles.{nix,core,di,bootstrap} ~/utility-scripts; do [[ -d "${r}/.git" ]] && { printf "\033[38;2;203;166;247m==>\033[0m %s\n" "${r:t}"; git -C "${r}" pull --rebase --autostash; }; done'

# ****
# sshfs
# ****
alias umountseedbox="fusermount3 -u \"\${HOME}/mnt/seedbox\""

# ****
# nixos
# ****
alias nrs="sudo nixos-rebuild switch --flake \"$HOME/.dotfiles.nix#$(hostname)\""
alias nrb="sudo nixos-rebuild boot --flake \"$HOME/.dotfiles.nix#$(hostname)\""
alias nru="sudo nix flake update --flake \"$HOME/.dotfiles.nix\" && sudo nixos-rebuild boot --flake \"$HOME/.dotfiles.nix#$(hostname)\" && git -C \"$HOME/.dotfiles.nix\" add flake.lock && git -C \"$HOME/.dotfiles.nix\" commit -m \"chore(nix): update flake inputs\" && git -C \"$HOME/.dotfiles.nix\" push"

# ****
# rune
# ****
alias recr="aws ecr get-login-password --region us-gov-east-1 --profile rune | docker login --username AWS --password-stdin 316045363320.dkr.ecr.us-gov-east-1.amazonaws.com"
