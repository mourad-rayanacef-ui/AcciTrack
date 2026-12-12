param (
    [string]$Phone,
    [string]$Uid,
    [string]$Plan = "driver_pro",
    [string]$Status = "active",
    [int]$Days = 365,
    [string]$Features = "claims,tow,chat,scene_capture"
)

$argsList = @()
if ($Phone) { $argsList += "--phone", $Phone }
if ($Uid) { $argsList += "--uid", $Uid }
$argsList += "--plan", $Plan
$argsList += "--status", $Status
$argsList += "--days", $Days.ToString()
$argsList += "--features", $Features

$scriptPath = Join-Path $PSScriptRoot "assign_subscription.ts"
node --experimental-strip-types $scriptPath @argsList
