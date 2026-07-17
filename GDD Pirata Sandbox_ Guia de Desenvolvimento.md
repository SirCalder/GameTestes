# **Game Design Document: Pirate Sandbox**

## **Seção 1: Visão Geral e Pilares de Design**

Esta seção estabelece a fundação conceitual e filosófica do "Pirate Sandbox". Ela serve como a bússola para todas as decisões de design, arte e produção, garantindo que cada elemento do jogo trabalhe em conjunto para entregar uma experiência coesa e impactante. As diretrizes aqui contidas são o alicerce sobre o qual o projeto será construído.

### **1.1. Resumo Executivo (Elevator Pitch)**

"Pirate Sandbox" é um RPG de ação sandbox em 3D low-poly que funde o gerenciamento profundo e satisfatório de tripulação e navio, característico de jogos de simulação, com o combate caótico e imprevisível impulsionado por um motor de física. Os jogadores irão recrutar, treinar e personalizar sua tripulação pirata, para então liderá-la em abordagens viscerais e não roteirizadas, onde cada soco, arremesso e colapso ambiental é governado por uma simulação dinâmica. O jogo é projetado para jogadores que apreciam a profundidade estratégica de *Mount & Blade* e a progressão a longo prazo dos títulos da Kairosoft, mas que anseiam pelo caos imediato e humorístico de jogos como *Wrestling Empire*.1

### **1.2. Pilares de Design**

Os pilares de design são os princípios fundamentais que definem a experiência do jogador. Cada mecânica, sistema e conteúdo deve apoiar e reforçar pelo menos um desses pilares. Eles são a resposta para a pergunta: "O que o jogador deve sentir ao jogar 'Pirate Sandbox'?"  
É crucial entender que estes pilares não operam de forma isolada; eles formam uma cadeia causal que define o apelo do loop de gameplay central. O pilar "Gerenciar e Expandir" fornece a **Motivação** intrínseca para o jogador (o desejo de se tornar mais forte). Esta motivação é então colocada à prova na camada de "Combate Físico", que serve como o **Teste** para os investimentos do jogador. O resultado desse teste, por sua vez, gera recursos e narrativas emergentes que alimentam de volta a camada de gerenciamento e dão vida ao pilar "Um Mundo Vivo", que fornece o **Contexto** para todo o ciclo. O sucesso do projeto depende da força da interconexão simbiótica entre esses três pilares.1

#### **1.2.1. Pilar 1: Gerenciar e Expandir**

* **Fantasia do Jogador:** "Eu sou um capitão pirata construindo um legado, transformando uma tripulação desorganizada em uma força lendária e um simples barco em um temível navio de guerra."  
* **Filosofia de Design:** A camada de gerenciamento deve ser sentida como um investimento significativo de tempo e recursos, não apenas uma otimização de planilhas. Cada decisão tomada nos menus deve ter um impacto tangível, observável e gratificante na camada de ação. A inspiração vem diretamente da profundidade sistêmica e dos loops de progressão viciantes dos jogos da Kairosoft, como *High Sea Saga*, onde o jogador investe em sua equipe e instalações para superar desafios cada vez maiores.1 A satisfação não vem apenas de ver os números aumentarem, mas de testemunhar a competência crescente de sua tripulação em ação.  
* **Suporte Mecânico:**  
  * **Sistema de Tripulação:** Recrutamento em tavernas, um sistema de classes/jobs com maestria que concede bônus permanentes, e progressão de atributos individuais.5  
  * **Customização Modular do Navio:** Um sistema baseado em salas que fornecem bônus passivos para o navio e a tripulação, transformando o navio em uma base personalizável e em constante evolução.  
  * **Economia Robusta:** Um ciclo claro de obtenção de recursos (saque) e gastos (salários, melhorias, recrutamento) que alimenta a progressão contínua.

#### **1.2.2. Pilar 2: Combate Físico e Imprevisível**

* **Fantasia do Jogador:** "Estou no meio de uma briga de piratas caótica, onde tudo pode acontecer. Minha habilidade e criatividade em usar o ambiente são tão importantes quanto minhas estatísticas."  
* **Filosofia de Design:** O combate é o coração da experiência e deve ter peso, impacto e ser emergente. O objetivo é gerar momentos memoráveis não através de eventos roteirizados, mas através das interações orgânicas da simulação de física. A inspiração aqui é a filosofia de design de Matt Dickie com jogos como *Wrestling Empire*, que abraçam o caos imprevisível como uma característica central e fonte de diversão.6 O "feeling" do combate, a sensação de peso e a coreografia do caos são o maior risco técnico e a maior promessa de inovação do projeto, sendo o foco absoluto do Protótipo Mínimo Viável (MVP).1  
* **Suporte Mecânico:**  
  * **Física de Ragdoll Ativo:** Personagens que não apenas entram em modo ragdoll na morte, mas que são constantemente influenciados pela física, permitindo que tropecem, se equilibrem e reajam de forma procedural ao ambiente.1  
  * **Tradução de RPG para Física:** Um sistema onde estatísticas como "Força" não aumentam um número de dano abstrato, mas sim a massa do personagem e o impulso físico de seus golpes, tornando a progressão visualmente intuitiva.1  
  * **Interatividade Ambiental:** A capacidade de pegar e arremessar quase qualquer objeto solto no convés (barris, caixotes, inimigos), e a possibilidade de elementos estruturais (mastros, grades) quebrarem sob estresse.  
  * **Controles Responsivos:** Um esquema de controle que permite ações complexas como agarrar, levantar e arremessar de forma intuitiva.8

#### **1.2.3. Pilar 3: Um Mundo Vivo**

* **Fantasia do Jogador:** "Estou explorando um mundo pirata vibrante e estilizado que parece vivo com oportunidades e perigos. Minha história é minha, escrita através das minhas ações."  
* **Filosofia de Design:** O mundo serve como um palco para a jornada do jogador, fornecendo contexto e motivação sem impor uma narrativa rígida e linear. Deve ser um verdadeiro sandbox que gera conflitos e oportunidades organicamente, permitindo que cada jogador crie sua própria saga pirata. A estrutura do mundo deve encorajar a exploração e a tomada de decisões estratégicas sobre onde ir e a quem atacar.  
* **Suporte Mecânico:**  
  * **Sistema de Facções:** Múltiplas facções (por exemplo, a Marinha Real, Companhias Mercantes, outras tripulações piratas) com as quais o jogador pode construir ou destruir reputação, afetando a frequência e o tipo de encontros.  
  * **Eventos Dinâmicos no Mundo:** O mapa-múndi não é estático. Convois de mercadores viajam entre portos, patrulhas da marinha caçam piratas, e tempestades podem surgir, criando um ambiente que reage e muda independentemente das ações diretas do jogador.  
  * **Geração de Conteúdo Procedural:** Sistemas de contratos de recompensa e missões geradas proceduralmente em tavernas para garantir que sempre haja um objetivo ou um gancho para a próxima aventura, incentivando a exploração contínua.

### **1.3. Referências Chave**

A visão para "Pirate Sandbox" não surge do vácuo, mas sim da análise e da inspiração tirada de jogos que se destacaram em áreas específicas. Este projeto busca combinar os pontos fortes desses títulos para criar uma experiência nova e coesa.

