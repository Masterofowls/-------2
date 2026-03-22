<#
.SYNOPSIS
  Run Ansible playbooks via Docker (Windows-compatible wrapper).
.DESCRIPTION
  Ansible doesn't run natively on Windows. This script builds a Docker
  image with Ansible + flyctl, then runs the specified playbook inside it.
.EXAMPLE
  .\run-ansible.ps1 playbooks/deploy.yml
  .\run-ansible.ps1 playbooks/status.yml
  .\run-ansible.ps1 playbooks/destroy.yml
#>

param(
  [Parameter(Mandatory = $true, Position = 0)]
  [string]$Playbook,

  [Parameter(ValueFromRemainingArguments = $true)]
  [string[]]$ExtraArgs
)

$ErrorActionPreference = 'Stop'
$ImageName = 'redmine-ansible-runner'
$ProjectDir = $PSScriptRoot

# Build the Ansible runner image if it doesn't exist
$imageExists = docker images -q $ImageName 2>$null
if (-not $imageExists) {
  Write-Host "Building Ansible runner image..." -ForegroundColor Cyan
  docker build -f "$ProjectDir\Dockerfile.ansible" -t $ImageName "$ProjectDir"
  if ($LASTEXITCODE -ne 0) { throw "Failed to build Ansible image" }
}

# Pass Fly.io auth token from host into container
$flyToken = $env:FLY_API_TOKEN
if (-not $flyToken) {
  # Try reading from flyctl config
  $flyConfigPath = "$env:USERPROFILE\.fly\config.yml"
  if (Test-Path $flyConfigPath) {
    $flyConfig = Get-Content $flyConfigPath -Raw
    if ($flyConfig -match 'access_token:\s*(.+)') {
      $flyToken = $Matches[1].Trim()
    }
  }
}

$dockerArgs = @(
  'run', '--rm', '-it',
  '-v', "${ProjectDir}:/project",
  '-w', '/project'
)

if ($flyToken) {
  $dockerArgs += '-e', "FLY_API_TOKEN=$flyToken"
}

$dockerArgs += $ImageName
$dockerArgs += $Playbook

if ($ExtraArgs) {
  $dockerArgs += $ExtraArgs
}

Write-Host "Running: ansible-playbook $Playbook $($ExtraArgs -join ' ')" -ForegroundColor Green
docker @dockerArgs
