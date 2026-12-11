$ErrorActionPreference='Stop'
$schema=Split-Path (Split-Path $PSScriptRoot)
Import-Module (Join-Path $schema 'automation/EprLocalAutomation/EprLocalAutomation.psm1') -Force
$module=Get-Module EprLocalAutomation
$defaultTarget=New-PostgresTarget
if($defaultTarget.Port -ne 5433 -or $defaultTarget.Database -ne 'education_provider'){throw 'Default target must match the configured transactional Education Provider database'}
foreach($case in @(@('rebuild-provider-from-local-bau.ps1','education_provider'),@('rebuild-governance-from-local-bau.ps1','governance'),@('rebuild-provider-from-checked-in-sql.ps1','education_provider'))){
    $tokens=$null;$errors=$null
    $ast=[Management.Automation.Language.Parser]::ParseFile((Join-Path $schema ('automation/'+$case[0])),[ref]$tokens,[ref]$errors)
    if($errors.Count){throw "PowerShell parse failed for $($case[0])"}
    $defaults=@{}
    foreach($parameter in $ast.ParamBlock.Parameters){if($null -ne $parameter.DefaultValue -and $parameter.Name.VariablePath.UserPath -in @('PostgresPort','PostgresDatabase')){$defaults[$parameter.Name.VariablePath.UserPath]=$parameter.DefaultValue.SafeGetValue()}}
    if($defaults.PostgresPort -ne 5433 -or $defaults.PostgresDatabase -ne $case[1]){throw "Incorrect transactional defaults for $($case[0])"}
}
& $module {
    $script:ReplicationTestCalls=[Collections.Generic.List[string]]::new()
    $script:ReplicationTestFailure=$false
    $script:ReplicationTestIncludeLegacy=$false
    function script:Invoke-Psql {
        param($Target,$Output,$Command,$FailureMessage,[switch]$Quiet)
        [void]$script:ReplicationTestCalls.Add($Command)
        if($script:ReplicationTestFailure){throw 'Simulated unavailable read server'}
        if($Output -eq 'Scalar'){
            if($script:ReplicationTestIncludeLegacy){return "education_provider_subscription`nestablishment_subscription`ngovernance_subscription"}
            return "education_provider_subscription`ngovernance_subscription"
        }
    }
    function script:Invoke-LocalReplicationRecoveryScript {
        param($Path,$PublisherPort)
        [void]$script:ReplicationTestCalls.Add("publisher:$PublisherPort")
        [void]$script:ReplicationTestCalls.Add('recover-all-tables')
    }
}
$target=New-PostgresTarget -Port 5433 -Database education_provider
$context=Start-LocalReplicationRefresh -Target $target
Complete-LocalReplicationRefresh -Context $context
$calls=& $module {$script:ReplicationTestCalls.ToArray()}
if($calls.Count -ne 5 -or $calls[1] -notlike '*education_provider_subscription DISABLE*' -or $calls[2] -notlike '*governance_subscription DISABLE*' -or $calls[3] -ne 'publisher:5433' -or $calls[4] -ne 'recover-all-tables'){throw 'Incorrect pause/recovery sequence'}
& $module {$script:ReplicationTestCalls.Clear()}
Complete-LocalReplicationRefresh -Context (Start-LocalReplicationRefresh -Target (New-PostgresTarget -Port 5434 -Database education_provider))
$alternateCalls=& $module {$script:ReplicationTestCalls.ToArray()}
if($alternateCalls.Count -ne 5 -or $alternateCalls[3] -ne 'publisher:5434' -or $alternateCalls[4] -ne 'recover-all-tables'){throw 'Replacement publisher port was not passed to recovery'}
& $module {$script:ReplicationTestCalls.Clear();$script:ReplicationTestIncludeLegacy=$true}
Complete-LocalReplicationRefresh -Context (Start-LocalReplicationRefresh -Target $target)
$legacyCalls=& $module {$script:ReplicationTestCalls.ToArray()}
if($legacyCalls.Count -ne 6 -or $legacyCalls[2] -notlike '*establishment_subscription DISABLE*'){
    throw 'The legacy subscription must also be paused during the provider rename'
}
& $module {$script:ReplicationTestIncludeLegacy=$false}
& $module {$script:ReplicationTestCalls.Clear()}
Complete-LocalReplicationRefresh -Context (Start-LocalReplicationRefresh -Target $target -SkipReplication)
Complete-LocalReplicationRefresh -Context (Start-LocalReplicationRefresh -Target (New-PostgresTarget -Port 5432 -Database education_provider_local))
if((& $module {$script:ReplicationTestCalls.Count}) -ne 0){throw 'Opt-out/legacy targets must not touch replication'}
& $module {$script:ReplicationTestFailure=$true}
$failed=$false
try {$null=Start-LocalReplicationRefresh -Target $target}catch{$failed=$true}
if(-not $failed -or (& $module {$script:ReplicationTestCalls.Count}) -ne 1){throw 'Unavailable read server did not stop before mutation'}

