#Install OPENSSL Windows
# winget install -e --id ShiningLight.OpenSSL.Dev

# Parameters
$CertDir = "../certs"
$CA_Name = "Sentinel_Root_CA"
$Broker_Host = "localhost" # Change this to your local IP or 'mosquitto' for Docker internal networking

# Create directory if it doesn't exist
if (!(Test-Path $CertDir)) { New-Item -ItemType Directory -Path $CertDir }

Write-Host "--- Generating Certificate Authority (CA) ---" -ForegroundColor Cyan
openssl genrsa -out "$CertDir/ca.key" 2048
openssl req -x509 -new -nodes -key "$CertDir/ca.key" -sha256 -days 3650 -out "$CertDir/ca.crt" -subj "/CN=$CA_Name"

Write-Host "--- Generating Server Certificate (Broker) ---" -ForegroundColor Cyan
openssl genrsa -out "$CertDir/server.key" 2048
openssl req -new -key "$CertDir/server.key" -out "$CertDir/server.csr" -subj "/CN=$Broker_Host"
openssl x509 -req -in "$CertDir/server.csr" -CA "$CertDir/ca.crt" -CAkey "$CertDir/ca.key" -CAcreateserial -out "$CertDir/server.crt" -days 3650 -sha256

Write-Host "--- Generating Client Certificate (.NET Worker/ESP32) ---" -ForegroundColor Cyan
openssl genrsa -out "$CertDir/client.key" 2048
openssl req -new -key "$CertDir/client.key" -out "$CertDir/client.csr" -subj "/CN=SentinelClient"
openssl x509 -req -in "$CertDir/client.csr" -CA "$CertDir/ca.crt" -CAkey "$CertDir/ca.key" -CAcreateserial -out "$CertDir/client.crt" -days 3650 -sha256

# Clean up CSR files
Remove-Item "$CertDir/*.csr"
Remove-Item "$CertDir/*.srl"

Write-Host "Success! Certificates generated in $CertDir" -ForegroundColor Green