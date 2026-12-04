# Exercise the actual static wrapper with harmless substitutes for database work.
$ErrorActionPreference='Stop'
$automation=Split-Path $PSScriptRoot
$sandbox=Join-Path ([IO.Path]::GetTempPath()) ('epr-static-replication-'+[guid]::NewGuid().ToString('N'))
$runner=Join-Path $sandbox 'automation'
$previousLog=$env:EPR_STATIC_WORKFLOW_LOG
$previousFailure=$env:EPR_STATIC_WORKFLOW_FAILURE
try {
    [void](New-Item -ItemType Directory -Path (Join-Path $runner 'EprLocalAutomation') -Force)
    Copy-Item -LiteralPath (Join-Path $automation 'rebuild-establishment-from-checked-in-sql.ps1') -Destination $runner
    foreach($relative in @('seed/reorganisation-fixture-selection.json','seed/fixtures/reorganisation-examples-links.csv','seed/fixtures/reorganisation-examples-participants.csv','migration/validate-scripts/validate-static-reorganisation-fixture.sql')){
        $path=Join-Path $sandbox $relative
        [void](New-Item -ItemType Directory -Path (Split-Path $path) -Force)
        [IO.File]::WriteAllText($path,'test input')
    }
    $stub=@'
function Trace($message){Add-Content $env:EPR_STATIC_WORKFLOW_LOG $message}
function New-PostgresTarget {param($PostgresHost,$Port,$Database,$User,$Password) Trace "target:$Port/$Database"; @{Port=$Port;Database=$Database;User=$User}}
function Get-FixtureSelection {param($Path,$Urn) if($Urn){return @{Urns=$Urn}};if($Path){return @{Urns=@(112445,112451)}};@{Urns=@(100018,109613,137603)}}
function Assert-EstablishmentBuildInputs {param([switch]$IncludeReferenceSeed,$FixtureSeedFile) Trace inputs}
function Assert-PostgresConnection {param($Target) Trace connect}
function Start-LocalReplicationRefresh {param($Target,$SkipReplication)
 if($SkipReplication){return @{Enabled=$false}}
 Trace read-check
 if($env:EPR_STATIC_WORKFLOW_FAILURE -eq 'preflight'){throw 'Read projection unavailable'}
 Trace pause
 @{Enabled=$true}
}
function Initialize-EstablishmentDatabase {param($Target,$FixtureSeedFile) Trace schema}
function Get-SelectedEstablishmentFixtureManifest {param($Path)
 Trace manifest
 if($env:EPR_STATIC_WORKFLOW_FAILURE -eq 'manifest'){throw 'Invalid snapshot'}
 @{urns=@(112445,112451)}
}
function Reset-EstablishmentSchema {param($Target) Trace schema}
function Import-SelectedEstablishmentFixture {param($Target,$Path)
 Trace snapshot
 if($env:EPR_STATIC_WORKFLOW_FAILURE -eq 'snapshot'){throw 'Snapshot digest mismatch'}
}
function Test-EstablishmentCoreValidation {param($Target)
 Trace core-tests
 if($env:EPR_STATIC_WORKFLOW_FAILURE -eq 'core-tests'){throw 'Snapshot validation failed'}
}
function Import-CheckedInEstablishmentFixture {param($Target,$SeedFile)
 Trace fixture
 if($env:EPR_STATIC_WORKFLOW_FAILURE -eq 'fixture'){throw 'Fixture load failed'}
}
function Import-CheckedInReorganisationExamples {param($Target) Trace discovery}
function Invoke-EstablishmentTests {param($Target,$Selection,$ApprovalUrn)
 Trace tests
 if($Selection.Urns.Count -ne 5 -or $ApprovalUrn.Count -ne 3){throw 'Scope/approval selection changed'}
 if($env:EPR_STATIC_WORKFLOW_FAILURE -eq 'tests'){throw 'Fixture validation failed'}
}
function Complete-LocalReplicationRefresh {param($Context) if($Context.Enabled){Trace recover}}
Export-ModuleMember -Function *
'@
    [IO.File]::WriteAllText((Join-Path $runner 'EprLocalAutomation/EprLocalAutomation.psm1'),$stub)
    $env:EPR_STATIC_WORKFLOW_LOG=Join-Path $sandbox 'sequence.txt'
    $script=Join-Path $runner 'rebuild-establishment-from-checked-in-sql.ps1'
    foreach($failure in @('','preflight','fixture','tests')){
        $env:EPR_STATIC_WORKFLOW_FAILURE=$failure
        [IO.File]::WriteAllText($env:EPR_STATIC_WORKFLOW_LOG,'')
        $failed=$false
        $failureMessage=''
        try {& $script}catch{$failed=$true;$failureMessage=$_.Exception.Message}
        $actual=(Get-Content $env:EPR_STATIC_WORKFLOW_LOG)-join ','
        $expected=switch($failure){
            '' {'target:5433/establishment,inputs,connect,read-check,pause,schema,fixture,discovery,tests,recover'}
            'preflight' {'target:5433/establishment,inputs,connect,read-check'}
            'fixture' {'target:5433/establishment,inputs,connect,read-check,pause,schema,fixture'}
            'tests' {'target:5433/establishment,inputs,connect,read-check,pause,schema,fixture,discovery,tests'}
        }
        if($actual -ne $expected -or $failed -ne ($failure -ne '')){throw "Incorrect static migration sequence for '$failure': $actual; $failureMessage"}
    }
    $env:EPR_STATIC_WORKFLOW_FAILURE=''
    [IO.File]::WriteAllText($env:EPR_STATIC_WORKFLOW_LOG,'')
    & $script -PostgresPort 5432 -PostgresDatabase establishment_local -SkipReplication
    if(((Get-Content $env:EPR_STATIC_WORKFLOW_LOG)-join ',') -ne 'target:5432/establishment_local,inputs,connect,schema,fixture,discovery,tests'){
        throw 'Explicit isolated target/replication opt-out did not work'
    }
    foreach($failure in @('','manifest','snapshot','core-tests')){
        $env:EPR_STATIC_WORKFLOW_FAILURE=$failure
        [IO.File]::WriteAllText($env:EPR_STATIC_WORKFLOW_LOG,'')
        $failed=$false
        try {& $script -SnapshotFile snapshot.sql}catch{$failed=$true}
        $actual=(Get-Content $env:EPR_STATIC_WORKFLOW_LOG)-join ','
        $expected=switch($failure){
            '' {'target:5433/establishment,manifest,inputs,connect,read-check,pause,schema,snapshot,core-tests,recover'}
            'manifest' {'target:5433/establishment,manifest'}
            'snapshot' {'target:5433/establishment,manifest,inputs,connect,read-check,pause,schema,snapshot'}
            'core-tests' {'target:5433/establishment,manifest,inputs,connect,read-check,pause,schema,snapshot,core-tests'}
        }
        if($actual -ne $expected -or $failed -ne ($failure -ne '')){throw "Incorrect snapshot sequence for '$failure': $actual"}
    }
    # Default discovery of the checked-in snapshot must use the same path.
    $env:EPR_STATIC_WORKFLOW_FAILURE=''
    [IO.File]::WriteAllText((Join-Path $sandbox 'seed/seed-selected-establishment-fixture.sql'),'test snapshot')
    [IO.File]::WriteAllText($env:EPR_STATIC_WORKFLOW_LOG,'')
    & $script
    if(((Get-Content $env:EPR_STATIC_WORKFLOW_LOG)-join ',') -ne 'target:5433/establishment,manifest,inputs,connect,read-check,pause,schema,snapshot,core-tests,recover'){
        throw 'Default snapshot selection failed'
    }
    [IO.File]::WriteAllText($env:EPR_STATIC_WORKFLOW_LOG,'')
    $failed=$false
    try {& $script -SnapshotFile snapshot.sql -SeedFile seed-establishment-fixture.sql}catch{$failed=$true}
    if(-not $failed -or ((Get-Content $env:EPR_STATIC_WORKFLOW_LOG)-join ',') -ne 'target:5433/establishment'){
        throw 'Conflicting fixture modes must fail before database work'
    }
    'PASS: static transactional defaults; preflight before mutation; pause/load/validate/recover ordering; no recovery after failure; explicit opt-out. No databases changed.'
} finally {
    $env:EPR_STATIC_WORKFLOW_LOG=$previousLog
    $env:EPR_STATIC_WORKFLOW_FAILURE=$previousFailure
    $resolved=[IO.Path]::GetFullPath($sandbox)
    $tempRoot=[IO.Path]::GetFullPath([IO.Path]::GetTempPath())
    if(-not $resolved.StartsWith($tempRoot,[StringComparison]::OrdinalIgnoreCase) -or (Split-Path $resolved -Leaf) -notlike 'epr-static-replication-*'){
        throw 'Unexpected test cleanup path'
    }
    if(Test-Path -LiteralPath $resolved){Remove-Item -LiteralPath $resolved -Recurse -Force}
}
