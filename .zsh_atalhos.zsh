typeset -g ATALHOS_FILE=${ATALHOS_FILE:-$HOME/.zsh_aliases}

typeset -ga _ATALHOS_TECLAS=(
  'Histórico|↑ / Ctrl+P|Lista de histórico: item anterior'
  'Histórico|↓ / Ctrl+N|Lista de histórico: item seguinte'
  'Histórico|Tab|Confirma o item escolhido na lista'
  'Histórico|Ctrl+R|Pesquisa difusa no histórico (fzf)'
  'Histórico|Alt+.|Insere o último argumento do comando anterior'
  'Sugestões|→ / Ctrl+E|Aceita a sugestão (sem sugestão: fim da linha)'
  'Sugestões|Alt+→ / Alt+F|Aceita só a próxima palavra (sem sugestão: avança palavra)'
  'Completion|Tab|Completa comandos, caminhos e opções'
  'Completion|Shift+Tab|Menu de completion: opção anterior'
  'Completion|Esc|Menu de completion: cancela'
  'Ficheiros|Ctrl+T|Escolhe ficheiros com pré-visualização (fzf)'
  'Ficheiros|**<Tab>|Completa caminhos com fzf (ex.: vim **<Tab>)'
  'Pastas|Alt+C|Escolhe uma pasta e entra nela (fzf)'
  'Pastas|z <nome>|Salta para a pasta mais usada (zoxide)'
  'Pastas|zi|Escolhe a pasta de forma interativa (zoxide)'
  'Edição|Ctrl+A|Vai para o início da linha'
  'Edição|Alt+← / Alt+B|Recua uma palavra'
  'Edição|Ctrl+W|Apaga a palavra anterior'
  'Edição|Ctrl+K|Apaga do cursor até ao fim'
  'Edição|Ctrl+U|Apaga a linha inteira'
  'Edição|Ctrl+X Ctrl+E|Edita o comando no editor ($EDITOR)'
)

_atalhos_linha() {
  print -rP -- "  %F{green}${(r:20:)${1//\%/%%}}%f ${2//\%/%%}"
}

_atalhos_secao() {
  print -rP -- $'\n'"%B%F{cyan}${1//\%/%%}%f%b"
}

_atalhos_ler() {
  reply=()
  [[ -s $ATALHOS_FILE ]] && reply=("${(@f)$(<$ATALHOS_FILE)}")
}