* **High Sea Saga (Kairosoft):** Esta é a principal referência para a camada de gerenciamento (macro). A genialidade dos jogos da Kairosoft reside em sua capacidade de apresentar sistemas de simulação profundos de forma acessível e extremamente gratificante.2 De *High Sea Saga*, estamos incorporando diretamente os seguintes conceitos:  
  * **Recrutamento e Progressão da Tripulação:** O sistema de encontrar novos membros em tavernas, cada um com potencial diferente.4  
  * **Maestria de Jobs:** A ideia de que um tripulante pode dominar uma classe para ganhar bônus de estatísticas permanentes, incentivando o jogador a treinar sua tripulação em múltiplas carreiras para criar personagens verdadeiramente poderosos.2  
  * **Loop de Recompensa:** O ciclo de completar missões (batalhas) para ganhar recursos (ouro, medalhas) que são então reinvestidos para melhorar a tripulação e o navio, permitindo enfrentar missões mais difíceis.3  
* **Wrestling Empire (MDickie):** Este jogo é o guia espiritual para a camada de ação (micro) e sua filosofia de "caos emergente". Os jogos de Matt Dickie são famosos por sua simulação de física que, embora às vezes desajeitada, gera momentos de gameplay únicos e hilários que não são possíveis em sistemas de combate mais rígidos e roteirizados.6 Os elementos específicos que estamos incorporando são:  
  * **Combate Baseado em Física:** A sensação de que os personagens têm peso e que as interações são governadas pela física, não apenas por animações pré-definidas.  
  * **Esquema de Controle Interativo:** A ênfase em ações como agarrar, levantar e arremessar outros personagens e objetos do ambiente, que será central para o combate em "Pirate Sandbox".8  
  * **Sistema de Estatísticas Direto:** A forma como atributos como Força, Agilidade e Vigor se traduzem em desempenho tangível (dano, velocidade, resistência a lesões), que serve como um paralelo direto ao nosso modelo de tradução de RPG para física.1  
* **Mount & Blade (Série):** Este é o modelo estrutural para a fusão das duas camadas de gameplay. *Mount & Blade* é o exemplo primordial de como um jogo pode com sucesso casar uma camada estratégica de gerenciamento em um mapa-múndi com uma camada de ação tática em tempo real.1 A lição mais importante aprendida com esta série é a necessidade de uma **simbiose significativa** entre as duas camadas:  
  * **A Preparação Importa:** As decisões tomadas na camada de gerenciamento (recrutar certos tipos de tropas, melhorar seus equipamentos) têm um impacto direto e decisivo no resultado da camada de ação.  
  * **A Ação Recompensa:** O sucesso na camada de ação (saque, prisioneiros, renome) fornece os recursos e as oportunidades necessárias para aprofundar as opções na camada de gerenciamento. Este ciclo de feedback contínuo é o que torna a estrutura de *Mount & Blade* tão viciante e é o modelo exato que "Pirate Sandbox" busca replicar no contexto da pirataria.1

## **Seção 2: Mecânicas de Jogo Detalhadas**

Esta seção detalha os sistemas e regras que governam a experiência de jogo. Ela serve como um guia técnico para a implementação, dividindo o design em suas duas camadas principais: a camada de gerenciamento estratégico (Macro) e a camada de ação imediata (Micro).

### **2.1. O Loop de Gameplay Principal**

O loop de gameplay é a espinha dorsal da experiência do jogador, representando o ciclo de atividades que ele repetirá continuamente. O design de "Pirate Sandbox" é construído em torno de um ciclo claro e recompensador que garante que as camadas de gerenciamento e ação se alimentem mutuamente.1  
A seguir, uma descrição passo a passo do ciclo central:

1. **Fase de Preparação (Porto / Navegação Segura):** O ciclo começa em um estado seguro. O jogador está em um porto ou navegando em águas tranquilas. Aqui, ele acessa as telas de gerenciamento para investir os recursos obtidos em aventuras anteriores. As ações incluem:  
   * Visitar a taverna para recrutar novos membros para a tripulação.  
   * Acessar a tela da tripulação para distribuir pontos de experiência, promover personagens a novos jobs e equipar armas e armaduras.  
   * Acessar a tela do navio para construir ou melhorar salas, reparar danos e instalar novos canhões.  
   * Comprar suprimentos como comida e madeira.  
2. **Fase de Exploração (Navegar no Mapa-Múndi):** Com o navio e a tripulação preparados, o jogador zarpa para o mapa-múndi. Ele navega entre ilhas, explora águas desconhecidas e procura por oportunidades.  
3. **Evento de Encontro:** Durante a navegação, um evento ocorre. Pode ser um navio mercante avistado no horizonte, uma patrulha da marinha que intercepta o jogador, ou outra tripulação pirata.  
4. **Decisão Estratégica:** O jogador deve tomar uma decisão. Atacar o alvo? Tentar fugir? A interface apresentará informações básicas sobre o inimigo (tamanho do navio, afiliação de facção) para informar a decisão.  
5. **Fase de Batalha Naval (Opcional):** Se o jogador decide atacar (e o inimigo não se rende), uma breve fase de combate naval pode ocorrer. Os navios manobram e trocam tiros de canhão. O objetivo aqui é danificar o navio inimigo e sua tripulação para facilitar a fase seguinte.  
6. **Fase de Ação (Abordagem e Combate Físico):** Uma vez que os navios estão lado a lado, a transição para a camada de ação ocorre. A cena de combate é carregada, apresentando os conveses dos dois navios. O jogador e sua tripulação (controlada por IA) enfrentam os inimigos em um combate em tempo real baseado em física. O desempenho de cada personagem é um resultado direto das estatísticas, equipamentos e habilidades definidas na Fase de Preparação.  
7. **Resultado e Recompensa (Saquear):** Após a vitória, o jogador é recompensado com o saque. Isso inclui Ouro, Madeira, Comida, e a chance de encontrar equipamentos raros. Inimigos derrotados podem ser capturados e, posteriormente, persuadidos a se juntar à tripulação.  
8. **Fechamento do Loop:** Com os porões cheios de saque e a tripulação (talvez) um pouco mais experiente, o jogador retorna a um porto seguro. Os recursos recém-adquiridos se tornam a entrada para a próxima Fase de Preparação, e o ciclo recomeça, agora com mais opções e poder à disposição do jogador.

### **2.2. A Camada de Gerenciamento (Macro)**

Esta camada é onde o jogador toma decisões estratégicas de longo prazo, investindo recursos para construir seu poder. A filosofia é a de clareza e profundidade, inspirada na Kairosoft.1

#### **2.2.1. Tripulação**

A tripulação é o recurso mais valioso do jogador. Cada membro é um personagem com seus próprios atributos e potencial.

* **Recrutamento:** Novos tripulantes são encontrados em tavernas nas ilhas. A qualidade e o custo dos recrutas disponíveis variam de ilha para ilha. O jogador pode gastar Ouro para recrutar marinheiros comuns, mas recrutas de elite ou com jobs raros podem exigir uma moeda secundária (por exemplo, "Medalhas de Renome"), similar aos sistemas da Kairosoft para gerenciar a aquisição de personagens de alto nível.4  
* **Atributos:** Existem cinco atributos principais que governam o desempenho de um tripulante:  
  * **Força:** Determina a massa física do personagem e o impulso de seus ataques. Essencial para brutos e para arremessar inimigos.  
  * **Agilidade:** Afeta a velocidade de movimento, a rapidez com que se levantam após uma queda (recuperação do ragdoll) e a capacidade de manter o equilíbrio.  
  * **Resistência:** Reduz o efeito de impulsos recebidos (knockback) e aumenta a resistência a ser agarrado ou derrubado.  
  * **Habilidade com Armas:** Aumenta a eficácia ao usar armas, traduzindo-se em maior impulso aplicado em um ponto de impacto menor e animações de ataque mais rápidas.  
  * **Navegação:** Uma habilidade que reduz os efeitos negativos do ambiente durante o combate, como o balanço do navio em uma tempestade.  
