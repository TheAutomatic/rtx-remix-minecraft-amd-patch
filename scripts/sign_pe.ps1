# Ephemeral self-signed Authenticode signing helper for Windows PE binaries.
# Signs unsigned .dll/.exe/.asi/.ocx files with a temporary 5-year RSA-3072/SHA-256
# code-signing certificate in Cert:/CurrentUser/My and removes the private key afterwards.
# Existing embedded signatures are preserved untouched.
#
# Usage:
#   powershell -NoProfile -ExecutionPolicy Bypass -File scripts\sign_pe.ps1 -Path staging
param(
    [Parameter(Mandatory)][string[]]$Path,
    [string]$Subject = 'CN=RTX-Remix-Minecraft-AMD-Patch (self-signed)'
)

$ErrorActionPreference = 'Stop'

if ($PSVersionTable.PSEdition -eq 'Desktop') {
    foreach ($module in @('Microsoft.PowerShell.Utility', 'Microsoft.PowerShell.Security', 'PKI')) {
        Import-Module (Join-Path $PSHOME "Modules/$module/$module.psd1") -ErrorAction Stop
    }
}

function Initialize-SelfSignTrustVerifier {
    if ('SelfSign.PackageTrust' -as [type]) { return }
    Add-Type -TypeDefinition @'
using System;
using System.Runtime.InteropServices;
namespace SelfSign {
    public static class PackageTrust {
        [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)]
        struct FileInfo {
            public uint cbStruct;
            [MarshalAs(UnmanagedType.LPWStr)] public string path;
            public IntPtr file, subject;
        }
        [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)]
        struct TrustData {
            public uint cbStruct;
            public IntPtr callback, sip;
            public uint ui, revocation, choice;
            public IntPtr file;
            public uint action;
            public IntPtr state;
            public IntPtr url;
            public uint flags, uiContext;
            public IntPtr settings;
        }
        [DllImport("wintrust.dll", ExactSpelling = true)]
        static extern int WinVerifyTrust(IntPtr window, ref Guid action, ref TrustData data);
        public static uint Verify(string path) {
            var file = new FileInfo { cbStruct = (uint)Marshal.SizeOf(typeof(FileInfo)), path = path };
            IntPtr memory = Marshal.AllocHGlobal(Marshal.SizeOf(typeof(FileInfo)));
            try {
                Marshal.StructureToPtr(file, memory, false);
                var data = new TrustData {
                    cbStruct = (uint)Marshal.SizeOf(typeof(TrustData)), ui = 2, choice = 1,
                    file = memory, flags = 0x1010 // cache-only URL retrieval, no revocation network requests
                };
                var action = new Guid("00AAC56B-CD44-11d0-8CC2-00C04FC295EE");
                return unchecked((uint)WinVerifyTrust(new IntPtr(-1), ref action, ref data));
            } finally {
                Marshal.DestroyStructure(memory, typeof(FileInfo));
                Marshal.FreeHGlobal(memory);
            }
        }
    }
}
'@
}

function Get-FileSha256Hex([string]$FilePath) {
    $stream = [IO.File]::OpenRead($FilePath)
    $sha = [Security.Cryptography.SHA256]::Create()
    try { return [BitConverter]::ToString($sha.ComputeHash($stream)).Replace('-', '') }
    finally { $stream.Dispose(); $sha.Dispose() }
}

function Assert-AuthenticodePayloadUnchanged([byte[]]$Before, [byte[]]$After) {
    if ($Before.Length -lt 256 -or $After.Length -le $Before.Length -or
        $Before[0] -ne 77 -or $Before[1] -ne 90) { throw 'Not a signable PE binary.' }
    $pe = [BitConverter]::ToInt32($Before, 0x3c)
    if ($pe -lt 64 -or $pe + 184 -gt $Before.Length -or
        [BitConverter]::ToUInt32($Before, $pe) -ne 0x4550) { throw 'Invalid PE header.' }
    $optional = $pe + 24
    $magic = [BitConverter]::ToUInt16($Before, $optional)
    if ($magic -notin @(0x10b, 0x20b)) { throw 'Unsupported PE optional header.' }
    $security = $optional + $(if ($magic -eq 0x20b) { 144 } else { 128 })
    $checksum = $optional + 64
    if ([BitConverter]::ToUInt64($Before, $security) -ne 0) { throw 'Refusing to replace an existing PE certificate.' }
    $certStart = [BitConverter]::ToUInt32($After, $security)
    $certSize = [BitConverter]::ToUInt32($After, $security + 4)
    $aligned = ($Before.LongLength + 7) -band -8L
    if ($certStart -ne $aligned -or $certSize -lt 8 -or $certStart + [long]$certSize -ne $After.LongLength) {
        throw 'Signing changed the PE overlay beyond the Authenticode certificate.'
    }
    $normalized = New-Object byte[] $Before.Length
    [Array]::Copy($After, $normalized, $Before.Length)
    [Array]::Copy($Before, $checksum, $normalized, $checksum, 4)
    [Array]::Copy($Before, $security, $normalized, $security, 8)
    $sha = [Security.Cryptography.SHA256]::Create()
    try {
        if ([BitConverter]::ToString($sha.ComputeHash($Before)) -ne
            [BitConverter]::ToString($sha.ComputeHash($normalized))) { throw 'Signing modified the executable payload.' }
    } finally { $sha.Dispose() }
    for ($i = $Before.LongLength; $i -lt $certStart; $i++) {
        if ($After[$i] -ne 0) { throw 'Unexpected nonzero signing alignment padding.' }
    }
}

