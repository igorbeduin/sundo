#!/usr/bin/env bash
# Google Colab CLI login (oauth2) for the owner's terminal window.
# Open it with the owner-terminal skill:
#   <owner-terminal>/scripts/open-terminal.sh colab-login.sh "Login do Google Colab" <result-dir>
# The authorization code is read with a hidden prompt (read -s) and fed to the
# CLI through a FIFO, so it never echoes on screen. Writes only the exit code
# to <result-dir>/<name>.exit (no log: the agent needs nothing else).
# Window text is in Portuguese, the owner's language.
#
# Usage: colab-login.sh <result-dir> [name]   (name defaults to colab-login)
set -uo pipefail

R="${1:?uso: colab-login.sh <result-dir> [nome]}"
NAME="${2:-colab-login}"
COLAB="${COLAB:-$(command -v colab || echo "$HOME/.local/bin/colab")}"
mkdir -p "$R"
rm -f "$R/$NAME.exit"

echo "== Login do Google Colab (código oculto) =="
echo
echo "1. Abra o link que vai aparecer abaixo (Ctrl + clique nele)."
echo "2. Escolha sua conta Google (a do plano Google AI Pro)."
echo "3. Na tela de permissões, MARQUE TODAS AS CAIXINHAS (ou 'Selecionar tudo'):"
echo "   Colab, Google Drive e Google Cloud. Sem isso o login falha"
echo "   com 'Scope has changed'."
echo "4. Copie o código que o Google mostrar e cole aqui quando eu pedir."
echo "   Ele NÃO vai aparecer na tela. É normal."
echo

F="$(mktemp -u)"
mkfifo "$F"
exec 3<>"$F"
rm -f "$F"

"$COLAB" --auth=oauth2 sessions <&3 &
pid=$!
sleep 4
echo
read -r -s -p ">>> Cole o código aqui (fica oculto) e tecle Enter: " CODE
echo
printf '%s\n' "$CODE" >&3
unset CODE

wait "$pid"
ec=$?
exec 3>&-
echo "$ec" > "$R/$NAME.exit"
echo
if [ "$ec" -eq 0 ]; then
  echo "PRONTO. Login feito. Pode fechar esta janela."
else
  echo "FALHOU (código $ec). Me avise no chat."
fi
