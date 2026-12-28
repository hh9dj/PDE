export GOOGLE_CLOUD_PROJECT="my-project"

export HTTP_PROXY="http://proxy.example.com:8080"
export HTTPS_PROXY="$HTTP_PROXY"
export NO_PROXY="localhost,127.0.0.1,.example.com"

export http_proxy="$HTTP_PROXY"
export https_proxy="$HTTPS_PROXY"
export no_proxy="$NO_PROXY"

export SSL_CERT_FILE="/etc/ssl/certs/ca-certificates.crt"
export NIX_SSL_CERT_FILE="$SSL_CERT_FILE"

export NODE_NO_WARNINGS=1
export NODE_USE_ENV_PROXY=1
export NODE_USE_SYSTEM_CA=1

export PATH="$HOME/.local/npm/bin:$PATH"
