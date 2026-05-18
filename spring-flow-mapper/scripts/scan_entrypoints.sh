#!/bin/bash
# scan_entrypoints.sh — inventário rápido de pontos de entrada Spring
# Uso: ./scan_entrypoints.sh <caminho-do-projeto>

set -e

PROJECT="${1:-.}"

if [ ! -d "$PROJECT" ]; then
  echo "Diretório não encontrado: $PROJECT" >&2
  exit 1
fi

cd "$PROJECT"

echo "=== REST endpoints ==="
rg -n --type java -e '@(Get|Post|Put|Patch|Delete|Request)Mapping' || echo "(nenhum encontrado)"

echo ""
echo "=== Kafka consumers ==="
rg -n --type java -e '@KafkaListener' -A 3 || echo "(nenhum encontrado)"

echo ""
echo "=== RabbitMQ consumers ==="
rg -n --type java -e '@RabbitListener' -A 4 || echo "(nenhum encontrado)"

echo ""
echo "=== Schedulers ==="
rg -n --type java -e '@Scheduled' -A 1 || echo "(nenhum encontrado)"

echo ""
echo "=== Classes com @RestController / @Controller ==="
rg -l --type java -e '@(RestController|Controller)\b' || echo "(nenhuma encontrada)"

echo ""
echo "=== @EnableScheduling (precisa existir para @Scheduled funcionar) ==="
rg -l --type java -e '@EnableScheduling' || echo "(não encontrado — schedulers podem não estar ativos)"
