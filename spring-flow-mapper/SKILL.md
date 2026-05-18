---
name: spring-flow-mapper
description: Analisa projetos Java Spring Boot existentes e gera fluxogramas no formato draw.io (.drawio XML) para cada endpoint REST, Kafka consumer, RabbitMQ consumer e scheduler encontrado. Use sempre que o usuário pedir para "mapear", "documentar", "entender", "visualizar" ou "fazer um diagrama" de um projeto Spring Boot, microserviço Java, API REST, controller, listener, @KafkaListener, @RabbitListener ou @Scheduled — mesmo que não mencione "draw.io" ou "fluxograma" explicitamente. Também dispara quando o usuário quer revisar o que um serviço Spring faz, descobrir endpoints existentes, ou gerar documentação visual de fluxos a partir do código-fonte. Cobre Spring Boot, Spring MVC, Spring Kafka, Spring AMQP/RabbitMQ e Spring Scheduling.
---

# Spring Flow Mapper

Skill para analisar projetos Java Spring Boot e gerar fluxogramas draw.io documentando o que cada ponto de entrada do sistema faz na prática.

## O que esta skill faz

Dado um projeto Spring Boot (ou um diretório dele), a skill:

1. Identifica os pontos de entrada: endpoints REST, Kafka consumers, RabbitMQ consumers e schedulers.
2. Para cada ponto de entrada, segue a cadeia de chamadas (controller/listener → service → repository/cliente externo/produtor de mensageria) com foco em **fluxo macro mais branches importantes** (if/else relevantes, try/catch, retries, validações de negócio).
3. Gera arquivos `.drawio` (XML compatível com draw.io / diagrams.net), **agrupados por controller ou listener** — ou seja, um arquivo por classe de entrada, contendo um fluxograma por método de entrada (uma página/aba por método dentro do mesmo arquivo).

A skill não tenta documentar 100% do código — o objetivo é dar uma visão clara de "o que esse endpoint/consumer faz" em um nível que sirva para revisão, onboarding e documentação.

## Quando usar

Dispare esta skill em qualquer um destes casos:

- "Analise este projeto Spring Boot e me dê os fluxos"
- "O que esse microserviço faz?"
- "Gere um fluxograma dos endpoints / dos consumers Kafka"
- "Documenta o fluxo desse controller"
- "Quero entender o que esse @KafkaListener / @RabbitListener faz"
- "Mapeie os schedulers desse serviço"
- Qualquer pedido de visualização ou documentação de fluxo a partir de código Java/Spring

## Workflow

Execute os passos abaixo na ordem. Não pule a fase de inventário — gerar fluxogramas sem antes catalogar os pontos de entrada quase sempre leva a omissões.

### Passo 1 — Localizar a raiz do projeto

Confirme com o usuário onde está o projeto. Procure por marcadores típicos:

- `pom.xml` ou `build.gradle` / `build.gradle.kts` na raiz
- Diretório `src/main/java/...`
- Uma classe com `@SpringBootApplication`

Se houver múltiplos módulos (multi-module Maven/Gradle), pergunte ao usuário se ele quer analisar todos ou apenas um.

### Passo 2 — Inventariar pontos de entrada

Faça uma varredura para listar **tudo** que vai virar fluxograma antes de gerar qualquer um. Use ripgrep (ou grep recursivo) procurando pelas anotações de gatilho. Veja `references/spring-annotations.md` para a lista completa de anotações por categoria.

Para cada ponto de entrada encontrado, registre:

- Classe (FQN — fully qualified name)
- Método
- Tipo (REST | KAFKA | RABBIT | SCHEDULED | STARTUP)
- Metadados relevantes:
  - REST: verbo HTTP, path completo (incluindo path base do `@RequestMapping` na classe — ver `references/spring-annotations.md` para o padrão interface+impl)
  - KAFKA: tópico(s), groupId
  - RABBIT: queue(s), ackMode, containerFactory (se houver)
  - SCHEDULED: cron / fixedDelay / fixedRate, mais `@SchedulerLock` (ShedLock) e `@Transactional` se presentes
  - STARTUP: tipo do gatilho (`ApplicationReadyEvent`, `@PostConstruct`, `CommandLineRunner`, ...)

