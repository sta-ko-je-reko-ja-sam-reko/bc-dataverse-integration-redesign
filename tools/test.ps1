<#
.SYNOPSIS
    Publishes the freshly built app and test packages to the dev container and runs every test.

.DESCRIPTION
    Removes any doubt about which build is running:
      1. Publishes app/ and test/ packages produced by tools\build.ps1 through the dev endpoint, so a package with an
         unchanged version replaces the one already in the container.
      2. Runs all test codeunits of the test app with the AL test runner.
      3. Writes the results to .output\TestResults.xml (full error messages and call stacks) and prints the failures.
    Needs BcContainerHelper. Without -FromHost it also needs an elevated PowerShell (Docker); with -FromHost it talks
    to the container only over HTTP (dev endpoint and client services) and runs from a normal PowerShell.
    Build first with tools\build.ps1.

.PARAMETER ContainerName
    The BC container.

.PARAMETER Credential
    NavUserPassword credential of the container user; prompted when omitted.

.PARAMETER SkipPublish
    Runs the tests against what is already published.

.PARAMETER FromHost
    Runs without Docker: publishes through the dev endpoint over HTTP and runs the tests through client services,
    using the client library of the local BC artifact.

.PARAMETER ArtifactPath
    The local BC artifact, for the client library used by -FromHost.

.PARAMETER TestCodeunit
    Runs only the matching test codeunits (name or ID filter).

.PARAMETER TestFunction
    Runs only the matching test procedures.
#>
[CmdletBinding()]
param(
    [string] $ContainerName = 'bc29loc',
    [pscredential] $Credential = (Get-Credential -Message "User for $ContainerName"),
    [switch] $SkipPublish,
    [switch] $FromHost,
    [string] $ArtifactPath = 'c:\bcartifacts.cache\sandbox\29.0.54011.55616',
    [string] $TestCodeunit = '*',
    [string] $TestFunction = '*'
)

$ErrorActionPreference = 'Stop'
Import-Module BcContainerHelper -DisableNameChecking
$repo = Split-Path $PSScriptRoot -Parent

function Get-Package([string] $projectDir) {
    $manifest = Get-Content (Join-Path $projectDir 'app.json') -Raw | ConvertFrom-Json
    $package = Join-Path $projectDir ("{0}_{1}_{2}.app" -f $manifest.publisher, $manifest.name, $manifest.version)
    if (-not (Test-Path $package)) { throw "$package not found. Run tools\build.ps1 first." }
    Write-Host ("{0} built {1}" -f (Split-Path $package -Leaf), (Get-Item $package).LastWriteTime) -ForegroundColor Cyan
    return @{ Path = $package; Id = $manifest.id }
}

function Publish-OverHttp([string] $packagePath) {
    # PowerShell 5.1 sends credentials only after a challenge, which the dev endpoint does not send: pass the header
    $pair = "{0}:{1}" -f $Credential.UserName, $Credential.GetNetworkCredential().Password
    $authorization = 'Basic ' + [Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes($pair))
    $boundary = [guid]::NewGuid().ToString()
    $encoding = [Text.Encoding]::GetEncoding('iso-8859-1')
    $body = "--$boundary`r`nContent-Disposition: form-data; name=`"file`"; filename=`"$(Split-Path $packagePath -Leaf)`"`r`n" +
        "Content-Type: application/octet-stream`r`n`r`n" + $encoding.GetString([IO.File]::ReadAllBytes($packagePath)) + "`r`n--$boundary--`r`n"
    Invoke-RestMethod -Method Post -Uri "http://${ContainerName}:7049/BC/dev/apps?tenant=default&SchemaUpdateMode=forcesync" `
        -Headers @{ Authorization = $authorization } -ContentType "multipart/form-data; boundary=$boundary" -Body $encoding.GetBytes($body) | Out-Null
}

$app = Get-Package (Join-Path $repo 'app')
$test = Get-Package (Join-Path $repo 'test')

if (-not $SkipPublish) {
    foreach ($package in $app, $test) {
        try {
            if ($FromHost) {
                Publish-OverHttp $package.Path
            }
            else {
                Publish-BcContainerApp -containerName $ContainerName -credential $Credential -appFile $package.Path -useDevEndpoint -skipVerification
            }
            Write-Host ("{0} published to {1}." -f (Split-Path $package.Path -Leaf), $ContainerName)
        }
        catch {
            # every compile gets a new package ID, so the same ID means this exact build is already published
            # (for example from VS Code); anything else is a real failure
            $message = if ($_.ErrorDetails) { $_.ErrorDetails.Message } else { "$_" }
            if ($message -notmatch 'duplicate package ID') { throw $message }
            Write-Host ("{0} is already published in {1}." -f (Split-Path $package.Path -Leaf), $ContainerName) -ForegroundColor Yellow
        }
    }
}

$output = Join-Path $repo '.output'
New-Item -ItemType Directory -Force $output | Out-Null
$results = Join-Path $output 'TestResults.xml'
Remove-Item $results -Force -ErrorAction SilentlyContinue

if ($FromHost) {
    $assemblies = Join-Path $ArtifactPath 'platform\Test Assemblies'
    $appHandling = Join-Path (Split-Path (Get-Module BcContainerHelper).Path -Parent) 'AppHandling'
    . (Join-Path $appHandling 'PsTestFunctions.ps1') -newtonSoftDllPath (Join-Path $assemblies 'Newtonsoft.Json.dll') `
        -clientDllPath (Join-Path $assemblies 'Microsoft.Dynamics.Framework.UI.Client.dll') -clientContextScriptPath (Join-Path $appHandling 'ClientContext.ps1')
    $clientContext = New-ClientContext -serviceUrl "http://$ContainerName/BC/cs?tenant=default" -auth NavUserPassword -credential $Credential `
        -interactionTimeout ([timespan]::FromMinutes(30))
    try {
        Run-Tests -clientContext $clientContext -TestSuite DEFAULT -TestCodeunit $TestCodeunit -TestFunction $TestFunction -ExtensionId $test.Id `
            -XUnitResultFileName $results -detailed -testPage 130455 -connectFromHost | Out-Null
    }
    finally {
        Remove-ClientContext -clientContext $clientContext
    }
}
else {
    # the result file must be in a folder shared with the container
    $sharedResults = Join-Path $bcContainerHelperConfig.hostHelperFolder "Extensions\$ContainerName\TestResults.xml"
    Remove-Item $sharedResults -Force -ErrorAction SilentlyContinue
    Run-TestsInBcContainer -containerName $ContainerName -credential $Credential -extensionId $test.Id -testCodeunit $TestCodeunit `
        -testFunction $TestFunction -XUnitResultFileName $sharedResults -detailed | Out-Null
    Copy-Item $sharedResults $results -Force
}

[xml] $xml = Get-Content $results -Raw
$all = $xml.SelectNodes('//test')
$failed = $xml.SelectNodes("//test[@result='Fail']")
foreach ($node in $failed) {
    Write-Host "`nFAIL $($node.name)" -ForegroundColor Red
    Write-Host $node.failure.message
    Write-Host $node.failure.'stack-trace'
}
Write-Host ("`n{0} tests, {1} failed. Full results: {2}" -f $all.Count, $failed.Count, $results) -ForegroundColor $(if ($failed.Count) { 'Red' } else { 'Green' })
if ($failed.Count) { exit 1 }
