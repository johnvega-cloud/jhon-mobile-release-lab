#!/usr/bin/env bash
# Creates the Android UPLOAD KEY (once) and loads it into GitHub Secrets.
# Author: John Vega
#
#   bash scripts/setup-signing.sh
#
# - The keystore lives OUTSIDE the repo: ~/.lab-signing/jhon-mobile-release-lab/
# - Its password goes to the macOS Keychain, so it is never lost and never typed
# - Idempotent: running it again reuses the same key and just re-uploads secrets
#
# Why it matters (interview answer M3/M4): the upload key is the identity of
# the app. Losing it or leaking it is a release incident, so it gets custody,
# not a copy on someone's desktop.

set -euo pipefail
cd "$(dirname "$0")/.."
source scripts/lib.sh

SIGN_DIR="$HOME/.lab-signing/$REPO_NAME"
KEYSTORE="$SIGN_DIR/upload.jks"
ALIAS="upload"
KC_SERVICE="lab-upload-keystore-$REPO_NAME"

step "1/4 Cuenta de GitHub"
load_token

step "2/4 keytool (viene con Java / Android Studio)"
if ! command -v keytool >/dev/null 2>&1; then
  AS_JBR="/Applications/Android Studio.app/Contents/jbr/Contents/Home/bin"
  if [ -x "$AS_JBR/keytool" ]; then
    export PATH="$AS_JBR:$PATH"
  else
    fail "no encuentro keytool. Instala Java: brew install openjdk@17 (o Android Studio)"
  fi
fi
ok "$(command -v keytool)"

step "3/4 Upload key"
mkdir -p "$SIGN_DIR" && chmod 700 "$SIGN_DIR"
if [ -f "$KEYSTORE" ]; then
  PASS=$(security find-generic-password -a "$USER" -s "$KC_SERVICE" -w 2>/dev/null) \
    || fail "existe $KEYSTORE pero su contraseña no está en el Llavero"
  ok "reutilizando la llave existente: $KEYSTORE"
else
  PASS=$(openssl rand -base64 32 | tr -d '/+=' | cut -c1-28)
  keytool -genkeypair -v \
    -keystore "$KEYSTORE" -alias "$ALIAS" \
    -keyalg RSA -keysize 4096 -validity 10000 \
    -storepass "$PASS" -keypass "$PASS" \
    -dname "CN=John Vega, OU=Mobile Release Lab, O=John Vega, C=US" >/dev/null
  chmod 600 "$KEYSTORE"
  security add-generic-password -a "$USER" -s "$KC_SERVICE" -w "$PASS" -U
  ok "llave creada: $KEYSTORE (contraseña guardada en el Llavero como '$KC_SERVICE')"
fi
echo "   Huellas del certificado (las que se registran en SDKs de terceros):"
keytool -list -v -keystore "$KEYSTORE" -storepass "$PASS" -alias "$ALIAS" \
  | grep -E "SHA1:|SHA256:" | sed 's/^/     /'

step "4/4 GitHub Secrets en $REPO"
GH_TOKEN="$TOKEN" gh repo view "$REPO" >/dev/null 2>&1 || fail "el repo $REPO no existe todavía: publícalo primero"
base64 -i "$KEYSTORE" | tr -d '\n' | gh secret set UPLOAD_KEYSTORE_B64 --repo "$REPO"
printf '%s' "$PASS"  | gh secret set KEYSTORE_PASSWORD --repo "$REPO"
printf '%s' "$PASS"  | gh secret set KEY_PASSWORD      --repo "$REPO"
printf '%s' "$ALIAS" | gh secret set KEY_ALIAS         --repo "$REPO"
gh secret list --repo "$REPO" | sed 's/^/     /'

echo
echo "🎉 Firma lista. Haz copia de seguridad de $SIGN_DIR (sin la llave no puedes publicar actualizaciones)."
