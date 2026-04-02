# Macro Tool Pro — Tasks & Progresso

> **Para agentes / novas sessões:** Leia este arquivo primeiro. Ele é a fonte de verdade do progresso de implementação.
> Antes de qualquer ação, leia os documentos de contexto listados abaixo.

---

## Documentos de Contexto

| Arquivo | Conteúdo |
|---------|----------|
| [AGENTS.md](AGENTS.md) | Spec técnica do sistema — pilares arquiteturais, decisões de design, estrutura de pastas |
| [docs/v1/REQUISITOS.md](docs/v1/REQUISITOS.md) | 31 requisitos funcionais (RF-01→RF-09) + 26 não-funcionais (RNF-01→RNF-07) + casos de uso |
| [docs/v1/ARQUITETURA_V1.md](docs/v1/ARQUITETURA_V1.md) | Estrutura de diretórios-alvo, specs de cada módulo, análise multi-threading, daemon IPC |
| [docs/v1/ARQ_VIABILIDADE_AHK2.md](docs/v1/ARQ_VIABILIDADE_AHK2.md) | Análise de viabilidade técnica no AHK v2 (9 mudanças A-I, 8 limitações L1-L8) |
| [docs/v0/PRD_REVISAO_INTERFACE.md](docs/v0/PRD_REVISAO_INTERFACE.md) | PRD original do MVP — contexto histórico da v0 |

---

## Estado Atual da Codebase

```
main.ahk          — Entry point (97 linhas). Inclui todos os módulos.
_legacy_gui.ahk   — GUI completa legada (~1200 linhas). Temporária — será decomposta nos Sprints 4-8.
motor_spammer.ahk — Facade slim (146 linhas). Delega para sub-motores.
constants.ahk     — Design system: cores, fontes.
utils.ahk         — Helpers: StrJoin, FormatScriptPreview, SetDarkWindowFrame, etc.
config.ini        — Persistência (schema v2, IniRead/IniWrite nativo).

src/
  state/
    AppState.ahk        — Singleton de estado (substitui ~20 globals legadas)
    EventBus.ahk        — Pub/Sub para desacoplamento motor↔UI
  config/
    ConfigManager.ahk   — Load/Save com schema versionado
    ConfigSchema.ahk    — Migrações (v1→v2: AutoclickHK→VisionHK)
  bootstrap/
    AppBootstrap.ahk    — Sequência de boot (não ativo ainda — Sprint 4)
  input/
    AHIAdapter.ahk      — Encapsula AutoHotInterception (Ring-0 driver)
    InputRouter.ahk     — Roteamento centralizado de keystrokes (AHI/ScanCode/Standard/etc.)
  motors/
    BuffMotor.ahk       — Timers de buffs/consumíveis
    GearMotor.ahk       — Hold-to-trigger gear switch
    SequenceMotor.ahk   — Sequências coordenadas (W/K/S/V)
    VisionMotor.ahk     — Auto-potion via daemon WM_COPYDATA
```

---

## Sprints

### ✅ Sprint 1 — Infraestrutura (CONCLUÍDO)
**Objetivo:** Criar camada de estado/config e decompor o main.ahk monolítico.

- [x] `AppState.ahk` — substitui ~20 variáveis globais
- [x] `EventBus.ahk` — pub/sub para desacoplamento
- [x] `ConfigManager.ahk` — Load/Save com schema versionado
- [x] `ConfigSchema.ahk` — migração v1→v2 (AutoclickHK → VisionHK)
- [x] `AppBootstrap.ahk` — sequência de boot orquestrada
- [x] `main.ahk` reescrito para ~97 linhas (entry point puro)
- [x] `_legacy_gui.ahk` extraído do monólito (compatibilidade mantida)
- [x] `constants.ahk` canonizado como fonte de cores/fontes
- [x] Remover arquivos incompatíveis da raiz (`handlers.ahk`, `persistence.ahk`, `ui_tabs.ahk`, `ui_dialogs.ahk`)

---

### ✅ Sprint 2 — Extração de Motores (CONCLUÍDO)
**Objetivo:** Decompor SpammerMotor (655 linhas) em motores especializados.

