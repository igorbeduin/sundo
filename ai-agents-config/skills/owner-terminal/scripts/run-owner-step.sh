#!/usr/bin/env bash
# Runs one owner step inside the owner's terminal window and reports the
# result back to the agent through a file, so the agent can continue on its
# own (it waits for <result-dir>/<name>.exit). Window text is in Portuguese,
# the owner's language. Never put a secret in the command or the options:
# argv is visible in `ps`. Secrets go through the Bitwarden patterns instead.
#
# Usage:
#   run-owner-step.sh --name <step> --result-dir <dir> [--explain <text>]
#     [--expect <text>]... [--confirm <plan>] [--log] [--cwd <dir>] -- <command...>
#
#   --name        step id; writes <dir>/<name>.exit (and <name>.log with --log)
#   --explain     what this step does, shown before it runs
#   --expect      a message that is normal and can be ignored (repeatable)
#   --confirm     plan of a destructive or external action (required text,
#                 never empty or starting with "--"): printed, and the command
#                 only runs if the owner types "sim"; otherwise the step ends
#                 with exit 130 ("cancelado")
#   --log         tee the output to <dir>/<name>.log for the agent; only for
#                 commands whose output holds no secret
#   --cwd         directory to run the command in
#   --self-test   check option parsing and exit (no window needed); a bad
#                 option (for example --confirm without a plan) exits 2
set -uo pipefail

name="" dir="" explain="" plan="" log=0 cwd="" self_test=0
expects=()
# An option that takes a value must get one: missing, empty or another option
# ("--confirm -- git push" would take "--" as the plan and then fail on "git").
bad_value() {
  if [[ "$1" == --confirm ]]; then
    echo "--confirm exige o texto do plano: --confirm \"<o que vai acontecer e por que é seguro>\" (recebido: ${2:-nada})" >&2
  else
    echo "$1 exige um valor (recebido: ${2:-nada})" >&2
  fi
  exit 2
}
while [[ $# -gt 0 ]]; do
  case "$1" in
    --name|--result-dir|--explain|--expect|--confirm|--cwd)
      [[ $# -ge 2 && -n "$2" && "$2" != --* ]] || bad_value "$1" "${2-}" ;;
  esac
  case "$1" in
    --name) name="$2"; shift 2 ;;
    --result-dir) dir="$2"; shift 2 ;;
    --explain) explain="$2"; shift 2 ;;
    --expect) expects+=("$2"); shift 2 ;;
    --confirm) plan="$2"; shift 2 ;;
    --log) log=1; shift ;;
    --cwd) cwd="$2"; shift 2 ;;
    --self-test) self_test=1; shift ;;
    --) shift; break ;;
    *) echo "opção desconhecida: $1" >&2; exit 2 ;;
  esac
done
[[ -n "$name" && -n "$dir" && $# -gt 0 ]] || {
  echo "uso: run-owner-step.sh --name <passo> --result-dir <dir> [...] -- <comando...>" >&2; exit 2; }
[[ "$name" =~ ^[A-Za-z0-9._-]+$ ]] || { echo "--name inválido: $name" >&2; exit 2; }

if [[ $self_test -eq 1 ]]; then
  printf 'name=%s dir=%s log=%s confirm=%s expects=%s cwd=%s\ncmd=' \
    "$name" "$dir" "$log" "$([[ -n $plan ]] && echo yes || echo no)" "${#expects[@]}" "${cwd:-.}"
  printf '%q ' "$@"; echo
  exit 0
fi

mkdir -p "$dir"
rm -f "$dir/$name.exit" "$dir/$name.log"
finish() { echo "$1" > "$dir/$name.exit"; }

echo "== $name =="
[[ -n "$explain" ]] && { echo "$explain"; echo; }
if [[ ${#expects[@]} -gt 0 ]]; then
  echo "Mensagens normais, pode ignorar:"
  for e in "${expects[@]}"; do echo "  - $e"; done
  echo
fi
if [[ -n "$cwd" ]]; then cd "$cwd" || { finish 99; echo "FALHOU: pasta $cwd não existe."; exit 99; }; fi

if [[ -n "$plan" ]]; then
  echo "Vai acontecer:"
  echo "$plan" | sed 's/^/  /'
  echo
  read -r -p "Digite 'sim' para continuar (qualquer outra coisa cancela): " ans
  if [[ "$ans" != "sim" ]]; then
    finish 130; echo "Cancelado. Nada foi feito."; exit 130
  fi
  echo
fi

if [[ $log -eq 1 ]]; then
  "$@" 2>&1 | tee "$dir/$name.log"
  rc=${PIPESTATUS[0]}
else
  "$@"
  rc=$?
fi
finish "$rc"
echo
if [[ $rc -eq 0 ]]; then
  echo "PRONTO: $name terminou com exit=0."
else
  echo "FALHOU: $name terminou com exit=$rc. Avise o agente no chat."
fi
exit "$rc"
