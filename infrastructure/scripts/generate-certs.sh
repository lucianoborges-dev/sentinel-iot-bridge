#!/bin/bash

# Parameters
CERT_DIR="../mosquitto/certs"
CA_NAME="Sentinel_Root_CA"
BROKER_HOST="localhost"        # hostname (ex: mosquitto)
BROKER_IP="127.0.0.1"          # Broker IP (ajuste se necessário)

mkdir -p "$CERT_DIR"

echo "--- Generating Certificate Authority (CA) ---"
openssl genrsa -out "$CERT_DIR/ca.key" 2048
openssl req -x509 -new -nodes \
  -key "$CERT_DIR/ca.key" \
  -sha256 -days 3650 \
  -out "$CERT_DIR/ca.crt" \
  -subj "/CN=$CA_NAME"

echo "--- Creating OpenSSL config with SAN ---"
cat > "$CERT_DIR/openssl-san.cnf" <<EOF
[ req ]
default_bits       = 2048
prompt             = no
default_md         = sha256
distinguished_name = dn
req_extensions     = req_ext

[ dn ]
CN = $BROKER_HOST

[ req_ext ]
subjectAltName = @alt_names

[ alt_names ]
DNS.1 = $BROKER_HOST
IP.1  = $BROKER_IP
EOF

echo "--- Generating Server Certificate (Broker) ---"
openssl genrsa -out "$CERT_DIR/server.key" 2048

openssl req -new \
  -key "$CERT_DIR/server.key" \
  -out "$CERT_DIR/server.csr" \
  -config "$CERT_DIR/openssl-san.cnf"

openssl x509 -req \
  -in "$CERT_DIR/server.csr" \
  -CA "$CERT_DIR/ca.crt" \
  -CAkey "$CERT_DIR/ca.key" \
  -CAcreateserial \
  -out "$CERT_DIR/server.crt" \
  -days 3650 \
  -sha256 \
  -extensions req_ext \
  -extfile "$CERT_DIR/openssl-san.cnf"

echo "--- Generating Client Certificate (.NET Worker / ESP32) ---"
openssl genrsa -out "$CERT_DIR/client.key" 2048

openssl req -new \
  -key "$CERT_DIR/client.key" \
  -out "$CERT_DIR/client.csr" \
  -subj "/CN=SentinelClient"

openssl x509 -req \
  -in "$CERT_DIR/client.csr" \
  -CA "$CERT_DIR/ca.crt" \
  -CAkey "$CERT_DIR/ca.key" \
  -CAcreateserial \
  -out "$CERT_DIR/client.crt" \
  -days 3650 \
  -sha256

# Cleanup
rm -f "$CERT_DIR"/*.csr "$CERT_DIR"/*.srl "$CERT_DIR/openssl-san.cnf"

echo "Success! Certificates with SAN generated in $CERT_DIR"