* **Classes/Jobs:** Cada tripulante pode ser designado para um job. Dominar um job (atingir o nível máximo) concede um bônus de estatísticas permanente e pode desbloquear o acesso a jobs de nível superior. Isso incentiva o jogador a experimentar diferentes composições de equipe e a treinar seus tripulantes em múltiplas disciplinas.2

**Tabela 2.1: Classes/Jobs da Tripulação (Exemplos Iniciais)**

| Nome da Classe | Atributos Primários | Habilidade Passiva de Exemplo | Descrição |
| :---- | :---- | :---- | :---- |
| **Espadachim** | Agilidade, Habilidade | **Aparada Rápida:** Chance de desequilibrar o oponente ao bloquear um ataque no momento certo. | Um duelista ágil, focado em combate um-contra-um. Eficaz em isolar e eliminar alvos prioritários. |
| **Bruto** | Força, Resistência | **Inabalável:** Imune a ser agarrado por inimigos com Força significativamente menor. | Uma muralha de músculos. Especializado em controlar o campo de batalha, empurrando inimigos e absorvendo impacto. |
| **Artilheiro** | Habilidade, Agilidade | **Mão Firme:** Reduz a dispersão dos tiros de pistola e aumenta a velocidade de recarga. | Um especialista em combate à distância, usando pistolas para enfraquecer e suprimir inimigos antes do engajamento corpo a corpo. |
| **Cozinheiro** | Resistência, Navegação | **Ração de Combate:** Fornece um bônus temporário de Resistência para toda a tripulação no início de uma batalha. | Uma função de suporte vital. Um bom cozinheiro mantém a moral alta e a tripulação bem alimentada, fornecendo bônus passivos. |
| **Carpinteiro** | Força, Resistência | **Reparo de Campo:** Pode realizar reparos de emergência no navio durante a batalha (habilidade ativa). | Responsável pela manutenção do navio. Suas habilidades são cruciais para a sobrevivência em batalhas navais prolongadas. |
| **Navegador** | Navegação, Agilidade | **Pé de Mar:** Quase imune aos efeitos de desequilíbrio causados pelo balanço do navio. | Um mestre do mar. Essencial para navegar em tempestades e para dar à tripulação uma vantagem de estabilidade em combate naval. |

* **Progressão:** Tripulantes ganham Pontos de Experiência (XP) ao participar de batalhas. Ao acumular XP suficiente, eles sobem de nível, ganhando pontos para distribuir em seus atributos. A experiência também contribui para a maestria do job atual.

#### **2.2.2. Navio**

O navio não é apenas um meio de transporte, mas a base de operações móvel do jogador. Sua customização é modular, permitindo que o jogador adapte o navio ao seu estilo de jogo.

* **Sistema de Customização:** O navio é dividido em "slots" ou áreas onde diferentes salas e estações podem ser construídas. O tamanho do navio (que pode ser melhorado ao longo do jogo) determina o número de slots disponíveis. Esta abordagem é uma simplificação dos complexos construtores de navios vistos em jogos como *Starfield*, focada em escolhas estratégicas em vez de construção livre.12  
* **Tipos de Salas/Estações:** Cada sala construída oferece um bônus passivo ou uma funcionalidade ativa.  
  * **Deck de Canhões:** Aumenta o número de canhões que podem ser disparados simultaneamente na fase de batalha naval.  
  * **Cozinha:** Reduz o consumo diário de Comida e aumenta a moral da tripulação (que pode se traduzir em um pequeno bônus de estatísticas).  
  * **Dormitórios:** Aumenta a capacidade máxima de tripulantes no navio.  
  * **Oficina do Carpinteiro:** Reduz o custo em Madeira para reparar o navio nos portos.  
  * **Enfermaria:** Acelera a recuperação de tripulantes feridos após uma batalha.

#### **2.2.3. Economia**

A economia do jogo é projetada para ser simples, direta e para impulsionar o loop de gameplay.

* **Moedas e Recursos Principais:**  
  * **Ouro:** A moeda principal, usada para quase tudo: salários da tripulação, compra de equipamentos, recrutamento e melhorias no navio. Obtido principalmente através de saques e venda de tesouros.  
  * **Madeira:** Um recurso específico para reparos no navio e construção de novas salas. Obtido ao saquear navios ou comprado em portos madeireiros.  
  * **Comida:** Um recurso consumível. A tripulação consome uma certa quantidade de comida por dia. Ficar sem comida resulta em perda de moral e, eventualmente, motim.  
* **Obtenção e Gastos:** O fluxo econômico é central para o jogo. O jogador gasta recursos para se preparar para a batalha (salários, reparos) e a batalha lhe devolve mais recursos, fechando o ciclo. O equilíbrio entre o custo de manutenção de uma tripulação e navio grandes e o potencial de recompensa de alvos maiores é o principal desafio estratégico da camada de gerenciamento.

### **2.3. A Camada de Ação (Micro)**

Esta camada é onde a preparação estratégica se transforma em ação visceral. O foco é em controles responsivos e um sistema de combate que recompensa a consciência situacional e a criatividade.

#### **2.3.1. Controles**

O esquema de controle é projetado para ser intuitivo e acessível, permitindo que o jogador execute uma variedade de ações físicas sem a necessidade de memorizar combos complexos. A paridade entre Teclado+Mouse e Gamepad é uma prioridade.  
**Tabela 2.2: Esquemas de Controle (PC e Gamepad)**

| Ação | Teclado \+ Mouse | Gamepad | Notas |
| :---- | :---- | :---- | :---- |
| **Movimento** | Teclas W, A, S, D | Analógico Esquerdo | Movimento padrão do personagem. |
| **Câmera** | Movimento do Mouse | Analógico Direito | Câmera em terceira pessoa que orbita o jogador. |
| **Correr/Sprint** | Manter Shift Esquerdo | Manter Pressionado Analógico Esquerdo (L3) | Aumenta a velocidade de movimento, consome vigor (se implementado). |
| **Ataque Leve** | Clique Esquerdo do Mouse | Botão X / Quadrado | Um soco ou golpe rápido. Pode ser pressionado repetidamente para uma sequência simples. |
| **Ataque Pesado** | Manter Clique Esquerdo | Manter Botão Y / Triângulo | Um golpe mais lento, mas que aplica um impulso significativamente maior. |
| **Agarrar** | Tecla E | Botão B / Círculo | Inicia um agarrão em um inimigo próximo. O sucesso depende da diferença de Força/Resistência. |
| **Arremessar** | Clique Esquerdo (enquanto agarra) | Botão X / Quadrado (enquanto agarra) | Arremessa o inimigo ou objeto agarrado na direção em que a câmera está apontando. |
| **Bloquear / Aparar** | Clique Direito do Mouse | Gatilho Esquerdo (LT / L2) | Mantido para bloquear. Pressionado no momento certo para aparar, desequilibrando o atacante. |
| **Usar Item / Interagir** | Tecla F | Botão A / X | Pega objetos do chão (barris, armas) ou interage com elementos do cenário. |
| **Mudar Alvo** | Roda do Mouse / Tecla Tab | Pressionar Analógico Direito (R3) | Alterna o foco da câmera e dos ataques entre os inimigos visíveis. |
| **Pular** | Barra de Espaço | Botão A / X (quando não houver interação) | Salto básico. |

#### **2.3.2. Sistema de Combate Físico**