- [x] `AHIAdapter.ahk` — encapsula AutoHotInterception, detecta device IDs
- [x] `InputRouter.ahk` — roteamento centralizado (AHI/ScanCode/Standard/SendPlay/PostMessage)
- [x] `BuffMotor.ahk` — timers de buffs, SFX, ações compostas
- [x] `GearMotor.ahk` — hold-to-trigger com hotkeys dinâmicos
- [x] `SequenceMotor.ahk` — parser + executor de scripts W/K/S/V
- [x] `motor_spammer.ahk` reescrito como facade (655 → 146 linhas)
- [x] API pública mantida (zero mudanças em `_legacy_gui.ahk`)

---

### ✅ Sprint 3 — VisionMotor Daemon (CONCLUÍDO)
**Objetivo:** Eliminar RunWait bloqueante (150ms/tick) com daemon IPC.

- [x] `vision_helper.cs` — adicionado modo `--daemon-ipc <hwnd> <coords> [interval]`
  - Loop infinito com Thread.Sleep(intervalMs)
  - Envia `"hp=NN;sp=NN"` via `SendMessage(WM_COPYDATA)` com magic `0x4D54`
- [x] `VisionMotor.ahk` — substitui `motor_visao.ahk`
  - `Init()`: registra `OnMessage(0x004A)` para receber do daemon
  - `StartDaemon()` / `StopDaemon()`: gerencia ciclo de vida do processo
  - `CheckCascata()`: inicia daemon apenas quando `IsActive && SpammerMotor.IsActive`
  - `_EvaluateThresholds()`: usa `InputRouter.Send()` (não SpammerMotor diretamente)
  - Calibração mantida (AutoMap, OnCalibClick, SaveCalibration)
  - TestOCR ainda usa single-shot `--read-at` (funciona com exe atual)
- [x] `motor_visao.ahk` removido; todas referências migradas para `VisionMotor`
- [x] **Pendente**: recompilar `vision_helper.exe` para ativar daemon mode

> ⚠️ **Atenção**: Até `vision_helper.exe` ser recompilado, o auto-pot não funciona em modo ativo. A calibração (TestOCR) continua funcionando com o exe atual.

---

### 🔲 Sprint 4 — MainWindow + SpammerTab (PENDENTE)
**Objetivo:** Decompor `_legacy_gui.ahk` — janela principal e aba do spammer.

- [ ] `src/ui/MainWindow.ahk` — janela, sidebar, tab container, BtnMaster, boot sequence
- [ ] `src/ui/tabs/SpammerTab.ahk` — grid QWERTY, custom keys container, delay edit
- [ ] `src/ui/dialogs/RebindDialog.ahk` — rebind de grid + StartCapture
- [ ] Ativar `AppBootstrap` como sequência oficial de boot (substituir boot legado em `main.ahk`)
- [ ] Conectar `AppState` às globals legadas ainda presentes em `main.ahk`

---

### 🔲 Sprint 5 — BuffsTab (PENDENTE)
**Objetivo:** Aba de buffs com autocomplete funcional.

- [ ] `src/ui/tabs/BuffsTab.ahk` — ListView de buffs, botões Add/Remove
- [ ] `src/ui/dialogs/AddBuffDialog.ahk` — ComboBox com autocomplete da SkillsDB
- [ ] Fix bug remoção de buff (RemoveBuff não remove do motor, só da UI)
- [ ] Sincronizar `LV_Buffs` com `AppState.Buffs` via EventBus

---

### 🔲 Sprint 6 — SequencesTab (PENDENTE)
**Objetivo:** Editor visual de sequências.

- [ ] `src/ui/tabs/SequencesTab.ahk` — ListView com checkbox de ativo/inativo
- [ ] `src/ui/dialogs/SequenceEditorDialog.ahk` — editor visual W/K/S com preview
- [ ] Botões: Add, Edit, Test, Remove com estado correto
- [ ] Sincronizar com `SequenceMotor` via API limpa

---

### 🔲 Sprint 7 — Tabs Restantes + Dialogs (PENDENTE)
**Objetivo:** Completar todas as abas.

