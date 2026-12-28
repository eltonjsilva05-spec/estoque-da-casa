#!/usr/bin/env bash
# Compila, alinha e assina o APK do Estoque da Casa (sem Gradle).
#
# Requer:
#   - JDK 17+ (JAVA_HOME, tools/jdk ou java no PATH)
#   - Android SDK com build-tools e platform (ANDROID_HOME ou
#     ANDROID_SDK_ROOT, ou tools/sdk)
#   - Python 3 com Pillow (para gerar os ícones; ver scripts/requirements.txt)
#
# Assinatura, nesta ordem:
#   1. ANDROID_KEYSTORE_PATH + ANDROID_KEYSTORE_PASSWORD (e, opcionalmente,
#      ANDROID_KEY_ALIAS / ANDROID_KEY_PASSWORD) — caminho do CI/release.
#   2. keystore/estoque-da-casa.keystore local (nunca versionado).
#   3. Keystore efêmero gerado na pasta de build: o APK instala, mas NÃO
#      atualiza por cima de um APK assinado com outra chave.
#
# Uso: bash scripts/build-android.sh [caminho-do-apk-de-saida]
# Saída padrão: dist/EstoqueDaCasa-Android.apk
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

BUILD_TOOLS_VERSION="${BUILD_TOOLS_VERSION:-36.0.0}"
ANDROID_PLATFORM="${ANDROID_PLATFORM:-android-36}"
MIN_SDK="${MIN_SDK:-24}"
TARGET_SDK="${TARGET_SDK:-36}"

# --- JDK ---
if [ -z "${JAVA_HOME:-}" ] && [ -x "$ROOT/tools/jdk/bin/javac" ]; then
  JAVA_HOME="$ROOT/tools/jdk"
fi
if [ -n "${JAVA_HOME:-}" ]; then
  export JAVA_HOME
  export PATH="$JAVA_HOME/bin:$PATH"
fi
if ! command -v javac >/dev/null 2>&1; then
  echo "ERRO: javac não encontrado. Instale um JDK 17+ e defina JAVA_HOME." >&2
  exit 1
fi
JAVAC="$(command -v javac)"
KEYTOOL="$(dirname "$JAVAC")/keytool"

# --- Android SDK ---
ANDROID_HOME="${ANDROID_HOME:-${ANDROID_SDK_ROOT:-}}"
if [ -z "$ANDROID_HOME" ] && [ -d "$ROOT/tools/sdk" ]; then
  ANDROID_HOME="$ROOT/tools/sdk"
fi
if [ -z "$ANDROID_HOME" ] || [ ! -d "$ANDROID_HOME" ]; then
  echo "ERRO: Android SDK não encontrado. Defina ANDROID_HOME (ou ANDROID_SDK_ROOT)" >&2
  echo "com build-tools $BUILD_TOOLS_VERSION e platforms/$ANDROID_PLATFORM instalados." >&2
  exit 1
fi
export ANDROID_HOME
BT="$ANDROID_HOME/build-tools/$BUILD_TOOLS_VERSION"
ANDROID_JAR="$ANDROID_HOME/platforms/$ANDROID_PLATFORM/android.jar"
for f in "$BT/aapt2" "$BT/d8" "$BT/zipalign" "$BT/apksigner" "$ANDROID_JAR"; do
  if [ ! -e "$f" ]; then
    echo "ERRO: não encontrado: $f" >&2
    echo "Instale com: sdkmanager \"build-tools;$BUILD_TOOLS_VERSION\" \"platforms;$ANDROID_PLATFORM\"" >&2
    exit 1
  fi
done