# Exercise the actual combined wrapper with harmless stub child loaders.
$sandbox=Join-Path ([IO.Path]::GetTempPath()) ('epr-replication-workflow-'+[guid]::NewGuid().ToString('N'))
[void](New-Item -ItemType Directory -Path (Join-Path $sandbox 'EprLocalAutomation') -Force)
$previousLog=$env:EPR_REPLICATION_WORKFLOW_LOG
$previousFailure=$env:EPR_REPLICATION_WORKFLOW_FAILURE
$previousPort=$env:EPR_REPLICATION_WORKFLOW_PORT
try {
    Copy-Item -LiteralPath (Join-Path $schema 'automation/rebuild-from-local-bau.ps1') -Destination $sandbox
    $stub=@'
function New-BauSource {param($SqlServer,$Database,$SqlUser,$SqlPassword,$UseWindowsAuthentication) @{SqlPassword=$null}}
function New-PostgresTarget {param($PostgresHost,$Port,$Database,$User) @{Port=$Port;Database=$Database;User=$User}}
function Start-LocalReplicationRefresh {param($Target,$SkipReplication) if($Target.Port -ne [int]$env:EPR_REPLICATION_WORKFLOW_PORT){throw 'Wrong replication publisher port'}; Add-Content $env:EPR_REPLICATION_WORKFLOW_LOG pause; @{Enabled=$true}}
function Complete-LocalReplicationRefresh {param($Context) Add-Content $env:EPR_REPLICATION_WORKFLOW_LOG recover}
Export-ModuleMember -Function *
'@
    [IO.File]::WriteAllText((Join-Path $sandbox 'EprLocalAutomation/EprLocalAutomation.psm1'),$stub)
    foreach($domain in @('provider','governance')){
        $database=if($domain -eq 'provider'){'education_provider'}else{'governance'}
        $child=@'
param($SqlServer,$SourceDatabase,$SqlUser,$SqlPassword,$UseWindowsAuthentication,$PostgresHost,$PostgresUser,$FixtureDirectory,$KeepFixture,$PostgresPort,$PostgresDatabase,$PostgresPassword,$ExportFixtureDirectory,[switch]$SkipReplication,[switch]$RetryExcluded)
if(-not $SkipReplication){throw 'Child must defer recovery to the combined wrapper'}
if($PostgresPort -ne [int]$env:EPR_REPLICATION_WORKFLOW_PORT -or $PostgresDatabase -ne '__DATABASE__'){throw 'Child must receive configured transactional target'}
Add-Content $env:EPR_REPLICATION_WORKFLOW_LOG '__DOMAIN__'
if($ExportFixtureDirectory){Add-Content $env:EPR_REPLICATION_WORKFLOW_LOG ('export:'+ $ExportFixtureDirectory)}
if($env:EPR_REPLICATION_WORKFLOW_FAILURE -eq '__DOMAIN__'){throw 'Simulated migration failure'}
'@
        [IO.File]::WriteAllText((Join-Path $sandbox ('rebuild-'+$domain+'-from-local-bau.ps1')),$child.Replace('__DOMAIN__',$domain).Replace('__DATABASE__',$database))
    }
    $env:EPR_REPLICATION_WORKFLOW_LOG=Join-Path $sandbox 'sequence.txt'
    $env:EPR_REPLICATION_WORKFLOW_FAILURE=''
    $env:EPR_REPLICATION_WORKFLOW_PORT='5433'
    & (Join-Path $sandbox 'rebuild-from-local-bau.ps1')
    if(((Get-Content $env:EPR_REPLICATION_WORKFLOW_LOG)-join ',') -ne 'pause,provider,governance,recover'){throw 'Combined recovery was not exactly once after both loads'}
    Clear-Content $env:EPR_REPLICATION_WORKFLOW_LOG
    $env:EPR_REPLICATION_WORKFLOW_PORT='5434'
    & (Join-Path $sandbox 'rebuild-from-local-bau.ps1') -ProviderPort 5434 -GovernancePort 5434
    if(((Get-Content $env:EPR_REPLICATION_WORKFLOW_LOG)-join ',') -ne 'pause,provider,governance,recover'){throw 'Replacement publisher did not replicate after both loads'}
    Clear-Content $env:EPR_REPLICATION_WORKFLOW_LOG
    $failed=$false
    try {& (Join-Path $sandbox 'rebuild-from-local-bau.ps1') -ProviderPort 5434 -GovernancePort 5433}catch{$failed=$true}
    if(-not $failed -or (Get-Content $env:EPR_REPLICATION_WORKFLOW_LOG)){throw 'Mixed publisher ports must fail before database work'}
    $env:EPR_REPLICATION_WORKFLOW_PORT='5433'
    Clear-Content $env:EPR_REPLICATION_WORKFLOW_LOG
    & (Join-Path $sandbox 'rebuild-from-local-bau.ps1') -ExportFixtureDirectory './seed'
    if(((Get-Content $env:EPR_REPLICATION_WORKFLOW_LOG)-join ',') -ne 'pause,provider,export:./seed,governance,recover'){throw 'Selected fixture export must be passed only to Education Provider'}
    Clear-Content $env:EPR_REPLICATION_WORKFLOW_LOG
    $failed=$false
    try {& (Join-Path $sandbox 'rebuild-from-local-bau.ps1') -Governance -ExportFixtureDirectory './seed'}catch{$failed=$true}
    if(-not $failed -or (Get-Content $env:EPR_REPLICATION_WORKFLOW_LOG)){throw 'Governance-only fixture export must fail before database work'}
    foreach($domain in @('Provider','Governance')){
        Clear-Content $env:EPR_REPLICATION_WORKFLOW_LOG
        $arguments=@{};$arguments[$domain]=$true
        & (Join-Path $sandbox 'rebuild-from-local-bau.ps1') @arguments
        if(((Get-Content $env:EPR_REPLICATION_WORKFLOW_LOG)-join ',') -ne ('pause,'+$domain.ToLowerInvariant()+',recover')){throw 'Explicit single-domain selection changed'}
    }
    Clear-Content $env:EPR_REPLICATION_WORKFLOW_LOG
    $disabledRejected=$false
    try {& (Join-Path $sandbox 'rebuild-from-local-bau.ps1') -Provider:$false -Governance:$false}catch{$disabledRejected=$true}
    if(-not $disabledRejected -or (Get-Content $env:EPR_REPLICATION_WORKFLOW_LOG)){throw 'Explicitly disabled domains must fail before database work'}
    Clear-Content $env:EPR_REPLICATION_WORKFLOW_LOG
    $env:EPR_REPLICATION_WORKFLOW_FAILURE='governance'
    $failed=$false
    try {& (Join-Path $sandbox 'rebuild-from-local-bau.ps1')}catch{$failed=$true}
    if(-not $failed -or ((Get-Content $env:EPR_REPLICATION_WORKFLOW_LOG)-join ',') -ne 'pause,provider,governance'){throw 'Recovery ran after a failed combined load'}
    'PASS: automatic pause/recovery, opt-out, legacy targets, preflight failure, combined recovery once, failed-load recovery skipped. No databases changed.'
}finally{
    $env:EPR_REPLICATION_WORKFLOW_LOG=$previousLog
    $env:EPR_REPLICATION_WORKFLOW_FAILURE=$previousFailure
    $env:EPR_REPLICATION_WORKFLOW_PORT=$previousPort
    Get-ChildItem -LiteralPath (Join-Path $sandbox 'EprLocalAutomation') -File|ForEach-Object {Remove-Item -LiteralPath $_.FullName}
    Remove-Item -LiteralPath (Join-Path $sandbox 'EprLocalAutomation')
    Get-ChildItem -LiteralPath $sandbox -File|ForEach-Object {Remove-Item -LiteralPath $_.FullName}
    Remove-Item -LiteralPath $sandbox
}
