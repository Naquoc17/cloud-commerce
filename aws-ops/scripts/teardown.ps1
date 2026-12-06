<#
.SYNOPSIS
  Xóa một CloudFormation stack OpsCloud để tránh phí. Chạy SAU mỗi lab.
.EXAMPLE
  .\scripts\teardown.ps1 -Stack opscloud-s1-network
#>
param(
  [Parameter(Mandatory = $true)][string]$Stack,
  [string]$Region = "us-east-1"
)

$ErrorActionPreference = "Stop"

Write-Host "Deleting stack $Stack ($Region)..." -ForegroundColor Yellow
& aws cloudformation delete-stack --stack-name $Stack --region $Region
if ($LASTEXITCODE -ne 0) { throw "delete-stack failed" }

Write-Host "Waiting for delete to complete..." -ForegroundColor Yellow
& aws cloudformation wait stack-delete-complete --stack-name $Stack --region $Region
Write-Host "Stack $Stack deleted." -ForegroundColor Green