$exts = @('.dll', '.exe', '.asi', '.ocx')
$seen = New-Object 'System.Collections.Generic.HashSet[string]' ([StringComparer]::OrdinalIgnoreCase)
$targets = New-Object 'System.Collections.Generic.List[System.IO.FileInfo]'

foreach ($raw in $Path) {
    $resolved = (Resolve-Path -LiteralPath $raw -ErrorAction Stop).Path
    $entry = Get-Item -LiteralPath $resolved -Force -ErrorAction Stop
    if ($entry.Attributes -band [IO.FileAttributes]::ReparsePoint) {
        throw "Refusing to sign through a reparse point: $resolved"
    }
    if ($entry.PSIsContainer) {
        $items = @(Get-ChildItem -LiteralPath $resolved -Recurse -Force)
        if (@($items | Where-Object { $_.Attributes -band [IO.FileAttributes]::ReparsePoint }).Count) {
            throw "Refusing to sign through a reparse point under: $resolved"
        }
        foreach ($item in $items) {
            if (-not $item.PSIsContainer -and $item.Length -gt 0 -and ($exts -contains $item.Extension.ToLowerInvariant())) {
                if ($seen.Add($item.FullName)) { [void]$targets.Add($item) }
            }
        }
    } elseif ($entry.Length -gt 0 -and ($exts -contains $entry.Extension.ToLowerInvariant())) {
        if ($seen.Add($entry.FullName)) { [void]$targets.Add([IO.FileInfo]$entry) }
    }
}

$files = @($targets | Sort-Object FullName)
if (-not $files.Count) { throw 'No release PE binaries found to sign.' }

Initialize-SelfSignTrustVerifier
$now = Get-Date
$cert = New-SelfSignedCertificate -Type CodeSigningCert -Subject $Subject `
    -FriendlyName 'Ephemeral CI self-signing' -CertStoreLocation Cert:/CurrentUser/My `
    -KeyAlgorithm RSA -KeyLength 3072 -HashAlgorithm SHA256 -KeyExportPolicy NonExportable `
    -NotAfter $now.AddYears(5)

try {
    $signed = 0
    $kept = 0
    foreach ($file in $files) {
        $beforeHash = Get-FileSha256Hex $file.FullName
        $signature = Get-AuthenticodeSignature -LiteralPath $file.FullName
        $hasEmbeddedCert = $false
        $peBytes = [IO.File]::ReadAllBytes($file.FullName)
        if ($peBytes.Length -ge 256 -and $peBytes[0] -eq 77 -and $peBytes[1] -eq 90) {
            $peOffset = [BitConverter]::ToInt32($peBytes, 0x3c)
            if ($peOffset -ge 64 -and $peOffset + 184 -le $peBytes.Length) {
                $magic = [BitConverter]::ToUInt16($peBytes, $peOffset + 24)
                $secOffset = $peOffset + 24 + $(if ($magic -eq 0x20b) { 144 } else { 128 })
                if ([BitConverter]::ToUInt64($peBytes, $secOffset) -ne 0) { $hasEmbeddedCert = $true }
            }
        }
        $preserved = ($null -ne $signature.SignerCertificate -and $signature.SignatureType -eq 'Authenticode') -or
                     ($hasEmbeddedCert -and $null -ne $signature.SignerCertificate)
        if (-not $preserved) {
            if ($signature.Status -ne 'NotSigned' -and
                -not ($signature.SignatureType -eq 'Catalog' -and $signature.Status -eq 'Valid')) {
                throw "Invalid unsigned PE: $($file.Name) ($($signature.Status))"
            }
            $signature = $null
            for ($attempt = 1; $attempt -le 5; $attempt++) {
                try {
                    $signature = Set-AuthenticodeSignature -LiteralPath $file.FullName -Certificate $cert -HashAlgorithm SHA256
                    break
                } catch [System.IO.IOException] {
                    if ($attempt -ge 5) { throw }
                    Start-Sleep -Seconds 1
                }
            }
            Assert-AuthenticodePayloadUnchanged $peBytes ([IO.File]::ReadAllBytes($file.FullName))
            if (-not $signature.SignerCertificate -or $signature.SignerCertificate.Thumbprint -ne $cert.Thumbprint) {
                throw "Signing failed: $($file.Name)"
            }
            $signed++
        } else {
            $kept++
        }
        $status = [SelfSign.PackageTrust]::Verify($file.FullName)
        if ($status -notin @([uint32]0, [uint32]0x800B0109L, [uint32]0x800B010AL)) {
            throw ("Authenticode verification failed for {0}: 0x{1:X8}" -f $file.Name, $status)
        }
        $afterHash = Get-FileSha256Hex $file.FullName
        if ($preserved -and $beforeHash -ne $afterHash) { throw 'Existing signature was modified.' }
        Write-Host ("sign_pe.ps1: {0} ({1}, trust=0x{2:X8})" -f $file.Name, $(if ($preserved) { 'kept' } else { 'signed' }), $status)
    }
    Write-Host "sign_pe.ps1: $signed signed, $kept kept with existing signature."
} finally {
    if ($cert -and $cert.Thumbprint) {
        Remove-Item -LiteralPath "Cert:/CurrentUser/My/$($cert.Thumbprint)" -DeleteKey -ErrorAction SilentlyContinue
    }
}
