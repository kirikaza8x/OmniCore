#!/usr/bin/env bash
# Start ONE local cloud emulator on demand (Azure or AWS), never both by accident. See CLOUD-SIM.md.
# Nothing here runs unless you call it: the default stack and cloud-sim.sh start no emulator.
# Written without a Docker daemon: only `bash -n` and `docker compose config` were run.
set -euo pipefail
cd "$(dirname "$0")/.."

ENV_ARGS=(); [[ -f "${ENV_FILE:-.env}" ]] && ENV_ARGS=(--env-file "${ENV_FILE:-.env}")
# every emulator profile has to be enabled for compose to see (and stop) its service
DC=(docker compose "${ENV_ARGS[@]}" --profile azure --profile aws --profile aws-localstack)

# choice -> compose service, family
svc_of() {
  case "$1" in
    azure)          echo azure-emulator ;;
    aws)            echo aws-emulator ;;             # Floci, no account needed
    aws-localstack) echo aws-emulator-localstack ;;  # needs LOCALSTACK_AUTH_TOKEN
    *) return 1 ;;
  esac
}
ALL=(azure-emulator aws-emulator aws-emulator-localstack)

usage() {
  cat <<USAGE
Usage: $0 <command>
  up <azure|aws|aws-localstack>  start that emulator and stop the other cloud's emulators (one cloud at a time)
  down                           stop and remove all emulator containers (data volumes are kept)
  status                         which emulators are running
Azure = Azurite (Blob :10000, Queue :10001, Table :10002). AWS = Floci on :4566 (aws-localstack needs LOCALSTACK_AUTH_TOKEN).
Without a command nothing is started.
USAGE
}

cmd="${1:-}"; shift || true
case "$cmd" in
  up)
    [[ $# -eq 1 ]] || { usage; exit 1; }
    want=$(svc_of "$1") || { echo "unknown emulator '$1'" >&2; usage; exit 1; }
    others=(); for s in "${ALL[@]}"; do
      [[ "$s" == "$want" ]] && continue
      # only stop emulators of the OTHER cloud; the two AWS flavours share port 4566, so they replace each other too
      case "$1:$s" in azure:*|aws*:azure-emulator|aws:aws-emulator-localstack|aws-localstack:aws-emulator) others+=("$s") ;; esac
    done
    ((${#others[@]})) && "${DC[@]}" rm -sf "${others[@]}" >/dev/null 2>&1 || true
    "${DC[@]}" up -d "$want"
    ;;
  down)   "${DC[@]}" rm -sf "${ALL[@]}" ;;
  status) "${DC[@]}" ps --format 'table {{.Service}}\t{{.State}}\t{{.Ports}}' "${ALL[@]}" ;;
  *)      usage; [[ -z "$cmd" ]] || exit 1 ;;
esac
