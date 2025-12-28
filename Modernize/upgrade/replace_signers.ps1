@'
<#
    replace_signers.ps1
    PowerShell skripta koja automatski zamjenjuje često korištene pozive starog potpisnika
    sa pozivima na Modernize.SignHelper / Modernize.SignAdapter.

    Sigurnost:
    - Skripta pravi .bak kopiju svake izmijenjene .cs datoteke (backup = originalfilename.cs.bak).
    - Ne mijenja datoteke u Modernize folderu.
    - Nakon pokretanja pregledaj izmjene i buildaj projekt prije commita.

    Korištenje:
    - Pokreni iz root foldera repozitorija:
        powershell -ExecutionPolicy Bypass -File .\Modernize\upgrade\replace_signers.ps1
#>

Write-Host "Starting replacement of legacy signing calls..." -ForegroundColor Cyan

$repoRoot = Resolve-Path "."
$excludePattern = "\\Modernize\\"

# Lista zamjena: key = regex pattern, value = replacement
$replacements = @(
    @{ Pattern = '\bOldSignHelper\.SignXmlDocument\s*\('; Replacement = 'Modernize.SignAdapter.SignXmlDocument(' },
    @{ Pattern = '\bOldSignHelper\.Sign\s*\('; Replacement = 'Modernize.SignAdapter.Sign(' },
    @{ Pattern = '\bXmlSigner\.Sign\s*\('; Replacement = 'Modernize.SignAdapter.Sign(' },
    @{ Pattern = '\bDigitalSigner\.SignXml\s*\('; Replacement = 'Modernize.SignAdapter.SignXmlDocument(' },
    @{ Pattern = '\bSigner\.Sign\s*\('; Replacement = 'Modernize.SignAdapter.Sign(' },
    @{ Pattern = '\bSignHelper\.SignXmlDocument\s*\('; Replacement = 'Modernize.SignAdapter.SignXmlDocument(' },
    @{ Pattern = '\bSignInvoice\s*\('; Replacement = 'Modernize.SignAdapter.Sign(' },
    @{ Pattern = '\bSignRequest\s*\('; Replacement = 'Modernize.SignAdapter.Sign(' },
    @{ Pattern = '\bSignBySubjectName\s*\('; Replacement = 'Modernize.SignAdapter.SignBySubjectName(' }
)

# Nađi sve .cs datoteke osim u Modernize folderu
$files = Get-ChildItem -Path $repoRoot -Recurse -Include *.cs | Where-Object { $_.FullName -notmatch $excludePattern }

$modifiedCount = 0
foreach ($file in $files) {
    $text = Get-Content -Raw -LiteralPath $file.FullName
    $original = $text
    $newText = $text

    foreach ($r in $replacements) {
        $pattern = $r.Pattern
        $replacement = $r.Replacement
        $newText = [regex]::Replace($newText, $pattern, $replacement)
    }

    if ($newText -ne $original) {
        $bakPath = $file.FullName + ".bak"
        if (-not (Test-Path $bakPath)) {
            Copy-Item -LiteralPath $file.FullName -Destination $bakPath
            Write-Host "Backup created: $bakPath"
        } else {
            Write-Host "Backup already exists: $bakPath"
        }

        # Sačuvaj izmjene
        Set-Content -LiteralPath $file.FullName -Value $newText -Encoding UTF8
        Write-Host "Modified: $($file.FullName)" -ForegroundColor Green
        $modifiedCount++
    }
}

Write-Host "Replacement finished. Modified files: $modifiedCount" -ForegroundColor Cyan
Write-Host "IMPORTANT: Review .bak files if you need to restore originals." -ForegroundColor Yellow
Write-Host "Now try building the solution and run tests (mock mode). If all good, commit the changes." -ForegroundColor Cyan
'@ | Set-Content -Encoding UTF8 -Path .\Modernize\upgrade\replace_signers.ps1