Este é o sistema mais inovador do jogo. As estatísticas de RPG não são apenas números em uma fórmula de dano oculta; elas manipulam diretamente os parâmetros da simulação de física, tornando a progressão do personagem inerentemente visual e tátil.1 Um personagem mais forte não apenas "causa mais dano", ele fisicamente domina seus oponentes.  
A implementação deste sistema é o maior desafio técnico e de design, e sua validação é o objetivo principal do MVP. A base é mapear os atributos de RPG para as propriedades e métodos dos corpos físicos (especificamente, os PhysicalBone3D que compõem o ragdoll no Godot Engine, usando o backend de física Jolt para estabilidade e desempenho).1  
O sistema cria um desafio de balanceamento único. Um personagem "tanque" não é apenas alguém com muitos pontos de vida; ele é um objeto de alta massa e alta fricção que fisicamente obstrui o campo de batalha. Isso significa que a composição da equipe tem implicações táticas e espaciais que vão além do simples cálculo de dano por segundo. Um jogador pode construir um bruto de alta Força não para o dano, mas para atuar como uma barricada viva, protegendo artilheiros mais frágeis. O design do convés do navio e a IA devem levar em conta que as estatísticas dos personagens alteram diretamente a topografia física da arena de combate.  
**Tabela 2.3: Mapeamento Detalhado de Atributos para Parâmetros Físicos (Godot/Jolt)**

| Atributo (RPG) | Parâmetro Físico (Godot) | Lógica de Implementação (Conceitual) | Efeito Visível no Jogo |
| :---- | :---- | :---- | :---- |
| **Força** | mass (de cada PhysicalBone3D), apply\_central\_impulse() | mass \= base\_mass \* (1 \+ Força \* 0.05) impulse\_magnitude \= base\_impulse \* (1 \+ Força \* 0.1) | O personagem se torna visivelmente mais "pesado", mais difícil de empurrar e arremessar. Seus ataques (socos, armas) aplicam um impulso maior, arremessando os inimigos para mais longe e com mais violência. |
| **Agilidade** | angular\_damp, linear\_damp, Força do motor da junta no ragdoll ativo | recovery\_force \= base\_force \* (1 \+ Agilidade \* 0.08) damp\_factor \= base\_damp / (1 \+ Agilidade \* 0.03) | Um personagem mais ágil se recupera mais rápido de quedas (a força que o ragdoll ativo usa para tentar se levantar é maior). Ele resiste melhor à perda de equilíbrio e pode mudar de direção com mais facilidade (menor amortecimento linear). |
| **Resistência** | Multiplicador de impulso recebido, friction | received\_impulse\_mod \= 1 / (1 \+ Resistência \* 0.07) friction \= base\_friction \* (1 \+ Resistência \* 0.1) | Um personagem mais resistente sofre menos "knockback" dos ataques inimigos. Sua fricção com o chão é maior, tornando-o mais difícil de ser arrastado ou deslizado pelo convés, agindo como uma "âncora" humana. |
| **Habilidade (Armas)** | Modificador de impulso, velocidade da animação de ataque (AnimationPlayer.speed\_scale) | weapon\_impulse\_mod \= 1 \+ Habilidade \* 0.1 attack\_speed \= 1 \+ Habilidade \* 0.02 | Permite aplicar mais força em um ponto de impacto menor (com armas), resultando em um efeito de "perfuração" mais eficaz. Permite que as animações de ataque sejam executadas mais rapidamente, criando mais aberturas. |

#### **2.3.3. IA Inimiga e Aliada**

A IA deve ser capaz de navegar e lutar de forma eficaz no ambiente caótico e dinâmico do combate. A arquitetura recomendada é o uso de Árvores de Comportamento (Behavior Trees), que são modulares e reativas, ideais para a complexidade exigida.1 O uso de um plugin como o LimboAI no Godot é fortemente aconselhado para facilitar a criação e depuração.1

* **Comportamento Geral:** A IA deve ser capaz de realizar tarefas básicas como:  
  * Navegar pelo convés, evitando obstáculos e outros personagens.  
  * Identificar e priorizar alvos com base em ameaça ou proximidade.  
  * Executar ações de combate básicas (atacar, bloquear).  
  * **Consciência Ambiental:** Um comportamento crucial é a capacidade da IA de reconhecer e utilizar objetos interativos. Uma IA oportunista deve ser capaz de identificar um barril próximo, pegá-lo e arremessá-lo no jogador.  
* **"Personalidades" de Combate:** Para criar variedade e desafios táticos, diferentes tipos de inimigos terão árvores de comportamento distintas, resultando em "personalidades" de combate:  
  * **Agressivo (O Bruto):** Prioriza o alvo mais próximo (geralmente o jogador). Sua árvore de comportamento favorece nós de "Ataque Pesado" e "Perseguir" em detrimento de "Bloquear" ou "Manter Distância". Raramente recua.  
  * **Defensivo (O Duelista):** Tenta manter uma distância ideal, esperando por uma abertura. Sua árvore de comportamento inclui verificações frequentes da ação do oponente, favorecendo o nó "Bloquear" e apenas atacando após um bloqueio bem-sucedido ou quando o oponente está em recuperação.  
  * **Oportunista (O Covarde):** Evita o confronto direto. Sua árvore de comportamento prioriza a busca por objetos arremessáveis no ambiente. Tende a atacar alvos que já estão engajados em combate com um aliado. Possui um nó de alta prioridade para "Fugir" se sua vida estiver baixa.

## **Seção 3: Arte, Áudio e Narrativa**

Esta seção define a camada de apresentação do jogo. A direção de arte, o design de som, a música e a narrativa devem trabalhar em harmonia para criar uma experiência imersiva e coesa que apoie os pilares de design.

### **3.1. Direção de Arte e Estilo Visual**

A escolha do estilo 3D low-poly é uma decisão estratégica fundamental. Além de oferecer uma estética charmosa e distinta, ela proporciona benefícios cruciais de desempenho, o que é vital para um jogo com uso intensivo de física e um grande número de personagens na tela. Mais importante ainda, a simplicidade visual serve diretamente ao pilar de "Combate Físico e Imprevisível". Em um ambiente com 10 a 20 personagens em ragdoll ativo e objetos voando, um estilo de arte realista criaria uma sobrecarga visual massiva. O estilo low-poly, com suas formas simples e cores sólidas, garante silhuetas claras e distintas, permitindo que o jogador leia a "coreografia do caos" e tome decisões táticas informadas em meio à desordem.1

* **Estilo:** 3D Low Poly com sombreamento plano (flat shading). O foco artístico está na força da silhueta, na linguagem de formas e no uso expressivo da cor, em vez de detalhes de alta frequência ou texturas fotorrealistas.1  
* **Moodboard Visual (Descrição):** A identidade visual do jogo será guiada por uma coleção de referências visuais.  
  * **Personagens e Ambiente:** O estilo dos personagens e do ambiente se inspirará na simplicidade robusta de *Valheim* e nas paletas de cores vibrantes de *For The King*.  
  * **Linguagem de Formas:** Embora não seja low-poly, *Sea of Thieves* serve como uma referência crucial para a linguagem de formas exagerada e carismática de seus assets de pirataria (navios, canhões, baús), que pode ser adaptada para uma estética de baixa contagem de polígonos.1  
  * **Exemplos Concretos:** A busca por "low poly pirate ship" e "low poly pirate character" em plataformas como ArtStation revela uma riqueza de exemplos que se alinham com a visão do projeto, mostrando navios com velas angulares, personagens com feições geométricas e ilhas tropicais com vegetação estilizada.19  
* **Paleta de Cores:** A paleta será vibrante e saturada para evocar um clima de aventura tropical.  
  * **Primária:** Azuis profundos e cianos para o oceano, verdes exuberantes para a vegetação das ilhas, marrons quentes para a madeira dos navios e docas, e brancos/beges para as velas e praias de areia.  
  * **Secundária (Destaques):** Vermelhos vivos e dourados brilhantes serão usados para detalhes de facções (uniformes da Marinha Real), tesouros e elementos de interface importantes, criando pontos de foco visual.  