- [ ] `src/ui/tabs/GearTab.ahk` — ListView gear macros + AddGearDialog
- [ ] `src/ui/tabs/WindowsTab.ahk` — ListBox available/selected + captura manual
- [ ] `src/ui/tabs/ConfigTab.ahk` — hotkeys globais + debug mode
- [ ] `src/ui/dialogs/AddGearDialog.ahk`

---

### 🔲 Sprint 8 — VisionPanel + StatusBar (PENDENTE)
**Objetivo:** Painel de visão com feedback visual e status bar.

- [ ] `src/ui/components/VisionPanel.ahk` — HP/SP com barras de progresso coloridas
- [ ] `src/ui/components/StatusBar.ahk` — indicador ON/OFF animado na sidebar
- [ ] Conectar `VisionMotor.LastHP` / `LastSP` à UI via EventBus
- [ ] Remover `_legacy_gui.ahk` (arquivo temporário — não deve existir na v1 final)

---

### 🔲 Sprint 9 — Compilação v2 (FUTURO)
**Objetivo:** Preparar para distribuição comercial compilada.

- [ ] Recompilar `vision_helper.cs` com modo `--daemon-ipc` (necessário para Sprint 3)
- [ ] `LicenseManager.ahk` — fingerprint (ProductId + VolumeSerial + GUID)
- [ ] Adaptar `ConfigManager.GetPath()` para `%AppData%` quando compilado (`A_IsCompiled`)
- [ ] `AppBootstrap.ahk` — extension point para `LicenseManager.Validate()`
- [ ] Ahk2Exe — compilar `main.ahk` em `.exe` single-file com assets incluídos
- [ ] Installer (opcional) — NSIS ou similar

---

## Arquitetura-Alvo vs. Atual

| Componente | Status | Arquivo atual | Arquivo-alvo |
|------------|--------|--------------|--------------|
| Entry point | ✅ | `main.ahk` (97L) | `main.ahk` (~60L após Sprint 4) |
| Estado global | ✅ | `src/state/AppState.ahk` | idem |
| EventBus | ✅ | `src/state/EventBus.ahk` | idem |
| Config | ✅ | `src/config/ConfigManager.ahk` | idem |
| Boot sequence | 🔲 | boot legado em `main.ahk` | `AppBootstrap.ahk` (Sprint 4) |
| Key dispatch | ✅ | `src/input/InputRouter.ahk` | idem |
| AHI Ring-0 | ✅ | `src/input/AHIAdapter.ahk` | idem |
| Spammer | ✅ | `motor_spammer.ahk` (146L) | `src/motors/SpammerMotor.ahk` |
| Buffs | ✅ | `src/motors/BuffMotor.ahk` | idem |
| Gear | ✅ | `src/motors/GearMotor.ahk` | idem |
| Sequências | ✅ | `src/motors/SequenceMotor.ahk` | idem |
| Auto-pot | ✅* | `src/motors/VisionMotor.ahk` | idem (*exe pendente) |
| GUI completa | 🔲 | `_legacy_gui.ahk` (~1200L) | `src/ui/` (Sprints 4-8) |
| MainWindow | 🔲 | dentro de `_legacy_gui.ahk` | `src/ui/MainWindow.ahk` |
| SpammerTab | 🔲 | dentro de `_legacy_gui.ahk` | `src/ui/tabs/SpammerTab.ahk` |
| BuffsTab | 🔲 | dentro de `_legacy_gui.ahk` | `src/ui/tabs/BuffsTab.ahk` |
| SequencesTab | 🔲 | dentro de `_legacy_gui.ahk` | `src/ui/tabs/SequencesTab.ahk` |
| GearTab | 🔲 | dentro de `_legacy_gui.ahk` | `src/ui/tabs/GearTab.ahk` |
| WindowsTab | 🔲 | dentro de `_legacy_gui.ahk` | `src/ui/tabs/WindowsTab.ahk` |
| ConfigTab | 🔲 | dentro de `_legacy_gui.ahk` | `src/ui/tabs/ConfigTab.ahk` |
| VisionPanel | 🔲 | dentro de `_legacy_gui.ahk` | `src/ui/components/VisionPanel.ahk` |
| Licença | 🔲 | — | `src/license/LicenseManager.ahk` (v2) |
