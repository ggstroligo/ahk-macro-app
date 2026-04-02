---
name: AHK v2 — Sintaxe proibida try/catch e if inline
description: Padrões de sintaxe que o parser do AHK v2 rejeita com "Unexpected }" ou "does not contain a recognized action"
type: feedback
---

## Regras descobertas em produção

### 1. `catch {}` vazio é inválido
`catch` precisa de ao menos uma instrução no corpo. Bloco vazio `{}` causa "does not contain a recognized action".

**Errado:**
```ahk
try { doSomething() } catch {}
try expr
catch {}
```

**Certo:**
```ahk
try doSomething()                     ; single-line try silencia a exceção
try { doSomething() } catch as _ { _ := 0 }   ; multi-line: corpo não-vazio
```

### 2. `if (...) try expr` inline é inválido
Combinar `if` e `try` na mesma linha sem `{}` no bloco do `if` quebra o parser — o `}` seguinte fica "inesperado".

**Errado:**
```ahk
if (cond) try expr
```

**Certo:**
```ahk
if (cond) {
    try expr
}
```

### 3. `} catch {` na mesma linha do fechamento do try é ambíguo
Sempre separar em linhas distintas ou usar `catch as _ { _ := 0 }`.

**Why:** AHK v2.0 tem um parser estrito — blocos catch precisam de corpo não-vazio e o `if` inline com `try` cria ambiguidade de associação que o parser não resolve.

**How to apply:** Ao escrever qualquer `try`/`catch` em AHK v2: (a) nunca deixar catch vazio, (b) nunca combinar `if (cond) try` sem `{}`, (c) preferir single-line `try expr` para suprimir exceções simples.
