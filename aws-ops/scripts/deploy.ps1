<#
.SYNOPSIS
  Deploy (create/update) một CloudFormation stack cho OpsCloud.
.EXAMPLE
  .\scripts\deploy.ps1 -Stack opscloud-s1-network -Template templates/01-network/vpc.yaml -Params params/lab-network.json
#>
param(
  [Parameter(Mandatory = $true)][string]$Stack,
  [Parameter(Mandatory = $true)][string]$Template,
  [string]$Params,
  [string]$Region = "us-east-1"
)

$ErrorActionPreference = "Stop"

$cfnArgs = @(
  "cloudformation", "deploy",
  "--stack-name", $Stack,
  "--template-file", $Template,
  "--region", $Region,
  "--capabilities", "CAPABILITY_NAMED_IAM", "CAPABILITY_AUTO_EXPAND",
  "--tags", "Project=OpsCloud", "Environment=lab"
)

if ($Params) {
  # params file dạng [{ "ParameterKey": "X", "ParameterValue": "Y" }]
  $overrides = (Get-Content $Params -Raw | ConvertFrom-Json) |
    ForEach-Object { "$($_.ParameterKey)=$($_.ParameterValue)" }
  if ($overrides) { $cfnArgs += @("--parameter-overrides") + $overrides }
}

Write-Host "Deploying $Stack from $Template ($Region)..." -ForegroundColor Cyan
& aws @cfnArgs
if ($LASTEXITCODE -eq 0) {
  Write-Host "Done. Outputs:" -ForegroundColor Green
  & aws cloudformation describe-stacks --stack-name $Stack --region $Region `
    --query "Stacks[0].Outputs" --output table
}
