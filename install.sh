#!/usr/bin/env bash
# install.sh — registra todas as skills do repositório como slash commands no Claude Code.
#
# Uso: ./install.sh
#
# Para cada subdiretório que contém um arquivo `command.template.md`, este script:
#   1. Lê o template
#   2. Substitui o placeholder <<PHSKILLS_PATH>> pelo caminho absoluto deste repositório
#   3. Escreve o resultado em ~/.claude/commands/<nome-da-skill>.md
#
# Idempotente: rodar de novo apenas sobrescreve.

set -euo pipefail

REPO_PATH="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CLAUDE_COMMANDS_DIR="${HOME}/.claude/commands"

echo "phskills: ${REPO_PATH}"
echo "Target:   ${CLAUDE_COMMANDS_DIR}"
echo

mkdir -p "${CLAUDE_COMMANDS_DIR}"

installed=0
for skill_dir in "${REPO_PATH}"/*/; do
    template="${skill_dir}command.template.md"
    if [ -f "${template}" ]; then
        skill_name="$(basename "${skill_dir}")"
        target="${CLAUDE_COMMANDS_DIR}/${skill_name}.md"
        # Usar | como delimitador do sed para evitar conflito com / em caminhos.
        # Escapar | e & no replacement (improvável em caminhos, mas seguro).
        escaped_path="$(printf '%s' "${REPO_PATH}" | sed -e 's/[\\&|]/\\&/g')"
        sed "s|<<PHSKILLS_PATH>>|${escaped_path}|g" "${template}" > "${target}"
        echo "  /${skill_name} -> ${target}"
        installed=$((installed + 1))
    fi
done

if [ "${installed}" -eq 0 ]; then
    echo "Nenhuma skill com command.template.md encontrada em ${REPO_PATH}" >&2
    exit 0
fi

echo
echo "${installed} skill(s) instalada(s) com sucesso."
echo "Reinicie o Claude Code (ou recarregue a sessão) para o autocomplete pegar os comandos."
