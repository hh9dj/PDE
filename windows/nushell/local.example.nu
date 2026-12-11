# Private settings for this machine. NOT committed.
# Copy to %APPDATA%\nushell\autoload\local.nu (nu loads every file of that folder after config.nu), then edit:
#   mkdir ($nu.default-config-dir | path join autoload)
#   cp ~/PDE/windows/nushell/local.example.nu ($nu.default-config-dir | path join autoload local.nu)
# Do not put it in the repo: it holds the proxy address and may hold credentials.

$env.HTTP_PROXY = "http://proxy.example.com:8080"
$env.HTTPS_PROXY = "http://proxy.example.com:8080"
$env.NO_PROXY = "localhost,127.0.0.1,.example.com"
# Some tools read the lowercase names.
$env.http_proxy = $env.HTTP_PROXY
$env.https_proxy = $env.HTTPS_PROXY
$env.no_proxy = $env.NO_PROXY

# Optional: per-directory mise tools and env vars (mise activate). Slower: one mise process at each prompt.
# Without it, the mise shims in the user PATH give the tools. After a change, run: setup nushell
# $env.PDE_MISE_ACTIVATE = "1"
