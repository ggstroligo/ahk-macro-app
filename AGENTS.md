# Macro Tool Pro – Especificação do Sistema (v2.0 Refatorada)

**IMPRESCINDÍVEL**: O projeto opera exclusivamente sob a **API v2 do AutoHotkey**.

## 1. Visão Geral e Propósito
O **Macro Tool Pro** é um ecossistema de automação nativo para Windows. Seu propósito é emular a repetição de entradas (teclas e cliques) de maneira **passiva**, interceptando a intenção física do usuário (segurar a tecla) e disparando virtuais I/O em alta performance.

A v2.0 marca a transição de um script monolítico para uma arquitetura modular moderna, projetada para escalabilidade, multiclients e bypass de proteções nível kernel.

---

## 2. Decisões Arquiteturais e Pilares Técnicos

### A. Zero Injeção de Memória
A ferramenta segue uma política estrita de "Blackbox": **não realiza** `ReadProcessMemory` nem `WriteProcessMemory`. Toda a automação ocorre via fluxo de mensagens nativas ou sinalização de driver, tornando-a invisível para heurísticas de alteração de estado.

### B. Hardware Spoofing (AHI & Driver Ring-0)
Para contornar anti-cheats agressivos (GameGuard, nProtect), o motor utiliza o **AutoHotInterception (AHI)** acoplado ao driver `Interception.sys`.
- **Funcionamento**: O script comunica-se com o driver na fundação do sistema, emulando sinais elétricos USB reais.
- **Resultado**: O input é carimbado como "Hardware Legítimo", ignorando a flag `LLKHF_INJECTED`.
- **Limitação Crítica**: Devido à emulação de hardware físico, o envio via AHI opera **apenas na janela com foco**.

### C. Gestão de Estado Centralizada (AppState)
Abandono de variáveis globais dispersas. O `AppState` (static class) é a única fonte de verdade.
- **Fluxo**: Motores e UI leem/escrevem exclusivamente via `AppState`.
- **EventBus**: Desacoplamento total via Pub/Sub. Se o motor muda de estado, a UI reage via evento, sem dependência direta.

### D. Motor de Assincronicidade (Event-Driven)
O sistema não utiliza loops infinitos globais ("polling"). Ele "sequestra" o canal de input via `Hotkey()` dinâmico apenas para as teclas ativas, disparando sub-rotinas locais (`While GetKeyState('P')`). Isso garante 0% de uso de CPU quando inativo.

---

## 3. Estrutura de Pastas e Componentes

```text
/src
  /bootstrap   - Sequência de boot, elevação de admin e init de módulos.
  /state       - AppState (Verdade Central) e EventBus (Mensageria).
  /config      - ConfigManager e ConfigSchema (Persistência versionada).
  /input       - AHIAdapter (Driver Ring-0) e InputRouter (Seleção de canal).
  /motors      - Motores de negócio (Spammer, Vision, Buff, Sequence).
  /ui          - Componentes visuais (MainWindow, Tabs, Dialogs).
/Lib           - Dependências externas (AutoHotInterception).
constants.ahk  - Design System (Cores/Fontes/Estilos).
main.ahk       - Ponto de entrada e orquestrador global.
```

---

## 4. Funcionalidades de Macro (Lógica Tri-State)

O componente de Spammer utiliza Checkboxes tri-state:
1.  **Off**: Macro desabilitado para aquela tecla.
2.  **Teclas (Quadrado)**: Envio apenas da tecla física (Spam de Skill).
3.  **Teclas + Mouse (Marcado)**: Envio da tecla + clique de mouse no local do cursor (Skill + Seleção de Alvo).

---

## 5. Vision System (Auto-Potion)
O `VisionMotor` monitora coordenadas de tela configuradas pelo usuário para HP/SP.
- **Calibração**: O usuário define pontos de leitura na UI.
- **Trigger**: Quando a cor/pixel no ponto desce abaixo do limiar (threshold), o motor injeta a tecla de cura via `InputRouter`.

---
*Este documento é a Referência de Verdade para o desenvolvimento. Qualquer alteração estrutural deve primeiro ser refletida aqui.*
