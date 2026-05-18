# Boas práticas de fluxograma

Regras universais para os diagramas gerados pela skill — aplique sempre, independente do tipo de entry point.

## Regras gerais

1. **Direção única**: fluxo sempre top-down. Setas apontam para baixo no caminho feliz. Branches saem para os lados, depois descem.
2. **Um nó por passo lógico**: nunca empacote múltiplas operações em uma única caixa. Cada chamada a service, cada query, cada publicação, cada validação importante é sua própria caixa. Ver "Decomposição" abaixo.
3. **Início e fim claros**: 1 ponto de entrada (caixa verde) por diagrama. 1 ou mais pontos de fim (elipse cinza) — não deixe nó "solto".
4. **Decisões binárias com labels**: todo losango tem 2 setas saindo, **ambas com label** ("sim"/"não", "ok"/"erro", "achou"/"vazio", "200"/"4xx"). Sem label, o leitor adivinha.
5. **Setas não cruzam**: se cruzaram, o layout está errado. Geralmente um branch está no lado oposto ao que deveria. Inverta posições.
6. **Erros visualmente distintos**: caixas de `catch`/`throw`/erro com borda vermelha tracejada (`strokeColor=#b85450;dashed=1;strokeWidth=2`), posicionadas off-side (esquerda) com seta tracejada vindo da operação que falha.
7. **Verbo primeiro em descrições**: "Validar entrada", "Buscar documento", "Publicar evento" — não "validação", "documento", "evento". Use 3ª pessoa do presente para descrições ("Cria registro", "Filtra duplicados").

## Decomposição: um nó por passo lógico

**Errado** — empacota 3 operações sequenciais numa caixa só:
```
┌─────────────────────────────────────────────┐
│ Prepara arquivos                            │
│ + Remove duplicados                         │
│ + Cria registro de processamento            │
└─────────────────────────────────────────────┘
```

**Certo** — uma caixa por chamada, label PT-BR curto:
```
┌────────────────────────────┐
│ Prepara arquivos enviados  │
└──────────────┬─────────────┘
               ▼
┌────────────────────────────────┐
│ Remove duplicados              │
└──────────────┬─────────────────┘
               ▼
┌──────────────────────────────────┐
│ Cria registro de processamento   │
└──────────────────────────────────┘
```

**Regra prática**: se você consegue ler o passo em voz alta como "primeiro X, depois Y, depois Z" — são 3 caixas, não 1. O único caso em que **bundle** é aceitável é quando os passos são triviais e inseparáveis logicamente (ex.: "log.info + MDC.put").

### Onde parar a decomposição

- ✅ **Decomponha**: chamadas a services, repositories, clientes externos, publicações em mensageria, branches de negócio, validações que disparam exceção.
- ❌ **Não decomponha**: helpers internos de um service (se `xService.foo()` chama 8 métodos privados sem branch externo, é 1 caixa "xService.foo"). Builders, mappers, conversores triviais. Getters/setters.

A pergunta é: *"esse passo é parte da história que estamos contando, ou é detalhe de implementação?"*

## Convenção de labels

Cada nó tem **apenas a descrição amigável em PT-BR**. O nome técnico do método **não** entra no label — fica implícito pela cor + posição da caixa no fluxo, e (opcionalmente) num tooltip.

Regras da descrição:
- Frase curta (≤5 palavras quando possível)
- Verbo no início, presente do indicativo, 3ª pessoa
- Foco no efeito de domínio, não no nome técnico

Exemplos:

| Tipo de caixa | Label (apenas PT-BR) |
|---|---|
| Validação | `Valida payload` |
| Service call | `Busca usuário` |
| Repo call | `Conta páginas por status` |
| Publicação Kafka/Rabbit | `Publica evento de pedido` |
| Chamada externa | `Chama serviço de pagamento` |
| Ack manual | `Confirma consumo` |
| Throw / catch | `Aborta com erro de negócio` |

### Caixas especiais (mantêm contrato técnico)

Algumas caixas têm informação de contrato que **não é nome de método** e deve permanecer:

- **Entrada (verde)**: `VERB /path` (REST), `queue=...` (Rabbit/Kafka), `cron=...` (scheduled) — em uma linha; descrição PT-BR opcional em segunda linha. **Não** inclua `@Bulkhead`, `@Transactional`, etc. no label (use tooltip se quiser).
- **Fim (cinza/elipse)**: o que é devolvido — `200 OK + ProcessamentoResponse`, `ack`, `commit offset`. Não é nome de método, é contrato de retorno.
- **Decisão (losango)**: a pergunta em PT-BR, ex.: `Total de arquivos == 0?`. Sem nome de método.
- **Erro (borda tracejada)**: ação de erro + tipo de exceção, ex.: `Aborta: BusinessException` + `Transação duplicada`. O nome da exceção é o contrato, não método.

### Tooltip opcional para rastreabilidade

Se quiser preservar o nome técnico do método para referência futura sem poluir o desenho, use o atributo `tooltip` na célula (aparece ao passar o mouse):

```xml
<mxCell ... value="Cria registro de processamento" tooltip="processamentoService.iniciarProcessamento(...)" ...>
```

Não é obrigatório — só inclua se for ajudar quem for ler depois.

## Sequencial vs paralelo

Java síncrono é quase sempre sequencial. Quando aparece paralelismo:

- `CompletableFuture.allOf(...)`, `parallelStream`, `@Async` em métodos chamados
- `kafkaTemplate.send(...).addCallback(...)` (não bloqueia)
- Mensageria fire-and-forget

Para representar **paralelo**: desenhe um nó "fork" (barra horizontal cinza fina) seguido das tarefas em colunas paralelas e um "join" (outra barra) se houver sincronização:

```
            ┌───────────────┐
            │  fork (barra) │
            └──┬─────────┬──┘
               │         │
        ┌──────▼───┐ ┌───▼──────┐
        │ tarefaA  │ │ tarefaB  │
        └──────┬───┘ └───┬──────┘
               │         │
            ┌──▼─────────▼──┐
            │  join (barra) │
            └───────────────┘
```

Estilo da barra de fork/join:
```
shape=mxgraph.flowchart.parallel_mode;fillColor=#666666;strokeColor=#666666;
```

Se não há `join` (fire-and-forget), omita a barra inferior e termine cada coluna com seu próprio nó de fim.

## Anti-padrões frequentes

| Anti-padrão | Como evitar |
|---|---|
| Caixa "fazer X, Y e Z" | Divida em 3 caixas |
| "Validações" como uma caixa só | Cada validação que dispara exceção é seu losango ou caixa |
| Comentário longo dentro do nó | Use um shape de nota lateral (`shape=note` ou texto com fonte menor) |
| Múltiplos `if` aninhados em uma caixa | Cada `if` que muda o fluxo de negócio vira um losango |
| Caixas se sobrepondo | Ver `drawio-template.md` § "Layout — math para não ter overlap" |
| Branches "sim/não" sem label | Adicione `value="sim"` / `value="não"` na própria edge |
| Catch que apenas relança sem ação | Não desenhe — não é fluxo, é noise |
| Retorno sem mostrar o que retorna | Always: `return 200 + Body`, `return SseEmitter`, `ack`, etc. |