* **VFX (Efeitos Visuais):** Os efeitos visuais seguirão a mesma filosofia low-poly, utilizando partículas baseadas em malhas geométricas simples em vez de sprites texturizados.  
  * **Água:** A água é um elemento visual central. A abordagem será desenvolver um shader de água estilizado que utilize deslocamento de vértices para criar ondas com faces planas, em vez de uma simulação realista. A espuma será gerada proceduralmente onde o casco do navio e a costa da ilha intersectam a água, usando uma textura de ruído simples para quebrar a silhueta. Existem inúmeros recursos e tutoriais nas comunidades Godot e Unity que servem como um excelente ponto de partida para esta implementação.1  
  * **Explosões e Impactos:** Explosões de canhão e impactos de combate serão representados por sistemas de partículas que emitem formas geométricas simples, como cubos, tetraedros e fragmentos angulares, para representar fumaça, fogo e detritos. Isso mantém a coesão visual e é performático.25

### **3.2. UI/UX (Interface e Experiência do Usuário)**

A interface do usuário (UI) e a experiência do usuário (UX) enfrentam o desafio de apresentar sistemas de gerenciamento potencialmente complexos de uma forma que seja clara, intuitiva e esteticamente alinhada com o minimalismo do estilo low-poly.

* **Filosofia de Design:** Clareza minimalista. A inspiração principal vem da filosofia de design da Kairosoft, que se destaca em apresentar simulações complexas através de interfaces baseadas em listas, ícones claros e uma navegação consistente.1 A estética visual da UI usará formas geométricas simples, cores sólidas da paleta do jogo e uma tipografia sans-serif limpa e legível. Elementos temáticos, como texturas de pergaminho para fundos de janela e ícones de caveira, serão usados com moderação para adicionar personalidade sem sobrecarregar a interface.29  
* **Wireframes Conceituais (Descrição):**  
  * **Tela de Gerenciamento da Tripulação:** Uma tela não-diegética que ocupa todo o espaço. À esquerda, uma lista rolável com os retratos e nomes dos tripulantes. Selecionar um tripulante preenche a área principal à direita com seus detalhes: atributos, equipamento atual (com slots visuais para arma, chapéu, etc.), e uma visualização da sua árvore de progressão de jobs. Botões grandes e claros para "Promover", "Equipar" e "Dispensar".  
  * **Tela de Customização do Navio:** Uma visão esquemática (vista de cima ou lateral) do navio do jogador. As áreas onde as salas podem ser construídas são destacadas como "slots" interativos. Clicar em um slot abre um menu pop-up radial ou em lista com as opções de construção/melhoria disponíveis, mostrando o custo em recursos e os bônus que a sala fornecerá.  
  * **HUD (Heads-Up Display) de Combate:** O HUD durante a ação será extremamente minimalista para manter o foco do jogador no combate físico.  
    * **Informações do Jogador:** Uma pequena barra de vida e, se aplicável, de vigor, localizada discretamente no canto inferior esquerdo.  
    * **Prompts Contextuais:** Ícones de interação (ex: "Pegar Barril", "Agarrar Inimigo") aparecerão sobre os objetos ou personagens relevantes quando o jogador estiver próximo e olhando para eles.  
    * **Ausência de Ruído:** Não haverá mini-mapa, contadores de munição (a recarga será comunicada através de animação e som) ou outros elementos que poluam a tela.

### **3.3. Áudio e Música**

O design de áudio é crucial para vender o pilar de "Combate Físico". Se os impactos não soarem satisfatórios, o peso e a visceralidade da experiência serão perdidos.

* **Design de Som (SFX):** O som deve dar peso e textura à física.  
  * **Impactos:** O foco principal. Cada tipo de colisão terá seu próprio conjunto de sons. O som de um soco na cara deve ser diferente do som de um corpo batendo em uma parede de madeira ou caindo em um monte de cordas. A intensidade do som (volume, presença de baixas frequências) será modulada dinamicamente pela velocidade relativa da colisão, um parâmetro que pode ser obtido diretamente do motor de física. Um toque leve produzirá um som abafado, enquanto uma colisão em alta velocidade resultará em um "CRACK" alto e satisfatório.  
  * **Ambiente:** O som do ambiente do navio será dinâmico. O ranger da madeira, o bater das velas e o som das ondas aumentarão de intensidade durante manobras bruscas ou tempestades, contribuindo para a imersão.  
* **Trilha Sonora (Música):** A música deve ser dinâmica, adaptando-se ao estado do jogo para aumentar a emoção e a tensão. A abordagem será um sistema de camadas verticais, onde diferentes stems (faixas de instrumentos) podem ser adicionados ou removidos em tempo real.32  
  * **Estilo:** Uma trilha sonora orquestral com um forte tema de aventura, reminiscente de trilhas clássicas de filmes de piratas, mas com uma produção moderna.  
  * **Estado de Navegação/Exploração:** O tema principal toca em sua forma mais calma e majestosa. A camada base pode consistir em cordas amplas e instrumentos de sopro de madeira (flautas), evocando um sentimento de liberdade e descoberta.  
  * **Estado de Batalha:** Quando o combate é iniciado, a música transita suavemente. As camadas de exploração dão lugar a uma camada de percussão tensa e rítmica (tambores, tímpanos) e metais (trompetes, trombones) que aumentam a adrenalina. A intensidade da música pode escalar ainda mais durante a batalha:  
    * **Baixa Intensidade:** Apenas a percussão e uma linha de baixo.  
    * **Média Intensidade:** Adição de cordas em staccato e metais.  
    * **Alta Intensidade (Clímax):** Um coro pode ser adicionado, e o tempo pode aumentar ligeiramente quando, por exemplo, a vida do jogador está baixa ou um evento dramático ocorre (como a queda de um mastro).

### **3.4. Mundo e Narrativa**

A abordagem narrativa é a de um sandbox, focada em fornecer um pano de fundo rico que capacita o jogador a criar suas próprias histórias, em vez de seguir um enredo linear.

* **Tom:** Aventura bem-humorada com momentos de caos. O tom é mais próximo do charme e da comédia de *Monkey Island* do que da seriedade de *Black Sails*. O humor principal não virá de diálogos excessivamente espirituosos, mas sim das situações emergentes criadas pela simulação de física – um inimigo sendo nocauteado por um barril arremessado acidentalmente por seu próprio aliado, ou uma reação em cadeia de quedas no convés escorregadio.  
* **Estrutura Narrativa:** Não haverá uma "campanha" ou "missão principal" tradicional. A progressão do jogador é a narrativa. O objetivo é se tornar o pirata mais infame dos mares, e como o jogador alcança isso – seja como um comerciante astuto, um saqueador implacável ou um caçador de tesouros – fica a seu critério.  
* **Construção do Mundo (World-Building):** O mundo é projetado para ser um gerador de conflitos e oportunidades.  
  * **Facções:** O mar é dividido entre várias facções, cada uma com seus próprios objetivos, navios e territórios.  
    * **A Marinha Real:** A força da "lei e ordem". Bem equipados e organizados, representam um desafio significativo em combate, mas derrotá-los rende grande renome.  
    * **A Companhia Mercante:** Seus navios estão cheios de recursos valiosos (Ouro, Madeira, Comida), mas são frequentemente protegidos por navios de escolta. Atacá-los é lucrativo, mas atrai a ira da Marinha.  
    * **A Irmandade Pirata:** Uma coleção de outras tripulações piratas. Podem ser rivais ou aliados temporários. O jogador pode encontrar portos piratas secretos onde pode recrutar tripulantes únicos e obter contratos ilegais.  
  * **Lore e Ganchos de Exploração:** O mundo será preenchido com lore que serve como ganchos para a aventura. Mapas de tesouro podem levar a ilhas secretas com equipamentos lendários. Rumores em tavernas podem falar de navios fantasmas que aparecem apenas sob a lua cheia, ou de um kraken que guarda uma passagem para águas desconhecidas. Esses elementos fornecem motivação para a exploração sem forçar o jogador a um caminho específico.

