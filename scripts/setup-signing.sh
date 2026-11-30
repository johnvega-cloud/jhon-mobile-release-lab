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
# /usr/bin/keytool on macOS is a stub that exists even without Java, so
# "command -v keytool" is not enough: check that it actually runs.
keytool_works() { keytool -help >/dev/null 2>&1; }
USE_KEYTOOL=false
if keytool_works; then
  USE_KEYTOOL=true
else
  for jbin in \
    "/Applications/Android Studio.app/Contents/jbr/Contents/Home/bin" \
    "$(/usr/libexec/java_home 2>/dev/null)/bin" \
    "/opt/homebrew/opt/openjdk@17/bin" "/opt/homebrew/opt/openjdk/bin"; do
    if [ -x "$jbin/keytool" ]; then
      export PATH="$jbin:$PATH"
      keytool_works && { USE_KEYTOOL=true; break; }
    fi
  done
fi
if $USE_KEYTOOL; then
  ok "$(command -v keytool)"
else
  # No JDK on this Mac: openssl writes a PKCS12 keystore, which keytool,
  # apksigner and the Android Gradle Plugin read the same way as a JKS.
  command -v openssl >/dev/null 2>&1 || fail "no hay keytool ni openssl. Instala Java: brew install openjdk@17"
  ok "sin JDK local: se usará openssl (keystore PKCS12)"
fi

DNAME="CN=John Vega, OU=Mobile Release Lab, O=John Vega, C=US"

step "3/4 Upload key"
mkdir -p "$SIGN_DIR" && chmod 700 "$SIGN_DIR"
if [ -f "$KEYSTORE" ]; then
  PASS=$(security find-generic-password -a "$USER" -s "$KC_SERVICE" -w 2>/dev/null) \
    || fail "existe $KEYSTORE pero su contraseña no está en el Llavero"
  ok "reutilizando la llave existente: $KEYSTORE"
else
  PASS=$(openssl rand -base64 32 | tr -d '/+=' | cut -c1-28)
  if $USE_KEYTOOL; then
    keytool -genkeypair -v \
      -keystore "$KEYSTORE" -alias "$ALIAS" \
      -keyalg RSA -keysize 4096 -validity 10000 \
      -storepass "$PASS" -keypass "$PASS" \
      -dname "$DNAME" >/dev/null 2>&1
  else
    TMPK=$(mktemp -d)
    trap 'rm -rf "$TMPK"' EXIT
    openssl req -x509 -newkey rsa:4096 -nodes -days 10000 -sha256 \
      -subj "/C=US/O=John Vega/OU=Mobile Release Lab/CN=John Vega" \
      -keyout "$TMPK/key.pem" -out "$TMPK/cert.pem" >/dev/null 2>&1
    # Password via env var so it never appears in the process list.
    KS_PASS="$PASS" openssl pkcs12 -export -name "$ALIAS" \
      -inkey "$TMPK/key.pem" -in "$TMPK/cert.pem" \
      -keypbe PBE-SHA1-3DES -certpbe PBE-SHA1-3DES -macalg sha1 \
      -passout env:KS_PASS -out "$KEYSTORE"
    rm -rf "$TMPK"
  fi
  chmod 600 "$KEYSTORE"
  security add-generic-password -a "$USER" -s "$KC_SERVICE" -w "$PASS" -U
  ok "llave creada: $KEYSTORE (contraseña guardada en el Llavero como '$KC_SERVICE')"
fi
echo "   Huellas del certificado (las que se registran en SDKs de terceros):"
if $USE_KEYTOOL; then
  keytool -list -v -keystore "$KEYSTORE" -storepass "$PASS" -alias "$ALIAS" \
    | grep -E "SHA1:|SHA256:" | sed 's/^/     /'
else
  CERT=$(KS_PASS="$PASS" openssl pkcs12 -in "$KEYSTORE" -passin env:KS_PASS -nokeys -clcerts 2>/dev/null)
  for alg in sha1 sha256; do
    printf '%s\n' "$CERT" | openssl x509 -noout -fingerprint "-$alg" | sed 's/^/     /'
  done
fi

step "4/4 GitHub Secrets en $REPO"
GH_TOKEN="$TOKEN" gh repo view "$REPO" >/dev/null 2>&1 || fail "el repo $REPO no existe todavía: publícalo primero"
base64 -i "$KEYSTORE" | tr -d '\n' | gh secret set UPLOAD_KEYSTORE_B64 --repo "$REPO"
printf '%s' "$PASS"  | gh secret set KEYSTORE_PASSWORD --repo "$REPO"
printf '%s' "$PASS"  | gh secret set KEY_PASSWORD      --repo "$REPO"
printf '%s' "$ALIAS" | gh secret set KEY_ALIAS         --repo "$REPO"
gh secret list --repo "$REPO" | sed 's/^/     /'

echo
echo "🎉 Firma lista. Haz copia de seguridad de $SIGN_DIR (sin la llave no puedes publicar actualizaciones)."
