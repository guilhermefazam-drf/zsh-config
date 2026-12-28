#!/bin/zsh
# Aplica esta configuração na tua home.
#   source install.sh   instala e reinicia o zsh
#   ./install.sh        só instala (depois corre: exec zsh)
# Pode ser corrido várias vezes. Não instala dependências (ver README).

_zsh_config_install() {
  emulate -L zsh
  local repo=$1 brew_prefix=${HOMEBREW_PREFIX:-/opt/homebrew} dep file
  local -a faltam

  [[ -r $HOME/.oh-my-zsh/oh-my-zsh.sh ]] || faltam+=('Oh My Zsh')
  for dep in fnm fzf fd bat zoxide; do
    (( $+commands[$dep] )) || faltam+=($dep)
  done
  for dep in zsh-autosuggestions zsh-syntax-highlighting; do
    [[ -r $brew_prefix/share/$dep/$dep.zsh ]] || faltam+=($dep)
  done
  if (( $+commands[fzf] )) && ! fzf --zsh &>/dev/null; then
    faltam+=('fzf 0.48 ou superior')
  fi
  if (( ${#faltam} )); then
    print -u2 "Faltam dependências: ${(j:, :)faltam}"
    print -u2 'Instala-as (ver README) e volta a correr o script.'
    return 1
  fi

  local destino=$HOME/.zshrc
  if [[ ${destino:A} != $repo/.zshrc ]]; then
    if [[ -e $destino || -L $destino ]]; then
      local copia=$destino.bak-$(date +%Y-%m-%d-%H%M%S)
      mv $destino $copia || return 1
      print "Cópia do .zshrc anterior: $copia"
    fi
    ln -s $repo/.zshrc $destino || return 1
    print "Ligado: $destino → $repo/.zshrc"
  fi

  # Ficheiros pessoais: copiados (sem link) e nunca substituídos
  for file in .zshrc.local .zsh_aliases; do
    [[ -e $HOME/$file ]] && continue
    cp $repo/$file $HOME/$file || return 1
    print "Criado: $HOME/$file"
  done
}

if _zsh_config_install ${${(%):-%x}:A:h}; then
  unfunction _zsh_config_install
  if [[ $ZSH_EVAL_CONTEXT == *file* ]]; then
    exec zsh -l
  fi
  print 'Instalado. Para aplicar neste terminal: exec zsh'
else
  unfunction _zsh_config_install
  return 1
fi
