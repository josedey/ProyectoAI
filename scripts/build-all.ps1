#!/usr/bin/env pwsh
[CmdletBinding()]
param(
    [switch]$SkipTests,
    [switch]$Clean = $true
)

$ErrorActionPreference = "Stop"
$rootDir = Split-Path -Parent $PSScriptRoot

Write-Host "========================================" -ForegroundColor Cyan
Write-Host " Multi-Repo Build Workflow" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

function Run-Maven($repoPath, $label, $goal) {
    Write-Host $label -ForegroundColor Yellow
    Push-Location $repoPath
    try {
        $args = @()
        if ($Clean) { $args += "clean" }
        $args += $goal
        if ($SkipTests) { $args += "-DskipTests" }

        & .\mvnw.cmd @args
        if ($LASTEXITCODE -ne 0) { throw "$label FAILED (exit $LASTEXITCODE)" }

        Write-Host "✓ OK" -ForegroundColor Green
    }
    finally {
        Pop-Location
    }
    Write-Host ""
}

Run-Maven "$rootDir\core-platform" "[1/3] core-platform (install)..." "install"
Run-Maven "$rootDir\iam-service"    "[2/3] iam-service (verify)..."   "verify"
Run-Maven "$rootDir\ai-service"     "[3/3] ai-service (verify)..."    "verify"

Write-Host "========================================" -ForegroundColor Cyan
Write-Host " ✓ ALL BUILDS SUCCESSFUL" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Cyan