## **Seção 4: Escopo de Produção e Roadmap (Foco Solo Dev)**

Esta seção é a mais crítica do ponto de vista da produção. Ela traduz a visão de design em um plano de ação pragmático, realista e gerenciável para um desenvolvedor solo. A filosofia aqui é a mitigação de riscos através de um escopo rigorosamente controlado e um desenvolvimento incremental.

### **4.1. Definição do MVP (Produto Mínimo Viável)**

O desenvolvimento de um jogo com um conceito de alto risco como "Pirate Sandbox" deve começar com a validação da sua premissa mais incerta. O MVP não é uma versão "pequena" do jogo final; é um experimento focado em responder a uma única pergunta crucial.1

* **Objetivo Único e Inegociável:** Provar que a mecânica central de combate físico, com múltiplos personagens controlados por IA e ragdolls ativos, é **divertida, responsiva e tecnicamente viável** na plataforma alvo. Todos os outros sistemas, como gerenciamento, economia ou o mapa-múndi, são irrelevantes nesta fase. Construí-los antes de validar o núcleo do combate seria um desperdício de recursos, pois sua existência depende da premissa de que a camada de ação é engajadora.1  
* **Escopo Brutalmente Restrito:** Para manter o foco, o escopo do MVP é definido tanto pelo que ele inclui quanto pelo que ele explicitamente exclui.

**Tabela 4.1: Checklist de Funcionalidades do MVP**

| Categoria | Funcionalidade Incluída | Funcionalidade Explicitamente Excluída |
| :---- | :---- | :---- |
| **Cenário** | Uma única cena de teste: o convés de um navio, com paredes físicas e 3-4 obstáculos (caixotes, barris). | Múltiplos navios, ilhas, portos, mapa-múndi. |
| **Jogador** | Um personagem controlável com movimento (andar/correr) e ações básicas: soco, agarrar e arremessar objetos. | Sistema de estatísticas, inventário, progressão, armas. |
| **Física** | Implementação de um sistema de ragdoll ativo básico no jogador e nas IAs. Os personagens devem reagir fisicamente a impactos. | Sistema de tradução de RPG para física, danos estruturais no navio. |
| **IA** | 2 a 3 IAs inimigas com um comportamento extremamente simples: mover-se em direção ao jogador e tentar socá-lo. | Personalidades de combate, uso de objetos, táticas de grupo. |
| **Interatividade** | 1 a 2 tipos de objetos físicos (caixotes, barris) que podem ser pegos e arremessados pelo jogador. | Armas, canhões, leme, velas. |
| **UI/UX** | Apenas menus de depuração para reiniciar a cena ou ajustar parâmetros de física. | Qualquer UI de gerenciamento, HUD final, menus de jogo. |
| **Áudio/VFX** | Apenas sons de placeholder para impactos, para avaliar o "feeling". Sem música. VFX mínimos ou inexistentes. | Design de som final, trilha sonora dinâmica, efeitos visuais polidos. |

* **Critério de Sucesso:** O protótipo será considerado um sucesso se, após uma sessão de jogo de 5 minutos, testadores (idealmente, outros desenvolvedores ou jogadores experientes) descreverem a experiência com termos como "divertido", "caótico de um jeito bom", "promissor" ou "tem potencial". Tecnicamente, o framerate deve se manter estável (por exemplo, acima de 60 FPS na plataforma alvo) com todos os personagens e objetos na tela.

### **4.2. Roadmap de Desenvolvimento Pós-MVP**

Uma vez que o MVP valide o núcleo do combate, o desenvolvimento prosseguirá em marcos incrementais. Cada marco é uma camada construída sobre a fundação anterior, aproximando o projeto de um estado completo. Este roadmap não é apenas um cronograma de produção; é também uma estratégia de marketing e engajamento comunitário. Cada marco concluído é um "beat" de marketing – uma oportunidade para compartilhar o progresso através de devlogs, GIFs no Twitter/Reddit, construir uma comunidade no Discord e obter feedback valioso, transformando a necessidade de produção (desenvolvimento incremental) em uma vantagem de marketing para um desenvolvedor solo com recursos limitados.1

* **Marco 1 (Alpha Vertical Slice \- Integração do Loop de Gameplay)**  
  * **Foco:** Construir a primeira versão jogável do loop de gameplay completo, do gerenciamento à ação e de volta. O objetivo é ter uma "fatia vertical" do jogo que, embora com conteúdo mínimo, demonstre todos os sistemas principais interagindo.  
  * **Entregáveis:**  
    1. Implementar o sistema de estatísticas (Força, Agilidade, etc.) e sua conexão com os parâmetros físicos (conforme Tabela 2.3).  
    2. Criar a primeira versão funcional da UI de Gerenciamento da Tripulação, permitindo ao jogador visualizar e melhorar as estatísticas de seus membros.  
    3. Desenvolver um mapa-múndi de teste com uma ilha (porto) e uma área de mar onde um único navio inimigo patrulha.  
    4. Integrar o ciclo completo: Sair do porto, navegar, encontrar e abordar o navio inimigo, lutar, saquear Ouro, retornar ao porto e usar o Ouro para melhorar as estatísticas da tripulação.  
  * **Objetivo de Engajamento:** Produzir um vídeo de gameplay de 5 a 10 minutos mostrando o loop completo. Potencialmente, iniciar um playtest fechado com os primeiros seguidores da comunidade.  
* **Marco 2 (Expansão de Conteúdo e Sistemas \- Alpha)**  
  * **Foco:** Adicionar variedade, profundidade e opções estratégicas aos sistemas estabelecidos no Marco 1\.  
  * **Entregáveis:**  
    1. Adicionar 3 a 4 novas classes de tripulação (ex: Artilheiro, Carpinteiro) com habilidades únicas.  
    2. Implementar o sistema de customização do navio com 3 a 4 tipos de salas iniciais (ex: Cozinha, Dormitórios).  
    3. Criar 2 a 3 novos tipos de navios inimigos com diferentes layouts de convés e composições de tripulação.  
    4. Implementar o sistema de facções básico (Marinha, Mercadores), onde atacar certos navios afeta a reputação do jogador.  
  * **Objetivo de Engajamento:** O jogo começa a ter profundidade suficiente para ser interessante para streamers e criadores de conteúdo de nicho. Distribuir chaves para pequenos influenciadores para obter feedback e visibilidade inicial.  
* **Marco 3 (Polimento e Conteúdo Final \- Beta)**  
  * **Foco:** Levar o jogo a um estado "completo em termos de funcionalidades" e prepará-lo para o lançamento.  
  * **Entregáveis:**  
    1. Implementação final de toda a UI, com arte e polimento.  
    2. Integração completa de áudio e da trilha sonora dinâmica.  
    3. Adição de sistemas de missões/contratos de recompensa para guiar o jogador.  
    4. Balanceamento completo da economia, progressão de dificuldade e estatísticas.  
    5. Otimização de desempenho em todas as áreas do jogo.  
    6. Criação de uma página "Em Breve" na Steam e lançamento de um trailer oficial.

### **4.3. Estratégia de Assets**

Para um desenvolvedor solo, o tempo é o recurso mais escasso. Uma estratégia de assets agressiva, que prioriza a compra de assets de alta qualidade em vez da criação do zero, é fundamental para a viabilidade do projeto. A filosofia é: **comprar o que for genérico, criar o que for único e definidor da identidade do jogo.**

