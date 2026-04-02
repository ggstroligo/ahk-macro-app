# CLAUDE.md — Macro Tool Pro

## Memória
[MEMORY.md](MEMORY.md)
## Instruções de retroalimentação
Sempre que passar por algum problema que possa ocorrer novamente, por exemplo, correção de sintaxe, alguma má prática identificada etc, SEMPRE criar um arquivo dentro de .claude/memories/*.md documentando, e depois adicionar ao indice @MEMORY.md com uma breve descrição.

## Regras obrigatórias para geração de código AHK v2

1. **`catch` nunca pode ter corpo vazio.** Use `try expr` (single-line) para suprimir exceções simples, ou `catch as _ { _ := 0 }` para blocos multi-linha.
2. **`#Include` é relativo ao arquivo que o declara**, não ao diretório de trabalho.
3. O projeto usa **AutoHotkey v2.0** (`#Requires AutoHotkey v2.0` obrigatório em todos os arquivos).
4. Nunca usar variáveis globais fora de `AppState`. Declarar `global` apenas no topo de funções legadas que ainda não foram migradas.
