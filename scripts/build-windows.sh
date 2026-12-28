#!/usr/bin/env bash
# Gera o instalador NSIS (.exe) do Estoque da Casa para Windows x64.
# Instalação por usuário (sem admin), atalhos na área de trabalho e menu
# Iniciar, com desinstalador. Não assinado (o SmartScreen vai avisar).
#
# Por que não electron-builder --win nsis? No Linux ele exige Wine só para
# gerar o desinstalador. Aqui o electron-builder empacota o app (target dir),
# o resedit grava ícone/versão no .exe e o makensis nativo monta o instalador.
#
# Requer: Node.js 18+, Python 3 com Pillow (ícones) e makensis no PATH
# (MAKENSIS=/caminho, tools/nsis-root ou pacote nsis do sistema).
# Roda em Linux/macOS/WSL/Git Bash; o instalador gerado é para Windows.
#
# Uso: bash scripts/build-windows.sh [pasta-de-saida]
# Saída padrão: dist/EstoqueDaCasa-Windows-Instalador-v<versão>.exe
# e dist/EstoqueDaCasa-Windows-Portatil-v<versão>.zip (sem instalar).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OUT_DIR="${1:-$ROOT/dist}"
case "$OUT_DIR" in
  /*) ;;
  *) OUT_DIR="$ROOT/$OUT_DIR" ;;
esac
APP_DIR="$ROOT/windows/dist/win-unpacked"
VERSION="$(node -p "require('$ROOT/windows/package.json').version")"
INSTALLER="$OUT_DIR/EstoqueDaCasa-Windows-Instalador-v$VERSION.exe"
PORTABLE="$OUT_DIR/EstoqueDaCasa-Windows-Portatil-v$VERSION.zip"

if ! command -v node >/dev/null 2>&1 || ! command -v npm >/dev/null 2>&1; then
  echo "ERRO: Node.js/npm não encontrados. Instale o Node.js 18+." >&2
  exit 1
fi

# --- Ícones (gerados, não versionados) ---
if [ ! -f "$ROOT/windows/icon.ico" ]; then
  echo "== gerando ícones (scripts/make-icons.py) =="
  python3 "$ROOT/scripts/make-icons.py"
fi

mkdir -p "$ROOT/windows/app" "$OUT_DIR"
cp "$ROOT/web/index.html" "$ROOT/windows/app/index.html"

cd "$ROOT/windows"
if [ ! -d node_modules/electron ] || [ ! -d node_modules/electron-builder ]; then
  echo "== npm ci (dependências do Electron) =="
  if [ -f package-lock.json ]; then
    npm ci --no-audit --no-fund
  else
    npm install --no-audit --no-fund
  fi
fi

echo "== electron-builder: empacotar app Windows x64 =="
rm -rf dist/win-unpacked
npx electron-builder --win dir --x64

echo "== resedit: ícone e versão no .exe =="
node set-exe-icon.js "$APP_DIR/Estoque da Casa.exe" "$ROOT/windows/icon.ico"

echo "== makensis: instalador NSIS =="
if [ -n "${MAKENSIS:-}" ]; then
  : # usa o caminho informado
elif [ -x "$ROOT/tools/nsis-root/usr/bin/makensis" ]; then
  MAKENSIS="$ROOT/tools/nsis-root/usr/bin/makensis"
  export NSISDIR="${NSISDIR:-$ROOT/tools/nsis-root/usr/share/nsis}"
elif command -v makensis >/dev/null 2>&1; then
  MAKENSIS="$(command -v makensis)"
else
  echo "ERRO: makensis não encontrado." >&2
  echo "Instale o NSIS (ex.: sudo apt install nsis) ou defina MAKENSIS=/caminho/makensis." >&2
  exit 1
fi
SIZE_KB="$(du -sk "$APP_DIR" | cut -f1)"
"$MAKENSIS" -V2 \
  "-DAPP_DIR=$APP_DIR" \
  "-DOUT_FILE=$INSTALLER" \
  "-DICON_FILE=$ROOT/windows/icon.ico" \
  "-DESTIMATED_SIZE_KB=$SIZE_KB" \
  "$ROOT/windows/installer.nsi"

echo "== zip portátil (extrair e abrir, sem instalar) =="
if command -v zip >/dev/null 2>&1; then
  STAGE="$ROOT/windows/dist/portatil"
  rm -rf "$STAGE"
  mkdir -p "$STAGE"
  cp -r "$APP_DIR" "$STAGE/Estoque da Casa"
  printf '%s\n' "ESTOQUE DA CASA - VERSAO PORTATIL" "" \
    "Extraia esta pasta inteira e abra 'Estoque da Casa.exe'." \
    "Nao precisa instalar. Os dados ficam salvos neste PC" \
    "(%APPDATA%\\Estoque da Casa), iguais aos da versao instalada." \
    > "$STAGE/LEIA-ME-PORTATIL.txt"
  rm -f "$PORTABLE"
  (cd "$STAGE" && zip -qr "$PORTABLE" .)
  ls -lh "$PORTABLE"
else
  echo "AVISO: comando zip nao encontrado; pulando o portatil." >&2
fi

ls -lh "$INSTALLER"
echo "Instalador pronto: $INSTALLER"
