# phskills

Repositório de skills do Claude Code criadas por Pedro. Cada subpasta é uma skill independente.

## Layout

Uma pasta por skill:

```
phskills/
├── AGENTS.md
├── install.ps1           # registra todos slash commands em ~/.claude/commands/
├── install.sh
└── <skill-name>/
    ├── SKILL.md             # frontmatter (name, description) + instruções
    ├── README.md            # doc humana de uso da skill
    ├── command.template.md  # template do slash command (com <<PHSKILLS_PATH>>)
    ├── references/          # docs longas referenciadas pela SKILL.md
    ├── scripts/             # scripts auxiliares
    └── assets/              # templates e arquivos de exemplo
```

Obrigatórios: `SKILL.md` e `command.template.md` (esse último é o que faz o install funcionar). Os demais entram quando a skill precisa.

## Instalação em outra máquina

```bash
git clone <url>
cd phskills
.\install.ps1     # Windows
./install.sh      # Linux/macOS
```

O script varre todas as subpastas, lê cada `command.template.md`, substitui o placeholder `<<PHSKILLS_PATH>>` pelo caminho absoluto onde o repositório foi clonado, e escreve em `~/.claude/commands/<skill-name>.md`. Idempotente — rode depois de cada `git pull`.

## Skills existentes

| Skill | Slash command | O que faz |
|---|---|---|
| [spring-flow-mapper](spring-flow-mapper/README.md) | `/spring-flow-mapper` | Gera fluxogramas draw.io de endpoints REST, `@KafkaListener`, `@RabbitListener`, `@Scheduled` e hooks de startup em projetos Spring Boot |

## Convenções para criar uma skill nova

1. Crie a pasta `<skill-name>/` na raiz (kebab-case, descritivo).
2. Crie `<skill-name>/SKILL.md` com frontmatter YAML:
   ```yaml
   ---
   name: <skill-name>
   description: <quando disparar essa skill — escreva pensando em "quando usar", inclua sinônimos e gatilhos>
   ---
   ```
3. Estruture o `SKILL.md` em seções claras: "O que faz", "Quando usar", "Workflow" (passos numerados), "Princípios", "Recursos".
4. Coloque docs longas em `references/` e linke a partir da SKILL.md em vez de inflar o arquivo principal.
5. Scripts auxiliares vão em `scripts/`; assets imutáveis (templates, exemplos) em `assets/`.
6. Crie `<skill-name>/command.template.md` — o template do slash command. Use `<<PHSKILLS_PATH>>` como placeholder para o caminho absoluto do repo. Ver [spring-flow-mapper/command.template.md](spring-flow-mapper/command.template.md) como referência.
7. Rode `.\install.ps1` (ou `./install.sh`) para registrar o novo slash command.
8. Adicione a skill na tabela "Skills existentes" acima.

## Empacotamento

Para distribuir uma skill, zipar a pasta inteira: `zip -r <skill-name>.zip <skill-name>/`. Não comitar o zip — é artefato de release, não fonte.
