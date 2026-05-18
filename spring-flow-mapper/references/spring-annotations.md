# Anotações Spring a procurar

Use ripgrep ou grep para localizar cada uma. Sempre busque também o import correspondente para evitar falsos positivos com anotações de outros frameworks.

## Endpoints REST

Classes:
- `@RestController`
- `@Controller` (combinado com `@ResponseBody` em métodos ou retorno de `ResponseEntity`)

Métodos:
- `@RequestMapping`
- `@GetMapping`
- `@PostMapping`
- `@PutMapping`
- `@PatchMapping`
- `@DeleteMapping`

Path base: ao montar o path final, concatene `@RequestMapping` da classe com o `@XxxMapping` do método.

### Padrão interface + impl

Muitos projetos seguem o padrão de declarar paths/verbos numa **interface** (geralmente em `controller/interfaces/`, `api/` ou `controller/spec/`) e a lógica no `XxxImpl` que implementa essa interface:

```java
// interface — carrega @RequestMapping / @GetMapping / @PostMapping / ...
@RequestMapping("/api/x")
public interface XxxController { @GetMapping("/y") ResponseEntity<...> metodo(); }

// impl — carrega @RestController e a lógica
@RestController
public class XxxControllerImpl implements XxxController { @Override public ResponseEntity<...> metodo() {...} }
```

Implicações para o inventário:
- Buscar `@RestController` **não** encontra os paths — eles estão na interface.
- Sempre rodar a busca de `@XxxMapping` no diretório `src/main/java` inteiro (não filtrar por classes com `@RestController`).
- Casar interface ↔ impl: para cada arquivo com `@RestController`, identificar o `implements XxxController` e ler a interface para extrair paths e verbos.
- **Convenção de nomeação dos arquivos `.drawio`:** usar o nome da interface (sem o sufixo `Impl`), ex.: `DocumentosController.drawio` — não `DocumentosControllerImpl.drawio`.

Comando útil:
```bash
rg -l '@(RestController|Controller)\b' --type java
rg -n '@(Get|Post|Put|Patch|Delete|Request)Mapping' --type java
rg -n 'implements\s+\w+Controller' --type java   # casar Impl ↔ interface
```

## Kafka Consumers

- `@KafkaListener` — o caso mais comum
- `@RetryableTopic` — frequentemente acompanha o listener, capturar como metadado de retry

Atenção a:
- `topics = "..."` ou `topics = { "...", "..." }`
- `topicPattern = "..."` (regex)
- `groupId = "..."`
- `containerFactory = "..."` (pode indicar config customizada de retry/DLT)

Comando útil:
```bash
rg -n '@KafkaListener' --type java -A 3
```

## RabbitMQ Consumers

- `@RabbitListener` — anotado em método ou classe
- `@RabbitHandler` — usado em classes com `@RabbitListener` na classe e múltiplos handlers por tipo

Atenção a:
- `queues = "..."` / `queues = { "...", "..." }` — pode ser SpEL: `queues = "#{@rabbitMQConfig.getQueueX()}"`
- `bindings = @QueueBinding(...)` — declaração inline de fila/exchange/routing key
- `ackMode = "MANUAL" | "AUTO"` — manual ack significa que o método recebe `Channel` e chama `basicAck`/`basicNack` explicitamente
- `containerFactory = "..."` — pode indicar concorrência customizada, retry, DLQ
- Classes auxiliares: `RabbitMQConfig` (declara filas/exchanges), `RabbitTemplate` (publicação), `@EnableRabbit` (habilita listeners)

DLQ / retry: em RabbitMQ é comum ver filas separadas `xxx-dlq` declaradas em config e tratamento de `nack(false)` para descartar para DLQ. Mencione no diagrama se o método faz ack manual.

Comando útil:
```bash
rg -n '@RabbitListener' --type java -A 4
```

## Schedulers

- `@Scheduled`

Atenção ao parâmetro usado:
- `cron = "..."` — expressão cron
- `fixedDelay = ...` / `fixedDelayString = "..."`
- `fixedRate = ...` / `fixedRateString = "..."`
- `initialDelay = ...`

Para a skill funcionar, a classe da Spring config também precisa ter `@EnableScheduling` em algum lugar — mencione no README se não encontrar.

**Metadados de coordenação distribuída:**
- `@SchedulerLock(name = "...", lockAtLeastFor, lockAtMostFor)` (ShedLock) — usado para que apenas uma instância execute o job em ambientes com múltiplas réplicas. Capture o `name` e os tempos como metadado no nó de entrada do diagrama (ex: `cron 0 0 1 * * *  •  @SchedulerLock("nome", 5m–30m)`).
- `@Transactional` no método agendado — anotar no nó de entrada também.

Comando útil:
```bash
rg -n '@Scheduled' --type java -A 1
rg -n '@SchedulerLock' --type java -A 1
```

## Outros pontos de entrada de startup

Métodos disparados **uma vez** no ciclo de vida da aplicação também são pontos de entrada do sistema e devem entrar no inventário (tipo `STARTUP`):

- `@EventListener(ApplicationReadyEvent.class)` — roda quando a aplicação termina de subir
- `@EventListener(ContextRefreshedEvent.class)` — roda em cada refresh do contexto
- `@PostConstruct` — roda após injeção de dependências do bean (cuidado: usado também para inicializações triviais; só incluir se faz I/O, publicação em mensageria ou trabalho de domínio)
- Beans implementando `CommandLineRunner` ou `ApplicationRunner`

Comando útil:
```bash
rg -n '@EventListener\(.*Application(Ready|Started)Event' --type java -A 2
rg -n 'implements\s+(CommandLineRunner|ApplicationRunner)' --type java
```

Mesmas regras de rastreio dos schedulers: capturar `@SchedulerLock` e `@Transactional` se presentes.

## Falsos positivos comuns

- `@Scheduled` da `jakarta.enterprise.concurrent` (não é Spring)
- `@KafkaListener` / `@RabbitListener` de bibliotecas customizadas — confira o import
- `@RequestMapping` em classes abstratas pai — o path pode estar definido só na subclasse
- `@FeignClient` que usa `@GetMapping` / `@PostMapping` — é cliente HTTP **outbound** (chamada externa), não controller. Identifique pela anotação `@FeignClient` na classe/interface e exclua do inventário REST. No diagrama dos endpoints que **chamam** esse Feign client, represente como nó "External" (laranja).
