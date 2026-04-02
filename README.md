# Macro Tool Pro v2.0

Uma poderosa ferramenta de automação e macro de alto desempenho para Windows, desenvolvida em AutoHotkey v2, focada em stealth, performance e modularidade.

## 🚀 Visão Geral

O Macro Tool Pro foi projetado para jogadores e entusiastas de automação que exigem o máximo de performance com o menor risco de detecção. Diferente de ferramentas convencionais, ele utiliza drivers de nível de kernel (Ring 0) para emular hardware real, tornando suas ações indistinguíveis de um usuário humano para a maioria dos sistemas anti-cheat (ex: GameGuard, Gepard).

## 🏗️ Arquitetura do Sistema

O projeto foi totalmente refatorado na v2.0 para seguir princípios de design modular e desacoplamento.

### 1. Núcleo de Estado (`src/state/`)
*   **AppState**: Fonte única de verdade. Contém todo o estado da aplicação (configurações, macros ativos, referências de UI).
*   **EventBus**: Sistema de Mensageria (Pub/Sub) que permite que componentes se comuniquem sem dependências circulares.

### 2. Gestão de Configuração (`src/config/`)
*   **ConfigManager**: Gerencia a persistência no `config.ini`. Suporta carregamento assíncrono e salvamento automático.
*   **ConfigSchema**: Sistema de versionamento de configuração que permite migrações automáticas entre versões do app.

### 3. Motores de Automação (`src/motors/`)
Motores especializados e independentes que executam a lógica de negócio:
*   **SpammerMotor**: Repetição ultra-rápida de teclas com suporte a cliques de mouse sincronizados.
*   **VisionMotor**: Monitoramento de tela em tempo real para auto-potion e reações baseadas em pixels.
*   **BuffMotor**: Gestão de buffs temporizados com suporte a efeitos sonoros e ícones.
*   **SequenceMotor**: Execução de macros complexos e sequenciais.

### 4. Camada de Input (`src/input/`)
*   **AHIAdapter**: Wrapper para a biblioteca `AutoHotInterception`. Realiza a ponte com o driver `.sys` para emular sinais elétricos USB.
*   **InputRouter**: Decide dinamicamente qual método de envio usar (AHI vs SendInput) baseado no alvo e contexto.

### 5. Interface do Usuário (`src/ui/`)
*   Interface moderna construída nativamente com a `Gui()` do AHK v2.
*   Design System baseado em Dark Mode Premium (definido em `constants.ahk`).
*   Componentização de abas, diálogos e controles customizados.

## 🛠️ Tecnologias Utilizadas

*   **Linguagem**: AutoHotkey v2.0+
*   **Driver I/O**: Interception (via AutoHotInterception)
*   **UI**: Win32 Native (User32.dll)
*   **Config**: INI Standard com Schema Versioning

## 📖 Como Usar

1. Certifique-se de que o driver **Interception** está instalado em seu sistema.
2. Execute o `main.ahk` como Administrador.
3. Configure suas teclas de spam e delays na interface principal.
4. Use a tecla de atalho global (padrão `F12`) para ligar/desligar o motor principal.

## 🛡️ Segurança e Stealth

*   **Zero Injeção**: Não lê nem escreve na memória de outros processos.
*   **Hardware Spoofing**: Os comandos são enviados na camada de driver, ignorando flags de "input simulado" do Windows.
*   **Assincronicidade**: O input é disparado apenas quando a tecla física é pressionada, mantendo o comportamento natural do sistema.

---
*Desenvolvido por Antigravity & Macro Tool Community.*