Apresente o inventário ao usuário em uma tabela e **deixe-o escolher exatamente o que vai virar diagrama**. Não assuma "tudo" sem perguntar.

Como perguntar:

- Se o harness suporta seleção interativa multi-select (ex.: `AskUserQuestion` do Claude Code), prefira esse formato. Ofereça opções por **classe** (1 opção = 1 controller/listener/scheduler), com "Todos" como primeira opção marcada como `(Recommended)`. Para projetos com >15 entry points, agrupe também por tipo (REST / RABBIT / SCHEDULED / STARTUP) e ofereça pré-seleções tipo "Só os controllers REST".
- Se o harness não suporta multi-select, apresente a tabela numerada e peça em texto: *"Quais quer incluir? Responda com 'todos' ou os números separados por vírgula."*

Inclua na pergunta as informações que ajudam a decidir:
- Path / queue / cron
- Para REST: número de endpoints por classe
- Para STARTUP: o gatilho exato (`ApplicationReadyEvent`, `@PostConstruct`, etc.)

Só prossiga para o Passo 3 com a lista confirmada pelo usuário.

### Passo 3 — Rastrear o fluxo de cada ponto de entrada

Para cada método de entrada confirmado, faça o rastreio em **profundidade controlada**: siga as chamadas a métodos próprios do projeto, mas não desça em métodos de bibliotecas ou utilitários triviais (getters, builders, mappers simples).

Capture, em ordem de aparição no código:

1. **Validações de entrada** (anotações `@Valid`, ifs com `throw`, verificações de pré-condição) — uma caixa por validação que dispara exceção
2. **Chamadas a services próprios** do projeto — **uma caixa por chamada**, mesmo que sequenciais
3. **Chamadas a repositories** (JPA, JdbcTemplate, MongoTemplate) — uma caixa por query
4. **Clientes externos** (RestTemplate, WebClient, Feign, gRPC stubs)
5. **Publicações em Kafka / RabbitMQ** (KafkaTemplate.send, RabbitTemplate.convertAndSend) e **ack/nack manual** em consumers
6. **Branches de decisão importantes**: `if/else` que mudam o fluxo de negócio (não `if (x == null) return null` triviais)
7. **Tratamento de erro**: blocos `try/catch` onde o catch faz algo distinto (não apenas relançar)
8. **Retries**: anotações `@Retryable`, configurações de retry de Kafka/Resilience4j
9. **Retorno**: o que é devolvido (status HTTP, ack, commit do offset)

**Regra de decomposição (importante):** cada chamada que aparece no corpo do método de entrada é seu próprio nó. Se o entry method chama `prepararArquivos()` → `filtrarDuplicatas()` → `iniciar()`, são **3 caixas** em sequência, não 1 caixa com 3 bullets dentro. Só represente como nó único quando você está descendo dentro de um service e ele tem helpers internos triviais.

**Onde parar a descida:** não decomponha helpers privados de um service além do entry. Se `xService.foo()` chama 8 métodos privados sem branch externo, é 1 caixa só na perspectiva do diagrama do entry. Para detalhar o `foo`, gere um diagrama separado se for relevante.

Ver `references/flowchart-best-practices.md` para a regra completa de decomposição, convenção de labels (nome técnico + descrição curta em PT-BR), e exemplos de paralelo vs sequencial.

### Passo 4 — Gerar os arquivos draw.io

Gere **um arquivo `.drawio` por controller ou listener** (não por método). Dentro do arquivo, cada método de entrada vira uma página separada (o draw.io chama de "diagram" dentro do `mxfile`).

Nome do arquivo: `<NomeDaClasse>.drawio` (ex: `OrderController.drawio`, `PaymentEventsListener.drawio`). Para classes que seguem o padrão interface+impl, use o nome da interface (ex.: `OrderController.drawio`, não `OrderControllerImpl.drawio`).