OUT="${1:-$ROOT/dist/EstoqueDaCasa-Android.apk}"
case "$OUT" in
  /*) ;;
  *) OUT="$ROOT/$OUT" ;;
esac
BUILD="$ROOT/android/build"

# --- Ícones (gerados, não versionados) ---
if [ ! -f android/res/mipmap-xxxhdpi/ic_launcher.png ]; then
  echo "== gerando ícones (scripts/make-icons.py) =="
  python3 scripts/make-icons.py
fi

rm -rf "$BUILD"
mkdir -p "$BUILD/classes" "$BUILD/dex" "$(dirname "$OUT")" android/assets
cp web/index.html android/assets/index.html

echo "== aapt2: compilar e linkar recursos =="
"$BT/aapt2" compile --dir android/res -o "$BUILD/compiled.zip"
"$BT/aapt2" link -o "$BUILD/unsigned.apk" -I "$ANDROID_JAR" \
  --manifest android/AndroidManifest.xml -A android/assets \
  --min-sdk-version "$MIN_SDK" --target-sdk-version "$TARGET_SDK" \
  "$BUILD/compiled.zip"

echo "== javac =="
find android/src -name '*.java' > "$BUILD/sources.txt"
"$JAVAC" -source 8 -target 8 -encoding UTF-8 -Xlint:-options \
  -bootclasspath "$ANDROID_JAR" -d "$BUILD/classes" @"$BUILD/sources.txt"

echo "== d8 (dex) =="
mapfile -t CLASS_FILES < <(find "$BUILD/classes" -name '*.class')
"$BT/d8" --lib "$ANDROID_JAR" --min-api "$MIN_SDK" --output "$BUILD/dex" "${CLASS_FILES[@]}"

python3 - "$BUILD/unsigned.apk" "$BUILD/dex/classes.dex" <<'PY'
import sys, zipfile
apk, dex = sys.argv[1], sys.argv[2]
with zipfile.ZipFile(apk, "a", zipfile.ZIP_DEFLATED) as z:
    z.write(dex, "classes.dex")
print("classes.dex adicionado")
PY

echo "== zipalign =="
"$BT/zipalign" -f -p 4 "$BUILD/unsigned.apk" "$BUILD/aligned.apk"

# --- Assinatura ---
KEY_ALIAS="${ANDROID_KEY_ALIAS:-estoque-da-casa}"
if [ -n "${ANDROID_KEYSTORE_PATH:-}" ]; then
  KEYSTORE="$ANDROID_KEYSTORE_PATH"
  if [ ! -f "$KEYSTORE" ]; then
    echo "ERRO: ANDROID_KEYSTORE_PATH não existe: $KEYSTORE" >&2
    exit 1
  fi
  if [ -z "${ANDROID_KEYSTORE_PASSWORD:-}" ]; then
    echo "ERRO: defina ANDROID_KEYSTORE_PASSWORD para usar ANDROID_KEYSTORE_PATH." >&2
    exit 1
  fi
  KS_PASS="$ANDROID_KEYSTORE_PASSWORD"
  KEY_PASS="${ANDROID_KEY_PASSWORD:-$KS_PASS}"
  echo "== assinatura: keystore fornecido via ambiente =="
elif [ -f "$ROOT/keystore/estoque-da-casa.keystore" ] && [ -f "$ROOT/keystore/keystore-password.txt" ]; then
  KEYSTORE="$ROOT/keystore/estoque-da-casa.keystore"
  KS_PASS="$(cat "$ROOT/keystore/keystore-password.txt")"
  KEY_PASS="$KS_PASS"
  echo "== assinatura: keystore local (keystore/, fora do Git) =="
else
  KEYSTORE="$BUILD/ci-efemero.keystore"
  KS_PASS="$(python3 -c "import secrets,string;print(''.join(secrets.choice(string.ascii_letters+string.digits) for _ in range(32)))")"
  KEY_PASS="$KS_PASS"
  echo "== AVISO: nenhum keystore fornecido; gerando keystore EFÊMERO =="
  echo "   Este APK instala normalmente, mas não atualiza por cima de um APK"
  echo "   assinado com outra chave (nem o próximo build efêmero atualiza este)."
  echo "   Para releases oficiais, forneça ANDROID_KEYSTORE_PATH/PASSWORD"
  echo "   (ver docs/BUILD.md)."
  export KS_PASS
  "$KEYTOOL" -genkeypair -keystore "$KEYSTORE" -alias "$KEY_ALIAS" \
    -keyalg RSA -keysize 2048 -validity 10000 \
    -storepass:env KS_PASS -keypass:env KS_PASS \
    -dname "CN=Estoque da Casa, O=Estoque da Casa, C=BR" >/dev/null
  chmod 600 "$KEYSTORE"
fi

export KS_PASS KEY_PASS
"$BT/apksigner" sign --v4-signing-enabled false --ks "$KEYSTORE" --ks-key-alias "$KEY_ALIAS" \
  --ks-pass "env:KS_PASS" --key-pass "env:KEY_PASS" \
  --out "$OUT" "$BUILD/aligned.apk"
unset KS_PASS KEY_PASS

echo "== verificação =="
"$BT/apksigner" verify --verbose "$OUT" > "$BUILD/verify.txt"
head -8 "$BUILD/verify.txt"
"$BT/aapt2" dump badging "$OUT" > "$BUILD/badging.txt"
head -6 "$BUILD/badging.txt"
ls -lh "$OUT"
echo "APK pronto: $OUT"
