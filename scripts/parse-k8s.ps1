param([string]$Path)
$tokens = $null
$parseErrors = $null
[System.Management.Automation.Language.Parser]::ParseFile($Path, [ref]$tokens, [ref]$parseErrors) | Out-Null
foreach ($parseError in $parseErrors) {
  Write-Host ("linea " + $parseError.Extent.StartLineNumber + ": " + $parseError.Message)
}
if ($parseErrors.Count -gt 0) { exit 1 }
Write-Host "PARSE OK"
