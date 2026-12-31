// # Glossary. Glossário.

#import "../components.typ": *


// ## Abbreviations. Abreviaturas.

#let abbreviation_entries = (
  (
    key: "abnt",
    group: "Normatização",
    short: "ABNT",
    long: "Associação Brasileira de Normas Técnicas",
  ),
  (
    key: "bi",
    group: "Computação",
    short: "BI",
    long: [#foreign_language[Business Intelligence]],
    description: "Em português, Inteligência de Negócios.",
  ),
  (
    key: "ia",
    group: "Computação",
    short: "IA",
    long: "Inteligência Artificial",
  ),
  (
    key: "ibge",
    group: "Normatização",
    short: "IBGE",
    long: "Instituto Brasileiro de Geografia e Estatística",
  ),
  (
    key: "mcts",
    group: "Computação",
    short: "MCTS",
    long: "busca em árvore de Monte Carlo",
  ),
  (
    key: "nbr",
    group: "Normatização",
    short: "NBR",
    plural: "NBRs",
    long: "Norma Brasileira",
    longplural: "Normas Brasileiras",
  ),
  (
    key: "resnet",
    group: "Computação",
    short: "ResNet",
    plural: "ResNets",
    long: "rede neural residual",
    longplural: "redes neurais residuais",
  ),
  (
    key: "uct",
    group: "Computação",
    short: "UCT",
    long: "limite superior de confiança aplicado a árvores",
    longplural: "limites superiores de confiança aplicados a árvores",
    custom: foreign_language[Upper Confidence bounds applied to Trees],
  ),
)


// ## Glossary. Glossário.

#let glossary_entries = (
  (
    key: "alphazero",
    group: "Computação",
    short: foreign_language[AlphaZero],
    description: [Algoritmo de autoaprendizado por reforço que combina @mcts e @resnet:pl profundas para dominar jogos de tabuleiro, desenvolvido pelo laboratório Google DeepMind @silver:2018:general_reinforcement_learning_algorithm.],
  ),
  (
    key: "aprendizado_de_máquina",
    group: "Computação",
    short: [aprendizado de máquina],
    custom: foreign_language[machine learning],
    description: [Em inglês, #foreign_language[machine learning].
      Área da @ia que desenvolve algoritmos capazes de aprender padrões a partir de dados sem programação explícita, melhorando seu desempenho através da experiência @geeksforgeeks:2025:machine_learning_algorithms.],
  ),
  (
    key: "aproveitamento",
    group: "Computação",
    short: [aproveitamento],
    plural: [aproveitamentos],
    custom: [exploitation],
    description: [Em inglês, #foreign_language[exploitation].
      Componente do critério @uct na @mcts que favorece nós com maior valor médio estimado, aproveitando recompensas já observadas para guiar a seleção @kocsis:2006:bandit_based_mcts_planning.],
  ),
  (
    key: "casa",
    group: "Jogos",
    short: "casa",
    plural: "casas",
    custom: foreign_language[slot],
    description: [Em inglês, #foreign_language[slot].
      Unidade discreta que compõe o tabuleiro e pode conter peças ou recursos.],
  ),
  (
    key: "estado",
    group: "Jogos",
    short: "estado",
    plural: "estados",
    custom: foreign_language[state],
    description: [Em inglês, #foreign_language[state].
      Representação completa da situação do @jogo em um instante, incluindo o conteúdo das @casa:pl, os recursos, a @pontuacao dos @jogador:pl e demais condições vigentes.],
  ),
  (
    key: "exploração",
    group: "Computação",
    short: [exploração],
    plural: [explorações],
    custom: foreign_language[exploration],
    description: [Em inglês #foreign_language[exploration].
      Componente do critério @uct na @mcts que prioriza nós pouco visitados, ampliando a busca e evitando convergir cedo demais @kocsis:2006:bandit_based_mcts_planning.],
  ),
  (
    key: "firewall",
    group: "Computação",
    short: "firewall",
    description: "Dispositivo de segurança de rede que monitora e controla o tráfego de entrada e saída com base em regras de segurança predefinidas.",
  ),
  (
    key: "fitness",
    group: "Computação",
    short: foreign_language[fitness],
    plural: foreign_language[fitnesses],
    custom: [avaliação],
    description: [Em português, avaliação.
      Métrica que quantifica a qualidade de uma solução em relação aos objetivos, atribuindo um valor numérico que orienta a tomada de decisão ou o processo de aprendizado.],
  ),
  (
    key: "jogador",
    group: "Jogos",
    short: "jogador",
    plural: "jogadores",
    custom: foreign_language[player],
    description: [Em inglês, #foreign_language[player].
      Participante que toma decisões e executa @movimento:pl conforme as regras do @jogo.],
  ),
  (
    key: "jogo",
    group: "Jogos",
    short: "jogo",
    plural: "jogos",
    custom: foreign_language[game],
    description: [Em inglês, #foreign_language[game].
      Sistema de regras que define objetivos, @jogador:pl, @movimento:pl e condições de vitória ou encerramento @suits:1967:what_is_a_game.],
  ),
  (
    key: "movimento",
    group: "Jogos",
    short: "movimento",
    plural: "movimentos",
    custom: foreign_language[move],
    description: [Em inglês, #foreign_language[move].
      Ação tomada a partir de um @estado que altera as condições atuais, levando a um novo @estado.],
  ),
  (
    key: "partida",
    group: "Jogos",
    short: "partida",
    plural: "partidas",
    custom: foreign_language[match],
    description: [Em inglês, #foreign_language[match].
      Sessão completa do @jogo, iniciando nas condições iniciais e terminando quando uma condição de fim é atingida.],
  ),
  (
    key: "pontuacao",
    group: "Jogos",
    short: "pontuação",
    plural: "pontuações",
    custom: foreign_language[score],
    description: [Em inglês, #foreign_language[score].
      Valor que indica o desempenho de um @jogador segundo as regras do @jogo.],
  ),
  (
    key: "rede_neural",
    group: "Computação",
    short: "rede neural",
    plural: "redes neurais",
    custom: foreign_language[neural network],
    description: [Em inglês, #foreign_language[neural network].
      Modelo computacional composto por camadas de unidades interligadas que aprendem padrões em dados por meio de ajustes de pesos @li:2022:survey_convolutional_neural_networks.],
  ),
)


// ## Symbols. Símbolos.

#let symbol_entries = (
  (
    key: "emptyset",
    short: $#sym.emptyset$,
    long: "Conjunto vazio",
    description: "Conjunto que não contém nenhum elemento.",
  ),
)


#let all_glossary_entries = (
  ..abbreviation_entries,
  ..glossary_entries,
  ..symbol_entries,
)