**Convenção "lógica comum":** quando múltiplos pontos de entrada da mesma classe delegam para um método privado/protegido compartilhado (ex.: dois `@RabbitListener` chamando `processarInterno(...)`, ou `processarStartup`/`processarAgendado` chamando o mesmo método utilitário), gere uma aba adicional chamada `<nomeDoMetodo> (lógica comum)` com o fluxo detalhado. Nas abas dos entry points, mostre apenas a delegação e referencie a aba comum em uma nota lateral. Isso evita duplicar o mesmo fluxo em N abas.

Use o template e a convenção de shapes descrita em `references/drawio-template.md`. **Sempre consulte essa referência antes de gerar XML** — escrever XML de draw.io na mão sem o template leva a arquivos que abrem quebrados.

**Layout sem overlap:** siga estritamente as constantes (`MAIN_X`, `LEFT_X`, `RIGHT_X`, `GAP_Y`, alturas por número de linhas) da seção "Layout — math para não ter overlap" em `drawio-template.md`. Calcule `y_next = y_atual + altura_atual + GAP_Y` cumulativamente para cada nó. Ajuste `pageHeight` para `y_cursor_final + 100` antes de fechar o XML.

**Regras de fluxograma:** aplique também as regras universais em `references/flowchart-best-practices.md` — direção top-down, labels nos branches, erros com borda tracejada off-side, verbo no início das descrições, um nó por passo lógico.

Convenção de cores (já no template):

- 🟢 Verde — ponto de entrada (endpoint/listener/scheduler)
- 🔵 Azul — chamada a service ou método próprio
- 🟣 Roxo — repositório / acesso a banco
- 🟠 Laranja — chamada externa (HTTP, gRPC)
- 🔴 Vermelho — publicação em Kafka / RabbitMQ / efeito colateral relevante (incluindo ack/nack manual)
- 🟡 Amarelo — branch de decisão (losango)
- ⚫ Cinza — retorno / fim
- ❗ Borda vermelha — tratamento de erro

### Passo 5 — Salvar e apresentar

Pergunte ao usuário onde salvar os diagramas. Sugira como default uma pasta dentro do projeto analisado, ex: `<raiz-do-projeto>/docs/flow-diagrams/`. Crie a pasta se não existir.

Salve um arquivo `.drawio` por controller/listener (nome = `<NomeDaClasse>.drawio`) e gere também um `README.md` no mesmo diretório listando:

- Tabela de pontos de entrada encontrados (a mesma do passo 2)
- Como abrir os arquivos (https://app.diagrams.net → File → Open, ou extensão Draw.io Integration no VSCode)
- Notas sobre fluxos ambíguos (ver `references/ambiguity-handling.md`)

Ao final, liste para o usuário os caminhos dos arquivos gerados.

## Princípios

**Prefira fidelidade ao código sobre completude.** É melhor um fluxograma com 6 caixas corretas do que um com 15 onde metade é inferência. Se um trecho está ambíguo (ex: chamada dinâmica, reflection, `ApplicationEventPublisher` sem listener óbvio), marque como `?` no diagrama e liste no README.

**Não invente comportamento.** Se o código não trata um erro explicitamente, não desenhe um bloco "Tratar erro". O diagrama deve refletir o que está escrito, não o que deveria estar.

**Macro primeiro, detalhe sob demanda.** Se o usuário pedir mais profundidade depois, refine. Não tente acertar de primeira no nível mais detalhado possível.

## Recursos

- `references/spring-annotations.md` — Lista de anotações a procurar por categoria (REST, Kafka, Rabbit, Scheduled, Startup, com falsos positivos comuns)
- `references/drawio-template.md` — Template XML do draw.io com shapes, cores e **math de layout** (constantes e fórmulas para não ter overlap)
- `references/flowchart-best-practices.md` — Regras universais de fluxograma: decomposição em 1 nó por passo, convenção de labels (apenas descrição amigável em PT-BR, sem nome de método), sequencial vs paralelo, anti-padrões
- `references/ambiguity-handling.md` — Como lidar com casos onde o fluxo não é óbvio
- `scripts/scan_entrypoints.sh` — Script auxiliar para inventário rápido com ripgrep
- `assets/template.drawio` — Arquivo .drawio vazio com os estilos já definidos, use como ponto de partida
