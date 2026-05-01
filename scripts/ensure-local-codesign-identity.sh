#!/usr/bin/env bash
set -euo pipefail

IDENTITY_NAME="${WIPELOCK_LOCAL_CODESIGN_IDENTITY:-WipeLock Local Code Signing}"
KEYCHAIN_PATH="${WIPELOCK_CODESIGN_KEYCHAIN:-$HOME/Library/Keychains/login.keychain-db}"
P12_PASSWORD="${WIPELOCK_LOCAL_CODESIGN_P12_PASSWORD:-wipelock-local}"

if security find-identity -v -p codesigning "$KEYCHAIN_PATH" | grep -F "\"$IDENTITY_NAME\"" >/dev/null; then
    echo "Using existing code signing identity: $IDENTITY_NAME"
    exit 0
fi

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

OPENSSL_CONFIG="$TMP_DIR/wipelock-local-codesign.cnf"
KEY_PATH="$TMP_DIR/wipelock-local-codesign.key"
CERT_PATH="$TMP_DIR/wipelock-local-codesign.pem"
P12_PATH="$TMP_DIR/wipelock-local-codesign.p12"

cat > "$OPENSSL_CONFIG" <<'EOF'
[req]
distinguished_name = req_distinguished_name
prompt = no
x509_extensions = codesign_extensions

[req_distinguished_name]
C = CN
O = WipeLock Local Development
CN = WipeLock Local Code Signing

[codesign_extensions]
basicConstraints = critical,CA:true
keyUsage = critical,digitalSignature,keyCertSign
extendedKeyUsage = critical,codeSigning
subjectKeyIdentifier = hash
authorityKeyIdentifier = keyid:always,issuer
EOF

openssl req \
    -newkey rsa:2048 \
    -nodes \
    -keyout "$KEY_PATH" \
    -x509 \
    -days 3650 \
    -out "$CERT_PATH" \
    -config "$OPENSSL_CONFIG" \
    -extensions codesign_extensions \
    -subj "/C=CN/O=WipeLock Local Development/CN=$IDENTITY_NAME" >/dev/null 2>&1

openssl pkcs12 \
    -export \
    -inkey "$KEY_PATH" \
    -in "$CERT_PATH" \
    -out "$P12_PATH" \
    -name "$IDENTITY_NAME" \
    -passout "pass:$P12_PASSWORD" >/dev/null 2>&1

security import "$P12_PATH" \
    -k "$KEYCHAIN_PATH" \
    -P "$P12_PASSWORD" \
    -T /usr/bin/codesign \
    -T /usr/bin/security >/dev/null

security add-trusted-cert \
    -r trustRoot \
    -p codeSign \
    -k "$KEYCHAIN_PATH" \
    "$CERT_PATH"

echo "Created code signing identity: $IDENTITY_NAME"
