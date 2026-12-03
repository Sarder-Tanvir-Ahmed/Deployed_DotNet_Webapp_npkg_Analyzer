# Copyright (c) 2026 Sarder Tanvir Ahmed. NupkgTools. Licensed under the MIT License (see LICENSE).
<#
.SYNOPSIS
  Builds NupkgTools into ready-to-share folders under .\dist, optionally code-signing the exes.

.DESCRIPTION
  dist\NupkgTools-Desktop\NupkgTools.exe   the desktop app (double-click)
  dist\NupkgTools-Cli\nupkgtools.exe       the command line tool

  By default both are self-contained single files: they run on a Windows 10/11 x64 machine
  with NO .NET install needed (bigger files). Use -FrameworkDependent for small files that
  need the .NET 8 Desktop Runtime installed.

  Branding (your name in the exe's Details tab) is always applied; it comes from Directory.Build.props.

  CODE SIGNING (optional, needs a code-signing certificate):
    -Sign with -Thumbprint <thumbprint>        certificate already installed in your Windows cert store
    -Sign with -PfxPath <file.pfx>             certificate in a .pfx file; you are asked for its password
  The name Windows shows as "Verified publisher" is the certificate's subject, not anything in this script.
  Without -Sign nothing is signed. A self-signed certificate works on your own machine only.

.EXAMPLE
  .\publish.ps1
  .\publish.ps1 -FrameworkDependent
  .\publish.ps1 -Sign -Thumbprint 0123ABCD...
  .\publish.ps1 -Sign -PfxPath C:\certs\me.pfx
#>
param(
    [switch]$FrameworkDependent,
    [switch]$Sign,
    [string]$Thumbprint,
    [string]$PfxPath,
    [string]$TimestampUrl = 'http://timestamp.digicert.com'
)

$ErrorActionPreference = 'Stop'
$root = $PSScriptRoot
$sc = if ($FrameworkDependent) { '--no-self-contained' } else { '--self-contained' }

function Get-SigningCert {
    if ($Thumbprint) {
        foreach ($store in 'Cert:\CurrentUser\My', 'Cert:\LocalMachine\My') {
            $c = Get-ChildItem $store -ErrorAction SilentlyContinue | Where-Object { $_.Thumbprint -eq $Thumbprint.Replace(' ', '') }
            if ($c) { return $c | Select-Object -First 1 }
        }
        throw "No certificate with thumbprint $Thumbprint in CurrentUser\My or LocalMachine\My."
    }
    if ($PfxPath) {
        if (-not (Test-Path $PfxPath)) { throw "PFX not found: $PfxPath" }
        $pw = Read-Host "Password for $PfxPath" -AsSecureString
        return [System.Security.Cryptography.X509Certificates.X509Certificate2]::new($PfxPath, $pw)
    }
    throw 'With -Sign you must give -Thumbprint or -PfxPath.'
}

function Sign-File($file, $cert) {
    $args = @{ FilePath = $file; Certificate = $cert; HashAlgorithm = 'SHA256' }
    if ($TimestampUrl) { $args.TimestampServer = $TimestampUrl }   # keeps the signature valid after the cert expires
    $r = Set-AuthenticodeSignature @args
    $status = (Get-AuthenticodeSignature $file).Status
    if ($status -eq 'Valid') { Write-Host "SIGNED   $file  ($($cert.Subject))" }
    elseif ($r.SignerCertificate) { Write-Warning "Signed but not trusted on this machine ($status): $file  (normal for self-signed certificates)" }
    else { throw "Signing failed for ${file}: $($r.StatusMessage)" }
}

function Publish-One($project, $outName, $exeName) {
    $out = Join-Path $root "dist\$outName"
    if (Test-Path $out) { Remove-Item $out -Recurse -Force }
    dotnet publish (Join-Path $root "src\$project") -c Release -r win-x64 $sc `
        -p:PublishSingleFile=true -p:IncludeNativeLibrariesForSelfExtract=true -p:DebugType=None `
        -o $out --nologo -v q
    if ($LASTEXITCODE -ne 0) { throw "publish failed for $project" }
    foreach ($doc in 'LICENSE', 'THIRD-PARTY-NOTICES.md') { Copy-Item (Join-Path $root $doc) $out }   # MIT: keep the notice with every copy
    Write-Host "BUILT    $out"
    if ($script:cert) { Sign-File (Join-Path $out $exeName) $script:cert }
}

$script:cert = if ($Sign) { Get-SigningCert } else { $null }
Publish-One 'NupkgTools.Desktop' 'NupkgTools-Desktop' 'NupkgTools.exe'
Publish-One 'NupkgTools.Cli'     'NupkgTools-Cli'     'nupkgtools.exe'
if (-not $Sign) { Write-Host "`n(not signed: add -Sign with -Thumbprint or -PfxPath once you have a code-signing certificate)" }
Write-Host "`nDone. Share the folders under: $(Join-Path $root 'dist')"
