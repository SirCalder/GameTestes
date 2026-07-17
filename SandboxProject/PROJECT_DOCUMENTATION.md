# Documentação do Projeto: Sandbox Naval (Godot 4)

## Visão Geral
Um jogo de simulação naval em mundo aberto que mistura elementos de estratégia (RTS) e ação (terceira pessoa). O grande diferencial do projeto é sua arquitetura **Data-Oriented (DOD) e Headless**, projetada para simular milhares de entidades simultaneamente a 60 FPS sem gargalos na árvore de nós (SceneTree) do Godot.

---

## 🏗️ Arquitetura Core

A fundação do projeto foge do tradicional "um nó por entidade" do Godot. Em vez disso, utilizamos uma abordagem orientada a dados:

*   **Entidades Headless:** Navios e agentes não existem como `CharacterBody3D` ou `RigidBody3D`. Eles são puramente estruturas de dados (`Blackboard` do LimboAI) armazenadas em um registro central (Dicionários/Arrays).
*   **Processamento em Lote:** O `MacroSimulationManager` itera sobre esses dados a cada tick, processando movimento, física (Flocking) e lógica.
*   **Multithreading:** Cálculos pesados (como movimentação em bando e simulação econômica) são projetados para rodar em *background* usando o `WorkerThreadPool`.
*   **Renderização Desacoplada:** O `MultiMeshManager` lê as posições dos Blackboards no registro e desenha todas as entidades usando instanciamento via GPU (`MultiMeshInstance3D`), resultando em apenas 1 draw call para milhares de barcos.
*   **EventBus:** A comunicação entre sistemas isolados (ex: Combate avisando a UI ou o Gerador de Áudio) é feita via o Autoload `EventBus.gd`.

---

## ⚙️ Sistemas Implementados

### 1. Geração de Mundo Procedural (`ChunkManager`, `WorldGenerator`)
*   **Mundo Infinito:** Dividido em *Chunks*. Apenas os chunks próximos à câmera do jogador são carregados/renderizados.
*   **Noise 2D:** Utiliza `FastNoiseLite` (Elevação e Umidade) para gerar mapas de altura e definir biomas (Oceano Profundo, Raso, Areia, Grama, Neve).
*   **Performance:** A malha do terreno (`VisualChunk.gd`) é gerada dinamicamente via `SurfaceTool` e usa *Vertex Colors* em vez de texturas pesadas.

### 2. Sistema de IA e Simulação (`MacroSimulationManager`, `LimboAI`)
*   **Blackboards como Entidades:** Cada navio pirata/marinha é um `Blackboard` contendo `position`, `velocity`, `faction`, `health`, etc.
*   **Flocking (Comportamento de Bando):** Navios calculam separação, alinhamento e coesão baseado nos vizinhos próximos para navegarem em frotas de forma orgânica.
*   **Behavior Trees (Árvores de Comportamento):** A IA das frotas é modular, utilizando o plugin LimboAI. Foram criadas ações e condições customizadas:
    *   *Ações:* `BTAction_FireWeapon`, `BTAction_InitiateBoarding`, `BTAction_SeekResupply`.
    *   *Condições:* `BTCondition_IsEnemyInRange`, `BTCondition_IsMoraleLow`, `BTCondition_HasAmmo`.

### 3. Combate Avançado (`CombatManager`, `DamageSystem`)
*   **Projéteis Headless:** Tiros de canhão são dicionários puros. O `CombatManager` atualiza suas posições via matemática simples.
*   **Spatial Hash Grid:** A detecção de colisão dos projéteis abandonou o método *brute-force* O(N*M) e agora divide o mundo em uma grade (Grid 3D/2D). Projéteis só testam colisão com navios que estão na mesma célula ou células vizinhas (complexidade O(1)).
*   **Dano e Armadura Complexos:**
    *   Tabela de tipos de dano (*Piercing*, *Explosive*, *Fire*, *Blunt*) interagindo com tipos de armadura (*Wood*, *Iron*, *Steel*). Ex: Fogo causa 180% de dano em madeira, mas apenas 40% em ferro.
    *   Dano de Fogo aplica efeito de dano ao longo do tempo (DoT).
*   **Zonas do Casco (`HullZoneSystem`):** Acertos variam dependendo do ângulo:
    *   *Broadside* (Lateral): +50% de dano.
    *   *Popa*: +25% de dano.
    *   *Proa*: Dano reduzido e chance de ricochete.
*   **Boarding / Melee:** Quando navios se aproximam a menos de 5m, iniciam combate corpo-a-corpo matemático (calculado via tamanho da tripulação x bravura), danificando vida e moral gradativamente por tick.

### 4. Navio do Jogador Modular (`PlayerShipController`, `ShipConfigurator`)
*   **Integração Pura:** O jogador não é uma entidade especial na física do jogo. Ele é apenas mais um Blackboard no registro, mas governado por inputs humanos em vez de uma Behavior Tree.
*   **Slots Modulares:** O navio é composto por Resources (`.tres`) substituíveis a qualquer momento:
    *   `ShipHullData`: Define HP, armadura, curva de velocidade e carga.
    *   `ShipSailData`: Define aceleração e modificadores de vento.
    *   `WeaponData` (Port / Starboard): Armas laterais independentes (munição e cooldowns separados).
    *   `ShipSpecialData`: Habilidades como Reparo, Aríete, Cortina de Fumaça.
