---
description: Gera fluxogramas draw.io de endpoints REST / Kafka / Rabbit / schedulers de um projeto Spring Boot
---

Você vai executar a skill **spring-flow-mapper**, localizada em `<<PHSKILLS_PATH>>/spring-flow-mapper/`.

## Como proceder

1. Leia o arquivo de instruções principal da skill:
   - `<<PHSKILLS_PATH>>/spring-flow-mapper/SKILL.md`

2. Siga rigorosamente o workflow descrito (Passos 1 a 5). Quando o `SKILL.md` referenciar arquivos de `references/`, leia-os antes de aplicar:
   - `<<PHSKILLS_PATH>>/spring-flow-mapper/references/spring-annotations.md` — antes do Passo 2 (inventário)
   - `<<PHSKILLS_PATH>>/spring-flow-mapper/references/flowchart-best-practices.md` — antes do Passo 3 (rastreio) e Passo 4 (geração)
   - `<<PHSKILLS_PATH>>/spring-flow-mapper/references/drawio-template.md` — obrigatório antes de gerar XML (estilos + math de layout)
   - `<<PHSKILLS_PATH>>/spring-flow-mapper/references/ambiguity-handling.md` — quando o fluxo não for óbvio

3. **Argumento do usuário** (caminho do projeto Spring Boot a analisar): `$ARGUMENTS`

   - Se `$ARGUMENTS` estiver vazio ou não for um caminho válido, **pergunte ao usuário** o caminho do projeto antes de começar o Passo 1.
   - Se for um caminho válido, comece pelo Passo 1 usando esse caminho como raiz a confirmar.

4. Não pule o Passo 2 (apresentar inventário + perguntar quais incluir). Mesmo se o usuário disser "todos" depois, a confirmação explícita evita retrabalho.

5. Ao final, liste para o usuário os caminhos dos arquivos `.drawio` gerados e do `README.md` de saída.
