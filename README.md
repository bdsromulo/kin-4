# Kin 4

Jogo de tabuleiro estratégico inspirado na mecânica do Quarto!, com identidade visual e nome próprios.

## Sobre o jogo

Kin 4 é disputado em um tabuleiro 4×4 com 16 peças únicas. Cada peça combina quatro atributos binários:

- **Forma**: redonda ou quadrada
- **Cor**: clara ou escura
- **Tamanho**: grande ou pequena
- **Preenchimento**: sólida ou oca

O grande diferencial é que **você escolhe a peça que o adversário vai jogar**. Vence quem completar uma linha horizontal, vertical ou diagonal de 4 peças que compartilhem pelo menos um atributo.

### Fluxo do turno

1. O jogador ativo escolhe uma peça do banco e a entrega ao adversário
2. O adversário posiciona a peça em qualquer casa vazia do tabuleiro
3. Os papéis se alternam

## Modos de jogo

- **Vs Bot** — partida contra IA local com 3 níveis de dificuldade (Fácil, Médio, Difícil)
- **Local** — dois jogadores no mesmo dispositivo

## Características

- Bot baseado em **Minimax com poda Alpha-Beta**, 100% local (sem servidor, sem rede)
- 4 temas visuais trocáveis: **Forest**, **Stone**, **Neon**, **Minimal**
- Peças desenhadas proceduralmente — os 4 atributos são comunicados pela própria forma
- Função de desfazer no modo bot
- Persistência local de preferências (tema, dificuldade, áudio)

## Plataformas

Construído em Godot 4.6 com GDScript. Exporta para:

- Android (prioridade)
- iOS (prioridade)
- Windows
- macOS
- Linux

## Como rodar

### Pelo Godot (desenvolvimento)

1. Instale o [Godot 4.6](https://godotengine.org/download)
2. Abra o `project.godot` no Godot
3. Pressione **F5** para executar

### Como executável standalone

1. No Godot: **Editor → Manage Export Templates → Download and Install**
2. **Project → Export...** → adicione preset da plataforma desejada
3. **Export Project...** para gerar o binário

## Estrutura do projeto

```
kin_4/
├── project.godot
├── icon.svg
├── autoload/
│   └── GameState.gd       # estado global e persistência
├── scripts/
│   ├── Pieces.gd          # encoding e atributos das peças
│   ├── Board.gd           # lógica do tabuleiro e detecção de vitória
│   ├── BotAI.gd           # Minimax com Alpha-Beta
│   ├── ThemeManager.gd    # paletas de cores
│   ├── PieceView.gd       # renderização procedural das peças
│   ├── Home.gd
│   ├── Game.gd
│   ├── SettingsUI.gd
│   └── Victory.gd
└── scenes/
    ├── Home.tscn
    ├── Game.tscn
    ├── Settings.tscn
    └── Victory.tscn
```

## Roadmap

- [ ] Multiplayer online (store-and-forward com push notifications via Supabase + FCM/APNs)
- [ ] Dificuldade dinâmica adaptativa (DDA) com modelo ML exportado em ONNX
- [ ] Trilha sonora e efeitos sonoros
- [ ] Conquistas e estatísticas locais

## Licença

Todos os direitos reservados.
