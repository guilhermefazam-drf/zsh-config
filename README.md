# zsh-config

Configuração pessoal do zsh (macOS) em [.zshrc](.zshrc), assente em Oh My Zsh e em algumas ferramentas instaladas via Homebrew.

## O que faz

### Oh My Zsh
- Tema `amuse` e plugin `git` (ambos substituíveis no `~/.zshrc.local`), atualizações automáticas (`zstyle ':omz:update' mode auto`).
- Correção automática de comandos desligada; mostra pontos enquanto espera pelo autocomplete; `-` e `_` são equivalentes no autocomplete.
- Adiciona o `site-functions` do Homebrew ao `fpath` (usa `$HOMEBREW_PREFIX` ou, se não estiver definido, `/opt/homebrew`).

### PATH
- Acrescenta `~/.local/bin` ao início do `PATH`; o `PATH` e o `fpath` não têm entradas duplicadas.

### Histórico
- 100 000 entradas em `~/.zsh_history`, partilhado entre terminais abertos, com data/hora.
- Sem duplicados, ignora comandos começados por espaço, reduz espaços em branco e pede confirmação (`HIST_VERIFY`) ao expandir `!`.
- **Histórico enquanto escreves** (implementado de raiz, sem plugin): a partir de 2 caracteres mostra até 8 comandos anteriores que começam pelo que escreveste.
  - `↑` / `↓` (ou `Ctrl+P` / `Ctrl+N`) navegam na lista; `Tab` aceita a entrada escolhida.
  - Num comando com várias linhas, `↑` / `↓` movem o cursor entre linhas, como é habitual.
  - Fora da navegação, `Tab` faz o autocomplete normal (via fzf).

### Autocomplete
- Completa ignorando maiúsculas/minúsculas, em partes de nomes (separadas por `.`, `_`, `-`) e tolera 1 erro de escrita (`_approximate`).
- Resultados agrupados com títulos coloridos, pastas primeiro, menu navegável no `kill`.
- No menu: `Shift+Tab` recua, `Esc` cancela.

### Node.js (fnm)
- Inicializa o `fnm` e muda automaticamente de versão do Node ao entrar numa pasta com `.nvmrc`/`.node-version` (`--use-on-cd`).

### fzf
- `Ctrl+R` pesquisa no histórico, `Ctrl+T` escolhe ficheiros (com pré-visualização via `bat`), `Alt+C` entra numa pasta (com pré-visualização do conteúdo).
- Usa `fd` para listar ficheiros/pastas, incluindo ocultos e a seguir symlinks, excluindo `.git` e `node_modules`.
- Interface a 40 % da altura do terminal (60 % no `Ctrl+R`).

### zoxide
- `z <pasta>` salta para pastas visitadas com frequência; `zi` abre um seletor interativo.

### Atalhos de teclado
Definidos num único bloco, depois do fzf (que ocupa o `Tab`): os da lista de histórico, os do menu de autocomplete e `Alt+←` / `Alt+→` para recuar ou avançar uma palavra.

### Aliases e lista de atalhos
[.zsh_atalhos.zsh](.zsh_atalhos.zsh) define os comandos abaixo. Os aliases são de cada pessoa e ficam em `~/.zsh_aliases` (ou no caminho em `$ATALHOS_FILE`), um por linha, no formato `alias nome='comando'  # @Categoria`. O ficheiro é criado pelo primeiro `atalho-novo`.

| Comando | O que faz |
|---|---|
| `help [filtro]` | Lista as teclas e os aliases por categoria |
| `cmd-helper [pesquisa]` | Pesquisa nas teclas e aliases (fzf); `Enter` põe o alias na linha de comandos, sem o executar |
| `atalho-novo <nome> <comando> [categoria]` | Cria um alias (categoria por omissão: `Outros`) e ativa-o logo |
| `atalho-remover <nome>` | Remove um alias |

### Plugins carregados no fim
- **zsh-autosuggestions**: sugere a continuação a partir do histórico e do autocomplete (`→` aceita).
- **zsh-syntax-highlighting**: colore o comando enquanto escreves. Tem de ser o último `source` do ficheiro.

## Configurações pessoais
Nada pessoal deve ir para o repositório. Usa estes ficheiros na tua home (ambos opcionais):

| Ficheiro | Para quê |
|---|---|
| `~/.zshrc.local` | Editor, tema, plugins, `PATH` e variáveis de ambiente |
| `~/.zsh_aliases` | Aliases |

O `~/.zshrc.local` é carregado antes do Oh My Zsh. O `install.sh` cria os dois a partir dos modelos [.zshrc.local](.zshrc.local) e [.zsh_aliases](.zsh_aliases), sem substituir os que já tenhas. Exemplo de `~/.zshrc.local`:

```sh
export EDITOR='code --wait'
export VISUAL=$EDITOR
ZSH_THEME="robbyrussell"
```

## Dependências
Instala-as **antes** de correr o script:

1. [Homebrew](https://brew.sh/)
2. [Oh My Zsh](https://ohmyz.sh/#install)
3. Ferramentas:

```sh
brew install fnm fzf fd bat zoxide zsh-autosuggestions zsh-syntax-highlighting
```

| Ferramenta | Para quê |
|---|---|
| `fnm` | Versões do Node.js |
| `fzf` (0.48 ou superior) | Pesquisa difusa no histórico, ficheiros e pastas |
| `fd` | Listagem de ficheiros para o `fzf` |
| `bat` | Pré-visualização de ficheiros no `Ctrl+T` |
| `zoxide` | Comando `z` |
| `zsh-autosuggestions`, `zsh-syntax-highlighting` | Sugestões e cores enquanto escreves |

## Instalação
Clona o repositório para uma pasta onde vá ficar (o `~/.zshrc` passa a ser um link para lá) e, dentro dela, corre:

```sh
source install.sh
```

O script:
- verifica as dependências e para sem alterar nada se faltar alguma;
- guarda o `~/.zshrc` existente em `~/.zshrc.bak-<data>` e cria o link para o do repositório;
- cria o `~/.zshrc.local` e o `~/.zsh_aliases`, se não existirem;
- reinicia o zsh.

Usa `source` para o zsh ser reiniciado no próprio terminal. Com `./install.sh`, o script só instala, e depois corres `exec zsh`.
