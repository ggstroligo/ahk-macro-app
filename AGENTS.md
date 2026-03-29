# Macro Tool Pro – Especificação do Sistema

IMPRESCINDÍVEL QUE USE A API V2 DO AHK

## 1. Visão Geral e Propósito
A ferramenta é um aplicativo Desktop nativo para Windows (Macro/Automação), inicialmente inspirado no funcionamento de clientes famosos como o *4RTools*, cujo objetivo inicial é criar **Spammers** customizáveis. Ela permite ao usuário emular nativamente no Sistema Operacional a repetição ininterrupta e passiva de teclas e/ou cliques do mouse.

Em vez de pressionar repetitivamente "1, 1, 1, F1, F2" com os próprios dedos exaustivamente e fadigando o hardware, o usuário poderá designar uma rotina de spam onde o sistema interceptará que ele está "segurando fisicamente" o F1 e disparará dezenas de virtuais teclas e comandos de cliques no mouse em alta performance na janela ativa do jogo/bloco de notas.

---

## 2. Decisões Importantes Levantadas em Itens (Aprendizados para o Futuro)

Ao longo do desenho da aplicação, acordamos em pontos cruciais que ditam o caminho de escalabilidade deste código.

- **Zero "Injeção" na Memória:**
  A política principal da ferramenta é enviar inputs seguros (Virtuais I/O) diretamente pelo subsistema de filas nativas de mensagens do Windows. A ferramenta *não realiza leituras (ReadProcessMemory) nem escritas (WriteProcessMemory)* nos executáveis e jogos sob nenhuma hipótese. Isso a torna livre de escudos e checagens anticheats focados em alteração de estado em memória do processo do aplicativo.
- **Ecossistema Windows e Compatibilidade:** 
  Dado que o objetivo final é enviar Inputs nativos de baixo nível, foi decidido que a tecnologia fundamental para orquestrar o motor (e não utilizar web stacks complexas e pesadas como Electron) seria o ecossistema interno do Windows, viabilizado pela poderosa linguagem **AutoHotkey (AHK)**. Logo, o desenvolvimento e os testes interativos dependem completamente da linguagem correr em um ambiente Windows, independente de estarmos iterando do seu macOS.
- **Bypass de Anti-Cheats Nível Kernel (Ring 0):**
  Durante os testes de injeção sintética, descobriu-se que anti-cheats agressivos como o **GameGuard/nProtect** conseguem escutar e descartar qualquer input virtual que venha carimbado pelo Windows com a flag `LLKHF_INJECTED` (como os eventos gerados por `SendInput`, `DllCall`, ou `PostMessage`). Para contornar essa barreira impenetrável via software, o motor evoluiu para o uso do **Driver Interception** acoplado à biblioteca **AutoHotInterception (AHI)**. Com essa arquitetura, o script se comunica com o driver `.sys` instalado na fundação do sistema, o qual emula fisicamente sinais elétricos USB de Teclado/Mouse. Assim, o macro passa pelo GameGuard como se fosse um Hardware Legítimo ("isTrusted").
- **Multitasking e Múltiplas Janelas (Fase 3):**
  A arquitetura padrão visa o uso nativo do `ControlSend` e `PostMessage` para encaminhar keystrokes para janelas em background/minimizadas (multiboxing). **CONTUDO, há uma Limitação CRÍTICA de Hardware Espofado:** Para contornar Anti-Cheats nível Kernel (Ring 0) como o **GameGuard/Gepard**, o motor utiliza o método de *Driver Interception (AHI)*. Como esse método emula o hardware físico, **ele só consegue interagir com a Janela Ativa (Focus)**. Portanto, o macro em janelas em background (multiclient simultâneo) é tecnicamente e arquiteturalmente **impossível** ao operar sob a camada de proteção do AHI. No cenário de Anti-Cheat restrito, o script operará apenas sobre a instância do jogo em primeiro plano.
- **As CheckBoxes Inteligentes (Lógica Tri-State):** 
  Descartou-se as lógicas binárias padrão. Cada tecla disposta possui 3 modos progressivos em ciclo de estado e que precisam ser respeitados nas próximas regras de UI de macro a serem evoluídas no App:
  1. `Off`: O Macro daquela tecla desabilitado.
  2. `Teclas (Quadrado Indeterminado)`: Apenas as teclas físicas são transmutadas para spams e cliques virtuais.
  3. `Teclas + Mouse (Marcado)`: Além da tecla no laço ultra-rapido, é enviado paralelamente chamadas "secas" do Mouse do Windows, para o ponto onde o cursor localiza-se na tela, casando "Ação/Skill e Seleção do Alvo".

---

## 3. Detalhes de Implementação

Com base nessas necessidades o projeto foi alicerçado em duas frentes independentes para manutenção futura:

### Frontend (`main.ahk` e Win32 Native)
- Nada de Web/NodeJS/Bundlers. Nós geramos os componentes visuais pela biblioteca `Gui()` embutida do AHK v2 utilizando os APIs nativos baseados em C++ do User32.dll do Windows. Trazemos uma janela real, super veloz pesando meros milissegundos.
- **Geração Extensível Dinâmica:** Ao invés de criarmos dezenas de referências fixas (ex: `Add(F1)`, `Add(F2)`..), as Teclas do layout do Desktop são injetadas em laços de repetição (`For _, Value in Array`) percorrendo os *Arrays Globais* configurados de Strings. Adicionar `N` ou `M` num futuro significa unicamente pô-los na linha 1 do script, e as CheckBoxes repintam automaticamente com o espaçamento correto no App Desktop sem retrabalho.
- O clique no ciclo `Checkbox +3State` foi formatado para pular o fluxo estranho do Windows padrão, via listener `HandleCheckClick()`.

### Backend: Motor de Assincronicidade (`motor_spammer.ahk`)
- Implementada via abordagem **Orientada a Objeto** (`Class SpammerMotor`), a aplicação mantém o contexto global encapsulado (`IsActive`, `Delay` customizáveis). 
- **O Pulo do Gato no I/O Otimizado:** A aplicação aboliu a detecção "polled" global da tela. O Motor só se apropria ("sequestra") de um canal do Kernel para as Teclas específicas que tiveram suas Caixas Tri-States selecionadas e só quando o botão `Status ON` foi ativado na arquitetura do app.
- O AHK v2 usa o `Hotkey("*Key", BoundFunction)` dinamicamente para interceptar o input do usuário na hora e dispara um Laço local `While(GetKeyState(Key, 'P'))`. Esse fluxo garante que: o Windows roda solto quando a mão não está no teclado; o Spam acontece assíncrono e ultra-repetitivo enquanto o dedo é depositado na Tecla real; cessa e fecha a subrotina imediata ao liberar a tensão da mola do teclado. Tudo rodando sem garbage collector.