_atalhos_gravar() {
  local -a limpas
  local l anterior=''
  for l in "$@"; do
    [[ -z $l && -z $anterior ]] && continue
    limpas+=("$l")
    anterior=$l
  done
  (( ${#limpas} )) && [[ -z ${limpas[-1]} ]] && limpas[-1]=()
  print -rl -- "${limpas[@]}" > $ATALHOS_FILE
}

_atalhos_existe() {
  local -a reply
  _atalhos_ler
  (( ${reply[(I)alias ${(b)1}=*]} ))
}

help() {
  local filtro=${1:l} linha cat nome cmd ultima=''
  local -a registos

  print -rP -- '%B%F{yellow}TECLAS%f%b'
  for linha in $_ATALHOS_TECLAS; do
    local -a campos=("${(@s:|:)linha}")
    [[ -n $filtro && ${linha:l} != *$filtro* ]] && continue
    if [[ $campos[1] != $ultima ]]; then
      _atalhos_secao $campos[1]
      ultima=$campos[1]
    fi
    _atalhos_linha $campos[2] $campos[3]
  done

  print -rP -- $'\n''%B%F{yellow}ALIASES%f%b'
  if [[ -r $ATALHOS_FILE ]]; then
    while IFS= read -r linha; do
      [[ $linha =~ '^alias ([^=]+)=(.*)  # @(.+)$' ]] || continue
      nome=$match[1]; cmd=${(Q)match[2]}; cat=$match[3]
      [[ -n $filtro ]] && { local alvo="$cat $nome $cmd"; [[ ${alvo:l} != *$filtro* ]] && continue }
      registos+=("${cat}"$'\x1f'"${nome}"$'\x1f'"${cmd}")
    done < $ATALHOS_FILE
  fi

  ultima=''
  for linha in ${(o)registos}; do
    local -a campos=("${(@ps:\x1f:)linha}")
    if [[ $campos[1] != $ultima ]]; then
      _atalhos_secao $campos[1]
      ultima=$campos[1]
    fi
    _atalhos_linha $campos[2] $campos[3]
  done
  (( ${#registos} )) || print -P '  %F{8}(nenhum)%f'

  print -rP -- $'\n''%F{8}atalho-novo <nome> <comando> [categoria] · atalho-remover <nome> · help <filtro> · cmd-helper%f'
}

# Pesquisa difusa nas teclas e aliases. Um alias escolhido fica na linha de
# comandos (não é executado); uma tecla mostra apenas a descrição.
cmd-helper() {
  local linha escolha tab=$'\t'
  local -a campos itens reply

  _atalhos_ler
  for linha in $reply; do
    [[ $linha =~ '^alias ([^=]+)=(.*)  # @(.+)$' ]] || continue
    itens+=("alias${tab}${match[1]}${tab}${(r:20:)match[1]} ${(Q)match[2]}  [${match[3]}]")
  done
  for linha in $_ATALHOS_TECLAS; do
    campos=("${(@s:|:)linha}")
    itens+=("tecla${tab}${campos[2]}${tab}${(r:20:)campos[2]} ${campos[3]}  [${campos[1]}]")
  done

  escolha=$(print -rl -- "${itens[@]}" |
    fzf --delimiter="$tab" --with-nth=3 --query="$*" --prompt='atalho> ') || return 0
  campos=("${(@ps:\t:)escolha}")
  if [[ $campos[1] == alias ]]; then
    print -z -- $campos[2]
  else
    print -r -- $campos[3]
  fi
}

atalho-novo() {
  if (( $# < 2 )); then
    print -u2 'Uso: atalho-novo <nome> <comando> [categoria]'
    return 1
  fi
  local nome=$1 cmd=$2 cat=${3:-Outros} resp
  if [[ ! $nome =~ '^[A-Za-z0-9_.-]+$' ]]; then
    print -u2 "Nome inválido: '$nome' (usa letras, números, _ . -)"
    return 1
  fi
  if _atalhos_existe $nome; then
    print -u2 "Já existe o atalho '$nome'. Usa atalho-remover $nome primeiro."
    return 1
  fi
  if (( $+commands[$nome] || $+functions[$nome] || $+builtins[$nome] || $+aliases[$nome] )); then
    read -q "resp?'$nome' já é um comando ou alias. Criar o atalho na mesma? [s/N] " || { print; return 1 }
    print
  fi

  local -a reply
  _atalhos_ler
  local nova="alias ${nome}=${(qq)cmd}  # @${cat}"
  local marca="  # @${cat}"
  local i=${reply[(I)*${(b)marca}]}
  if (( i )); then
    reply[i+1,i]=("$nova")
  else
    reply+=('' "$nova")
  fi
  _atalhos_gravar "${reply[@]}"

  alias -- "$nome=$cmd"
  print -P "%F{green}✔%f $nome → $cmd  %F{8}[$cat]%f"
}

atalho-remover() {
  if (( $# != 1 )); then
    print -u2 'Uso: atalho-remover <nome>'
    return 1
  fi
  local nome=$1
  if [[ ! $nome =~ '^[A-Za-z0-9_.-]+$' ]] || ! _atalhos_existe $nome; then
    print -u2 "Atalho '$nome' não encontrado em $ATALHOS_FILE"
    return 1
  fi
  local -a reply
  _atalhos_ler
  _atalhos_gravar "${(@)reply:#alias ${(b)nome}=*}"
  unalias -- "$nome" 2>/dev/null
  print -P "%F{green}✔%f atalho '$nome' removido"
}