* **Recomendação Principal de Investimento:** A aquisição do **POLYGON \- Pirate Pack da Synty Studios** é recomendada como o investimento de arte mais importante e de maior impacto para o projeto.36 Este pacote único fornece uma vasta biblioteca de personagens, navios, armas, adereços e elementos ambientais que se encaixam perfeitamente na direção de arte low-poly definida. Ele cobre aproximadamente 80% das necessidades de modelos 3D do jogo, garantindo um estilo visual coeso desde o primeiro dia e economizando centenas, se não milhares, de horas de trabalho de modelagem, texturização e rigging. Pacotes modulares adicionais, como o Pirate Captains \- Sidekick Modular Characters, podem ser considerados posteriormente para aumentar a variedade de personagens.38

**Tabela 4.2: Estratégia de Assets (Comprar vs. Criar)**

| Categoria de Asset | Ação Recomendada | Fontes / Ferramentas Sugeridas | Racional |
| :---- | :---- | :---- | :---- |
| **Modelos de Personagens** | **Comprar** | Synty Studios (POLYGON Pirate Pack), CGTrader, TurboSquid 36 | A modelagem, UV mapping, texturização e, crucialmente, o rigging de personagens são tarefas extremamente demoradas e especializadas. Comprar um pacote coeso é a otimização de tempo mais significativa possível. |
| **Modelos de Navios** | **Comprar** | Synty Studios (incluído no pack), GameDev Market, CGTrader 36 | Navios são assets complexos e centrais para a estética do jogo. Modelos de alta qualidade estão prontamente disponíveis e se integram bem ao estilo low-poly. |
| **Animações** | **Comprar (Base) / Ajustar (Criar)** | Unity Asset Store, Marketplaces com animações compatíveis com o esqueleto Humanoid/Mecanim. | Animação keyframed é uma habilidade distinta. É muito mais eficiente comprar um conjunto base de animações (andar, correr, socar) e ajustá-las ou criar animações de transição curtas conforme necessário, em vez de animar tudo do zero. |
| **Adereços (Barris, Canhões, etc.)** | **Comprar** | Incluído no POLYGON Pirate Pack. | O custo-benefício de obter centenas de adereços de alta qualidade e estilo coeso em um único pacote é imbatível. |
| **Ícones de UI** | **Comprar / Criar** | GameDev Market, The Game Assets Mine.30 Ferramentas: Inkscape, Affinity Designer. | Ícones genéricos podem ser comprados. Ícones muito específicos para as mecânicas do jogo podem precisar ser criados para garantir clareza e coesão com a UI. A arte vetorial simples é relativamente rápida de produzir. |
| **Música** | **Comprar / Licenciar** | Bibliotecas de áudio como Epidemic Sound, Artlist, ou pacotes em lojas de assets. | A composição e produção musical de alta qualidade requerem expertise e equipamentos caros. O licenciamento de faixas adequadas é a abordagem mais profissional e eficiente. |
| **Efeitos Sonoros (SFX)** | **Comprar** | Lojas de SFX como Sonniss, A Sound Effect, ou pacotes na Unity Asset Store. | Uma biblioteca de SFX de alta qualidade é um investimento valioso. É mais eficiente comprar uma coleção abrangente e editá-la conforme necessário do que tentar gravar e projetar todos os sons do zero. |
| **Shaders (Água, VFX)** | **Criar / Adaptar** | Tutoriais da comunidade Godot/YouTube, GitHub.1 | Shaders são um dos poucos elementos onde a criação personalizada é recomendada, pois eles são intrinsecamente ligados ao motor e à direção de arte específica. Adaptar shaders de código aberto é uma excelente estratégia para acelerar o processo. |

#### **Works cited**

