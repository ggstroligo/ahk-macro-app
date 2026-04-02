---
name: Macro Tool Pro — Contexto do Projeto
description: App de macro AHK para Ragnarok Online; MVP feito, replanejando arquitetura para v1 profissional + caminho para v2 comercial
type: project
---

App desktop Windows para macro/automação no jogo Ragnarok Online. Stack: AHK v2 + C# para utilitários pontuais (OCR via vision_helper.exe).

**Funcionalidades do MVP (v0):**
- Spammer de teclas com lógica tri-state (Off / Spam / Spam+Click)
- Buffs automáticos com timer
- Gear Switch (hold-to-macro)
- Sequências multi-janela
- Auto-potion via OCR (motor_visao + vision_helper.exe)
- Anti-cheat bypass via Driver Interception (AHI, Ring-0)

**Decisão arquitetural crítica:** Usar AutoHotInterception (AHI) para emular hardware físico, bypassando GameGuard/nProtect (flag LLKHF_INJECTED). Limitação: só funciona na janela ativa (não multibox com AHI).

**Estado atual:** MVP funcional mas código desorganizado — main.ahk com 1303 linhas misturando UI + handlers + orquestração. SpammerMotor com 5 responsabilidades.

**Por que replanejamento:** UI clunky, código não manutenível, preparar para distribuição comercial (v2).

**V2 Comercial:** Compilar com Ahk2Exe, licença por machine fingerprint, installer NSIS/InnoSetup, driver Interception assinado.

**How to apply:** Ao sugerir mudanças, sempre verificar se quebra o bypass AHI. Priorizar separação de responsabilidades. Config deve ser versionada (schema com migração).
