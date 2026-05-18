#!/usr/bin/env pwsh
# install.ps1 — registra todas as skills do repositório como slash commands no Claude Code.
#
# Uso: .\install.ps1
#
# Para cada subdiretório que contém um arquivo `command.template.md`, este script:
#   1. Lê o template
#   2. Substitui o placeholder <<PHSKILLS_PATH>> pelo caminho absoluto deste repositório
#   3. Escreve o resultado em ~/.claude/commands/<nome-da-skill>.md
#
# Idempotente: rodar de novo apenas sobrescreve.

$ErrorActionPreference = "Stop"

$repoPath = $PSScriptRoot
$claudeCommandsDir = Join-Path $env:USERPROFILE ".claude\commands"

Write-Host "phskills: $repoPath"
Write-Host "Target:   $claudeCommandsDir"
Write-Host ""

if (-not (Test-Path $claudeCommandsDir)) {
    New-Item -ItemType Directory -Force -Path $claudeCommandsDir | Out-Null
    Write-Host "Criado diretório: $claudeCommandsDir"
}

$skills = Get-ChildItem -Directory $repoPath | Where-Object {
    Test-Path (Join-Path $_.FullName "command.template.md")
}

if ($skills.Count -eq 0) {
    Write-Host "Nenhuma skill com command.template.md encontrada em $repoPath" -ForegroundColor Yellow
    exit 0
}

$installed = 0
foreach ($skill in $skills) {
    $skillName = $skill.Name
    $templatePath = Join-Path $skill.FullName "command.template.md"
    $targetPath = Join-Path $claudeCommandsDir "$skillName.md"

    $content = Get-Content -Raw -LiteralPath $templatePath
    $content = $content.Replace("<<PHSKILLS_PATH>>", $repoPath)
    Set-Content -LiteralPath $targetPath -Value $content -NoNewline -Encoding UTF8

    Write-Host "  /$skillName -> $targetPath"
    $installed++
}

Write-Host ""
Write-Host "$installed skill(s) instalada(s) com sucesso." -ForegroundColor Green
Write-Host "Reinicie o Claude Code (ou recarregue a sessão) para o autocomplete pegar os comandos."
