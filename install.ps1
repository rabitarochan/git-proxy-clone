$ErrorActionPreference = "Stop"

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$ExecPath = git --exec-path

Write-Host "Installing git-proxy-clone to $ExecPath ..."
Copy-Item "$ScriptDir\git-proxy-clone" -Destination "$ExecPath\git-proxy-clone"
Write-Host "Done. You can now use 'git proxy-clone'."
