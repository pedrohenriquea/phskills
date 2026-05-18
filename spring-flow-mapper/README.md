# spring-flow-mapper

Skill do Claude Code que gera fluxogramas `.drawio` documentando endpoints REST, `@KafkaListener`, `@RabbitListener`, `@Scheduled` e hooks de startup de projetos Spring Boot.

## Instalar

```bash
git clone https://github.com/pedrohenriquea/phskills
cd phskills
.\install.ps1     # Windows
./install.sh      # Linux/macOS
```

Reinicie o Claude Code para o autocomplete pegar o comando.

## Usar

```
/spring-flow-mapper <caminho-do-projeto>
```

Sem argumento, a skill pergunta o caminho.

Fluxo:

1. Skill inventaria os pontos de entrada do projeto e apresenta uma tabela
2. Você escolhe quais incluir nos diagramas
3. Você indica onde salvar (padrão: `<projeto>/docs/flow-diagrams/`)
4. Skill gera um `.drawio` por classe (uma aba por método) + um `README.md` no diretório de saída

Para regenerar após mudar o código, basta rodar o comando de novo — sobrescreve.

## Abrir os `.drawio`

- VSCode: extensão *Draw.io Integration* (`hediet.vscode-drawio`)
- Web: https://app.diagrams.net → File → Open

## Referência

- [SKILL.md](SKILL.md) — workflow técnico que o Claude segue
- [references/](references/) — anotações Spring suportadas, layout, regras de fluxograma, ambiguidades
