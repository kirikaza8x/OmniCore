#!/usr/bin/env bash
# Start ONE local cloud emulator on demand (Azure or AWS), never both by accident. See CLOUD-SIM.md.
# Nothing here runs unless you call it: the default stack and cloud-sim.sh start no emulator.
# Written without a Docker daemon: only `bash -n` and `docker compose config` were run.
set -euo pipefail
cd "$(dirname "$0")/.."

ENV_ARGS=(); [[ -f "${ENV_FILE:-.env}" ]] && ENV_ARGS=(--env-file "${ENV_FILE:-.env}")
# every emulator profile has to be enabled for compose to see (and stop) its service
DC=(docker compose "${ENV_ARGS[@]}" --profile azure --profile azure-servicebus --profile azure-cosmos --profile aws --profile aws-localstack)

# choice -> compose service, family
svc_of() {
  case "$1" in
    azure)          echo azure-emulator ;;
    azure-cosmos)   echo azure-cosmos-emulator ;;       # Cosmos DB vNext emulator, HTTPS on :8081
    azure-servicebus) echo azure-servicebus-emulator ;;  # needs AZURE_SERVICEBUS_ACCEPT_EULA=Y and a SQL password in .env
    aws)            echo aws-emulator ;;             # official AWS Emulator (built locally, no account)
    aws-localstack) echo aws-emulator-localstack ;;  # needs LOCALSTACK_AUTH_TOKEN
    *) return 1 ;;
  esac
}
ALL=(azure-emulator azure-cosmos-emulator azure-servicebus-emulator azure-servicebus-sql aws-emulator aws-emulator-localstack)

usage() {
  cat <<USAGE
Usage: $0 <command>
  up <azure|azure-servicebus|azure-cosmos|aws|aws-localstack>  start that emulator and stop the other cloud's emulators (one cloud at a time)
  down                           stop and remove all emulator containers (data volumes are kept)
  status                         which emulators are running
Azure = Azurite (Blob :10000, Queue :10001, Table :10002); azure-servicebus = Service Bus emulator (AMQP :5673, needs EULA + SQL password in .env, ~2 GB RAM); azure-cosmos = Cosmos DB vNext (HTTPS :8081, Data Explorer :1234). AWS = official AWS Emulator (HTTPS :9297, built locally from the AWS RPM, in-memory); aws-localstack = LocalStack on :4566 (needs LOCALSTACK_AUTH_TOKEN).
Without a command nothing is started.
USAGE
}

cmd="${1:-}"; shift || true
case "$cmd" in
  up)
    [[ $# -eq 1 ]] || { usage; exit 1; }
    want=$(svc_of "$1") || { echo "unknown emulator '$1'" >&2; usage; exit 1; }
    # a cloud has families: azure* and aws*. Starting one stops every emulator of the OTHER cloud; the two Azure
    # emulators can run together; the two AWS flavours replace each other (one AWS emulator at a time).
    fam() { case "$1" in azure*) echo azure ;; aws*) echo aws ;; esac; }
    others=(); for s in "${ALL[@]}"; do
      [[ "$s" == "$want" || "$s" == "azure-servicebus-sql" && "$want" == "azure-servicebus-emulator" ]] && continue
      if [[ "$(fam "$s")" != "$(fam "$want")" ]]; then others+=("$s")
      elif [[ "$(fam "$want")" == aws ]]; then others+=("$s"); fi
    done
    ((${#others[@]})) && "${DC[@]}" rm -sf "${others[@]}" >/dev/null 2>&1 || true
    "${DC[@]}" up -d "$want"
    ;;
  down)   "${DC[@]}" rm -sf "${ALL[@]}" ;;
  status) "${DC[@]}" ps --format 'table {{.Service}}\t{{.State}}\t{{.Ports}}' "${ALL[@]}" ;;
  *)      usage; [[ -z "$cmd" ]] || exit 1 ;;
esac