*   **Controles Dinâmicos:** 
    *   Movimentação via WASD.
    *   Disparo inteligente: O clique do mouse (LMB) calcula o ângulo para o alvo e dispara o canhão do lado correto (Port ou Starboard). Broadside via Espaço.
    *   Habilidade especial via 'Q'.

### 5. Câmera e Seleção (`CameraManager`, `SelectionManager`)
*   **Câmera Híbrida:** 
    *   `RTSCamera`: Visão de cima, controle tático de frotas (Edge panning, scroll zoom).
    *   `CombatCamera`: Câmera orbital terceira-pessoa travada no navio do jogador com efeito de shake em impactos.
    *   O `CameraManager` permite alternar entre os modos suavemente pressionando `TAB`.
*   **Box Selection:** O jogador pode clicar e arrastar para selecionar navios no modo RTS. A seleção projeta um frustum 3D para detectar as entidades "headless" matemáticas.

### 6. Persistência e Save/Load (`DatabaseManager`, `SaveLoadManager`)
*   **SQLite Otimizado:** Utiliza o plugin `godot-sqlite`. Todo o estado do mundo e dezenas de milhares de Blackboards são salvos em um arquivo local (`user://savegame.db`).
*   **Bulk Transactions:** O save envolve todas as entidades em uma única transação SQL (`BEGIN TRANSACTION` ... `COMMIT`), garantindo altíssima performance em vez de salvar linha por linha.
*   **Reconstrução de Estado:** O `SaveLoadManager` orquestra a leitura do banco de dados, recria os Blackboards do zero, injeta os dados salvos e emite o sinal `world_loaded` para que o terreno e a simulação continuem de onde pararam.

---

## 🗂️ Estrutura de Diretórios Atual

```text
SandboxProject/
├── data/
│   └── resources/           # Scripts de definições (ShipData, WeaponData, etc)
├── logic/
│   ├── ai/                  # Behavior Trees, LimboAI Actions e Conditions
│   ├── combat/              # CombatManager, DamageSystem, Boarding, SpatialHashGrid
│   ├── data/                # DatabaseManager, SaveLoadManager
│   ├── player/              # Câmeras (RTS, Combat), SelectionManager, PlayerShipController, ShipConfigurator
│   ├── rendering/           # MultiMeshManager
│   ├── simulation/          # MacroSimulationManager, FlockingSystem, EventBus, Factions, Economy
│   └── world/               # WorldGenerator, ChunkManager, VisualChunk
├── main.tscn                # Cena raiz de inicialização
└── Main.gd                  # Script orquestrador, instancia sistemas e o Stress Test
```

---

## 🎮 Como Testar

A cena principal (`main.tscn`) está configurada para iniciar automaticamente ao rodar o projeto (F5).
No script `Main.gd`, ao iniciar um novo jogo, ele roda a função `_spawn_stress_test(1000)` e cria o `player_ship`.

**Controles:**
*   **TAB**: Alterna entre câmera Estratégica (RTS) e Combate.
*   **Câmera RTS:** WASD move a câmera, Scroll dá zoom. Clique e arraste (Botão Esquerdo) para selecionar entidades.
*   **Câmera de Combate / Navio do Jogador:**
    *   **W/S**: Acelera/Freia o navio.
    *   **A/D**: Vira o navio (Girar o Leme).
    *   **Botão Esquerdo do Mouse**: Dispara a arma apontando na direção do cursor (automaticamente escolhe bombordo ou boreste).
    *   **Botão Direito do Mouse (Segurar e Arrastar)**: Orbita a câmera ao redor do navio.
    *   **Espaço**: Dispara Broadside (ambos os lados simultaneamente).
    *   **Q**: Ativa habilidade especial (ex: Reparo).
*   **F5 / F9**: Quick Save e Quick Load.

---

## 🚀 Próximos Passos (Roadmap)

Embora a infraestrutura matemática e lógica esteja sólida, o jogo precisa agora de refinamentos sensoriais e de feedback visual/UI:

1.  **VFX & Áudio (Urgente para "Game Feel"):**
    *   Muzzle flashes ao disparar canhões.
    *   Trilhas de água (wakes) atrás dos navios em movimento.
    *   Partículas de explosão em impactos.
    *   Integração do `EventBus` com geradores de som.
2.  **HUD (Interface do Usuário):**
    *   Painel do Navio do Jogador (Barra de Vida, Velocidade, Bússola, Cooldowns das armas e especial, Munição).
    *   Minimapa lendo os chunks gerados.
    *   Indicadores flutuantes de dano (Floating Combat Text) no espaço 3D.
3.  **Pathfinding (Desvio de Obstáculos):**
    *   Os navios da IA precisam de um A* Grid ou Flow Field (alimentado pelos dados do `ChunkManager`) para não baterem/encalharem nas ilhas geradas proceduralmente.
4.  **Cidades e Comércio:**
    *   O `WorldGenerator` precisa spawnar Cidades reais nas bordas das ilhas e conectá-las ao `EconomyManager`.
    *   Modelos (Meshes) básicos para substituir o placeholder "ship_base".
