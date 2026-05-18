# Lidando com ambiguidades

Código real raramente é linear. Quando o fluxo não estiver óbvio, **não invente** — represente a incerteza no diagrama e liste no README.

## Casos comuns

### Polimorfismo / interfaces
Service injetado por interface com múltiplas implementações: represente como um único nó "ServiceX.metodo() *" e adicione nota no README listando as implementações encontradas.

### Eventos Spring (`ApplicationEventPublisher`)
Publicação de evento via `publishEvent(...)`: desenhe como nó "Publish event: NomeEvento" e no README liste os `@EventListener` / `@TransactionalEventListener` que escutam esse tipo.

### Aspectos (AOP)
Anotações como `@Transactional`, `@Cacheable`, `@Async`, `@Retryable` mudam o comportamento sem chamada explícita. Adicione como um nó decorador antes da entrada principal, com label do tipo "[@Transactional]".

### Reflection / chamadas dinâmicas
Se não der pra resolver estaticamente: caixa com `?` e nota no README. Não tente adivinhar.

### Múltiplos tópicos em um `@KafkaListener`
Se `topics = {"t1", "t2"}`, gere um único diagrama mas anote no nó de entrada que ele consome de ambos.

### Tratamento global (`@ControllerAdvice`)
Erros lançados podem ser pegos por um handler global. Se o controller não trata, desenhe a exceção saindo para um nó "Global handler (@ControllerAdvice)" e cite no README qual classe trata.

## Convenções no diagrama

- Caixa com `?` no label = comportamento não resolvido
- Borda tracejada = inferência (não tem chamada direta no código)
- Nota lateral (shape de texto) = explicação curta de algo não óbvio

## Convenção no README

Para cada ambiguidade, adicione uma linha na seção "Notas":
- `OrderController.createOrder` → "Service injetado por interface OrderService; duas implementações encontradas: DefaultOrderService, MockOrderService"
