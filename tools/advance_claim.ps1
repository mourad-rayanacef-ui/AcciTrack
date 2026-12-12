param(
  [Parameter(Mandatory = $true)]
  [string]$Claim,
  [Parameter(Mandatory = $true)]
  [string]$Status,
  [string]$Decision = "",
  [string]$Note = "",
  [string]$Reason = ""
)

$env:FIRESTORE_EMULATOR_HOST = "localhost:8085"
$env:FIREBASE_AUTH_EMULATOR_HOST = "localhost:9099"
if (-not $env:GCLOUD_PROJECT) {
  $env:GCLOUD_PROJECT = "demo-accitrack"
}

$extra = @("--claim", $Claim, "--status", $Status)
if ($Decision) { $extra += @("--decision", $Decision) }
if ($Note) { $extra += @("--note", $Note) }
if ($Reason) { $extra += @("--reason", $Reason) }

Push-Location $PSScriptRoot
node --experimental-strip-types advance_claim.ts @extra
$code = $LASTEXITCODE
Pop-Location
exit $code
