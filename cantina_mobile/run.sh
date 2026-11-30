#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

if ! command -v flutter >/dev/null 2>&1; then
  for flutter_sdk in "$HOME/flutter" "/home/codespace/flutter"; do
    if [[ -x "$flutter_sdk/bin/flutter" ]]; then
      export PATH="$flutter_sdk/bin:$PATH"
      break
    fi
  done
fi

if ! command -v flutter >/dev/null 2>&1; then
  echo 'Flutter não encontrado no PATH. Instale o SDK ou configure flutterSdkPath no VS Code.' >&2
  exit 127
fi

if [[ ! -f .env ]]; then
  echo 'Copie .env.example para .env e preencha as configurações públicas do Supabase.' >&2
  exit 1
fi
exec flutter run --dart-define-from-file=.env "$@"