1. Análise de Jogo Pirata: Viabilidade e MVP  
2. Endgame (High Sea Saga) \- The Kairosoft Wiki, accessed September 17, 2025, [https://kairosoft.wiki.gg/wiki/Endgame\_(High\_Sea\_Saga)](https://kairosoft.wiki.gg/wiki/Endgame_\(High_Sea_Saga\))  
3. High Sea Saga \- iOS RPG-site, accessed September 17, 2025, [https://rpg-site.com/2017/08/23/high-sea-saga/](https://rpg-site.com/2017/08/23/high-sea-saga/)  
4. High Sea Saga DX Review \- LadiesGamers, accessed September 17, 2025, [https://ladiesgamers.com/high-sea-saga-dx-review/](https://ladiesgamers.com/high-sea-saga-dx-review/)  
5. \[High Sea Saga\] My beginner's guide \+ unanswered questions : r/Kairosoft \- Reddit, accessed September 17, 2025, [https://www.reddit.com/r/Kairosoft/comments/55kg97/high\_sea\_saga\_my\_beginners\_guide\_unanswered/](https://www.reddit.com/r/Kairosoft/comments/55kg97/high_sea_saga_my_beginners_guide_unanswered/)  
6. Bumps, Heels, and Faces: Building a Wrestling Empire \- SUPERJUMP, accessed September 17, 2025, [https://www.superjumpmagazine.com/bumps-heels-and-faces-building-a-wrestling-empire/](https://www.superjumpmagazine.com/bumps-heels-and-faces-building-a-wrestling-empire/)  
7. "The weirdest wrestling game is the most realistic" \- Polygon's Pat Gill on Wrestling Empire and how it shows the wrestling industry : r/SquaredCircle \- Reddit, accessed September 17, 2025, [https://www.reddit.com/r/SquaredCircle/comments/17mj6sl/the\_weirdest\_wrestling\_game\_is\_the\_most\_realistic/](https://www.reddit.com/r/SquaredCircle/comments/17mj6sl/the_weirdest_wrestling_game_is_the_most_realistic/)  
8. Full Controls List : r/WrestlingEmpire \- Reddit, accessed September 17, 2025, [https://www.reddit.com/r/WrestlingEmpire/comments/spbiz2/full\_controls\_list/](https://www.reddit.com/r/WrestlingEmpire/comments/spbiz2/full_controls_list/)  
9. Kairosoft \- Games for Android, accessed September 17, 2025, [https://kairopark.jp/android/en/](https://kairopark.jp/android/en/)  
10. Frequently Asked Questions(High Sea Saga), accessed September 17, 2025, [http://kairopark.jp/android/en/faq/faq\_gm100.html](http://kairopark.jp/android/en/faq/faq_gm100.html)  
11. Can someone explain all stats in the game : r/WrestlingEmpire \- Reddit, accessed September 17, 2025, [https://www.reddit.com/r/WrestlingEmpire/comments/1ap3fvr/can\_someone\_explain\_all\_stats\_in\_the\_game/](https://www.reddit.com/r/WrestlingEmpire/comments/1ap3fvr/can_someone_explain_all_stats_in_the_game/)  
12. Starship Mechanic by ResonanceStudios, accessed September 17, 2025, [https://resonancestudios.itch.io/starship-mechanic](https://resonancestudios.itch.io/starship-mechanic)  
13. Starfield ship customization, building and best ships \- GamesRadar, accessed September 17, 2025, [https://www.gamesradar.com/starfield-ship-customization-building-best-builds/](https://www.gamesradar.com/starfield-ship-customization-building-best-builds/)  
14. Starfield ship building: how to customize your ride | PC Gamer, accessed September 17, 2025, [https://www.pcgamer.com/starfield-ship-building/](https://www.pcgamer.com/starfield-ship-building/)  
15. Getting started with your Third Person Game \- UFMG, accessed September 17, 2025, [https://homepages.dcc.ufmg.br/\~allonman/thirdperson/](https://homepages.dcc.ufmg.br/~allonman/thirdperson/)  
16. A Guide To Third-Person Controllers \- GameDev Academy, accessed September 17, 2025, [https://gamedevacademy.org/third-person-controller-tutorial/](https://gamedevacademy.org/third-person-controller-tutorial/)  
17. New water shader — with waves and foam affected by shoreline shape and wind \- Reddit, accessed September 17, 2025, [https://www.reddit.com/r/Unity3D/comments/1mn8fpy/new\_water\_shader\_with\_waves\_and\_foam\_affected\_by/](https://www.reddit.com/r/Unity3D/comments/1mn8fpy/new_water_shader_with_waves_and_foam_affected_by/)  
18. JiongXiaGu/LowpolyOcean: low polygon water effect working in Unity \- GitHub, accessed September 17, 2025, [https://github.com/JiongXiaGu/LowpolyOcean](https://github.com/JiongXiaGu/LowpolyOcean)  
19. Low poly pirates \- ArtStation, accessed September 17, 2025, [https://www.artstation.com/artwork/1xxGG2](https://www.artstation.com/artwork/1xxGG2)  
20. Low Poly Pirate Ship \- ArtStation, accessed September 17, 2025, [https://www.artstation.com/artwork/xYlqnm](https://www.artstation.com/artwork/xYlqnm)  
21. Low poly Pirate Ship \- ArtStation, accessed September 17, 2025, [https://www.artstation.com/artwork/dKNA3w](https://www.artstation.com/artwork/dKNA3w)  
22. Low Poly Pirate Ship \- ArtStation, accessed September 17, 2025, [https://www.artstation.com/artwork/qJRx9a](https://www.artstation.com/artwork/qJRx9a)  
23. Pure GPU Low Poly Water Simulation. You can adjust everything from specular lighting to waves and ripples. : r/Unity3D \- Reddit, accessed September 17, 2025, [https://www.reddit.com/r/Unity3D/comments/5pvqcd/pure\_gpu\_low\_poly\_water\_simulation\_you\_can\_adjust/](https://www.reddit.com/r/Unity3D/comments/5pvqcd/pure_gpu_low_poly_water_simulation_you_can_adjust/)  
24. Low poly water shader (First try with custom shader) : r/Unity3D \- Reddit, accessed September 17, 2025, [https://www.reddit.com/r/Unity3D/comments/bhnuy8/low\_poly\_water\_shader\_first\_try\_with\_custom\_shader/](https://www.reddit.com/r/Unity3D/comments/bhnuy8/low_poly_water_shader_first_try_with_custom_shader/)  
25. Blender Tutorial \- Creating a Simple Explosion Simulation \- YouTube, accessed September 17, 2025, [https://www.youtube.com/watch?v=MxfctMsd0Ck](https://www.youtube.com/watch?v=MxfctMsd0Ck)  
26. How to make Low Poly EXPLOSIONS in blender 3.1\! \- YouTube, accessed September 17, 2025, [https://www.youtube.com/watch?v=iMDlwesojWE](https://www.youtube.com/watch?v=iMDlwesojWE)  
27. Need help exploding Sydney City (How to make VFX explosion) : r/blender \- Reddit, accessed September 17, 2025, [https://www.reddit.com/r/blender/comments/1fss0la/need\_help\_exploding\_sydney\_city\_how\_to\_make\_vfx/](https://www.reddit.com/r/blender/comments/1fss0la/need_help_exploding_sydney_city_how_to_make_vfx/)  
28. Innovative Game UI \- Ethan Tal, accessed September 17, 2025, [https://www.ethantal.com/articles/innovative-game-ui](https://www.ethantal.com/articles/innovative-game-ui)  
29. 86 Pirate Game Ui Design Elements Stock Illustrations, Vectors & Clipart \- Dreamstime.com, accessed September 17, 2025, [https://www.dreamstime.com/illustration/pirate-game-ui-design-elements.html](https://www.dreamstime.com/illustration/pirate-game-ui-design-elements.html)  
30. Pirate Game UI \- thegameassetsmine, accessed September 17, 2025, [https://thegameassetsmine.com/product/pirate-game-ui/](https://thegameassetsmine.com/product/pirate-game-ui/)  
31. Pirate Game Ui illustrations \- Shutterstock, accessed September 17, 2025, [https://www.shutterstock.com/search/pirate-game-ui?image\_type=illustration](https://www.shutterstock.com/search/pirate-game-ui?image_type=illustration)  
32. Game Music Synchronisation: A Guide to Dynamic Audio Implementation \- Twine Blog, accessed September 17, 2025, [https://www.twine.net/blog/game-music-synchronisation-a-guide-to-dynamic-audio-implementation/](https://www.twine.net/blog/game-music-synchronisation-a-guide-to-dynamic-audio-implementation/)  
33. Favorite approach to Dynamic Music Systems? : r/GameAudio \- Reddit, accessed September 17, 2025, [https://www.reddit.com/r/GameAudio/comments/1j0925t/favorite\_approach\_to\_dynamic\_music\_systems/](https://www.reddit.com/r/GameAudio/comments/1j0925t/favorite_approach_to_dynamic_music_systems/)  
34. Looking for examples of dynamic music in video games : r/gamemusic \- Reddit, accessed September 17, 2025, [https://www.reddit.com/r/gamemusic/comments/ycb33i/looking\_for\_examples\_of\_dynamic\_music\_in\_video/](https://www.reddit.com/r/gamemusic/comments/ycb33i/looking_for_examples_of_dynamic_music_in_video/)  
35. Game Development, accessed September 17, 2025, [https://develop.games/](https://develop.games/)  
36. POLYGON | Pirate Pack Game Assets | Find the Unity Asset in Store \- Synty Store, accessed September 17, 2025, [https://syntystore.com/products/polygon-pirate-pack](https://syntystore.com/products/polygon-pirate-pack)  
37. Pirate Pack \- Synty POLYGON \- 477 Assets\! | 3D Historic, accessed September 17, 2025, [https://assetstore.unity.com/packages/3d/environments/historic/pirate-pack-synty-polygon-477-assets-92579](https://assetstore.unity.com/packages/3d/environments/historic/pirate-pack-synty-polygon-477-assets-92579)  
38. Pirate Captains \- Sidekick Modular Characters \- Synty Store, accessed September 17, 2025, [https://syntystore.com/products/pirate-captains-sidekick-modular-characters](https://syntystore.com/products/pirate-captains-sidekick-modular-characters)  
39. Low Poly Pirate 3D Models For Download \- TurboSquid, accessed September 17, 2025, [https://www.turbosquid.com/3d-model/low-poly/pirate](https://www.turbosquid.com/3d-model/low-poly/pirate)  
40. Low-poly Pirate 3D Models – Free & Premium Downloads \- CGTrader, accessed September 17, 2025, [https://www.cgtrader.com/low-poly-3d-models/pirate](https://www.cgtrader.com/low-poly-3d-models/pirate)  
41. Low Poly Pirate Ship | GameDev Market, accessed September 17, 2025, [https://www.gamedevmarket.net/asset/low-poly-pirate-ship](https://www.gamedevmarket.net/asset/low-poly-pirate-ship)  
42. Low-poly Pirate ship 3D Models – Free & Premium Downloads | CGTrader, accessed September 17, 2025, [https://www.cgtrader.com/low-poly-3d-models/pirate-ship](https://www.cgtrader.com/low-poly-3d-models/pirate-ship)  
43. Low Poly Pirate Ship 3D Models For Download \- TurboSquid, accessed September 17, 2025, [https://www.turbosquid.com/3d-model/low-poly/pirate-ship](https://www.turbosquid.com/3d-model/low-poly/pirate-ship)