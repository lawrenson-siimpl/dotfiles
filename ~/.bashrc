#!/usr/bin/env bash
# ~/bashrc

# Environment.
# ---------------------
export SHELL=/usr/bin/bash
export TERM=xterm
export TERMINFO=/usr/share/terminfo
export EDITOR=vim
export TZ="America/New_York"

export HOMEBREW_NO_ENV_HINTS=1
export HOMEBREW_NO_AUTO_UPDATE=1

# Paths.
# ---------------------
eval "$(/opt/homebrew/bin/brew shellenv)"

# Autocompletion.
# ---------------------
if [[ -f /usr/share/bash-completion/bash_completion ]]; then
  source /usr/share/bash-completion/bash_completion
fi

[[ -r "$(brew --prefix)/etc/profile.d/bash_completion.sh" ]] && . "$(brew --prefix)/etc/profile.d/bash_completion.sh"
if [[ -f "$(brew --prefix git)/etc/bash_completion.d/git-prompt.sh" ]]; then
  source $(brew --prefix)/etc/bash_completion.d/git-prompt.sh
fi
if [[ -x "$(command -v dhi)" ]]; then
    source <(dhi completion bash)
fi
if [[ -x "$(command -v kubectl)" ]]; then
  source <(kubectl completion bash)
fi
if [[ -x "$(command -v terraform)" ]]; then
  complete -C /usr/bin/terraform terraform
fi

# Prompt.
# ---------------------
PS1='\[\e[0;37m\]\t \[\e]m\]${debian_chroot:+($debian_chroot)}\[\033[01;36m\]\u\[\033[00m\]:\[\033[01;34m\]\W\[\033[00m\]$(__git_ps1)\$ '

# Alias.
# ---------------------
alias develop="./develop.sh 2>&1 | tee build.log"
alias vim="nvim"
alias grep="grep --color=auto "
alias watch="watch "
alias modrc="vim $HOME/.bashrc"
alias zource="source $HOME/.bashrc"
alias ls="ls --color=auto"
alias ll="ls -lh"
alias la="ls -lah"
alias l1="ls -1"
alias tf="terraform"
alias myip="ifconfig ens192 | grep inet | awk '{\$1=\$1;print}'"

alias gs="git status && git diff --shortstat"
alias gsu="git status --untracked"
alias gl="git log"
alias gln="git log --numstat"
alias glo="git log --oneline"
alias gb="git branch -vv"
alias gds="git diff --staged"
alias gd="git diff"
alias ga="git add -u"
alias gaa="git add -A"
alias gf="git fetch"
alias gsl="git status | grep modified | cut -d: -f2 | tr -d ' '" # git status list
alias gm="git log -1 --pretty=%B" # latest commit msg
alias gca="git commit --amend"
alias gpf="git push --force-with-lease"
alias gpo="git pull origin main"

alias pca="pre-commit run --all-files" # run pre-commit hooks on all files without committing

alias kapi="kubectl api-resources"
alias kga="kubectl get all"
alias kgaa="kubectl get all --all-namespaces"
alias kgp="kubectl get pods"
alias kgd="kubectl get deployments"
alias kgds="kubectl get daemonsets"
alias kgs="kubectl get services"
alias kgsc="kubectl get secrets"
alias kgc="kubectl get configmaps"
alias kgn="kubectl get namespaces"
alias kge="kubectl get events --sort-by=.metadata.creationTimestamp"

# Utils.
# ---------------------

function age()
{
  local ctime
  if ctime=$(stat -c %Y -- "$1")
  then
    echo $(( $(date +%s) - $ctime ))
  else
    return $?
  fi
}

function hosts() {
  local list=$(cat ~/.ssh/config \
  | grep ^Host \
  | awk '{print $2}' \
  | grep -v '*' \
  | sort)
  echo "${list}"
  echo "($(echo $list | tr ' ' '\n' | wc -l) entries)"
}

function hgrep() {
  history | grep "$@"
}

function vaml() {
  vim -R -c 'set syntax=yaml' -;
}

# Git Flow.
# ---------------------
function squash() {
  # if not operating in git repo, exit
  usage="Usage: squash [branch] [target:origin/main]"
  if [[ "$(git rev-parse --is-inside-work-tree)" = "false" ]]; then
    echo ${usage}
    return 1
  fi
  # parse branch & target
  local branch
  local target
  branch="$1"
  target="${2:-origin/main}"
  echo "Branch: ${branch}"
  echo "Target: ${target}"
  if [[ ${branch} == "" || ${target} == "" ]]; then
    echo ${usage}
    return 1
  fi
  # do merge
    cat << EOF
  git --no-pager log --oneline ${target}..${branch}
  git reset --soft $(git merge-base ${target} ${branch})
  git commit
  git push --force
EOF
}

function branch() {
  #git rev-parse --abbrev-ref HEAD
  git symbolic-ref --short HEAD
}

function merge(){
  find . -type f | xargs tail -n +1
}

# Cron executables.
# ---------------------
export PATH="$HOME/.cron:$PATH"

# Python/Pip workspace.
# ---------------------
export PYENV_ROOT="$HOME/.pyenv"
export PATH="$PYENV_ROOT/bin:$PATH"

if command -v pyenv 1>/dev/null 2>&1; then
  eval "$(pyenv init --path)"
fi

# Golang workspace.
# ---------------------
export GOBIN=$HOME/go/bin
export PATH=$PATH:$GOBIN

# Eternal bash history.
# ---------------------
# Undocumented feature which sets the size to "unlimited".
# http://stackoverflow.com/questions/9457233/unlimited-bash-history
export HISTFILESIZE=
export HISTSIZE=
export HISTTIMEFORMAT="[%F %T] "
# Change the file location because certain bash sessions truncate .bash_history file upon close.
# http://superuser.com/questions/575479/bash-history-truncated-to-500-lines-on-each-login
export HISTFILE=~/.bash_eternal_history
# Force prompt to write history after every command.
# http://superuser.com/questions/20900/bash-history-loss
PROMPT_COMMAND="history -a; $PROMPT_COMMAND"
