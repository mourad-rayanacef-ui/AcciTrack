param(
  [string]$SchemaPath = "..\apps\mobile\assets\forms\claim_form.v1.json"
)
$env:FIRESTORE_EMULATOR_HOST = "localhost:8085"
$env:GCLOUD_PROJECT = "accitrack-dev"
Push-Location $PSScriptRoot
node --experimental-strip-types publish_form_schema.ts $SchemaPath
$code = $LASTEXITCODE
Pop-Location
exit $code
