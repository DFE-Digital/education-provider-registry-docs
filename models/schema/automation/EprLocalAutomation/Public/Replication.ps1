# Automatic recovery for the configured local transactional/read topology only.
function Start-LocalReplicationRefresh {
    param([Parameter(Mandatory)]$Target,[switch]$SkipReplication)
    if($SkipReplication -or $Target.Database -notin @('education_provider','governance')){
        return [pscustomobject]@{Enabled=$false;ScriptPath=$null}
    }
    if($Target.Port -eq 5432){throw 'Transactional replication requires a separate instance from the read server on port 5432.'}
    if($Target.User -ne 'postgres'){throw 'Automatic local replication recovery uses postgres. Supply -SkipReplication to manage replication separately for another administrator.'}
    $workspaceRoot=Split-Path (Split-Path (Split-Path $script:SchemaRoot))
    $recovery=Join-Path $workspaceRoot 'docs/transformation/low-level/ETL/replication-pipeline/native-local/restore-local-replication.ps1'
    Assert-FileExists -Path $recovery
    $readTarget=[pscustomobject]@{PostgresHost='127.0.0.1';Port=5432;Database='read_projection';User='postgres';Password=$null}
    # Fail before resetting the source if the configured read server is unavailable.
    # A code rename does not rename an existing PostgreSQL subscription.
    $names=(Invoke-Psql -Target $readTarget -Output Scalar -Command "SELECT subname FROM pg_subscription WHERE subname IN ('education_provider_subscription','establishment_subscription','governance_subscription') ORDER BY subname;" -FailureMessage 'Local replication preflight failed') -split '\r?\n'
    Write-Step 'Pausing local logical replication before the source schema reset'
    foreach($name in $names){
        if($name -in @('education_provider_subscription','establishment_subscription','governance_subscription')){
            Invoke-Psql -Target $readTarget -Quiet -Command "ALTER SUBSCRIPTION $name DISABLE;" -FailureMessage "Could not pause $name"
        }
    }
    return [pscustomobject]@{Enabled=$true;ScriptPath=$recovery;PublisherPort=$Target.Port}
}

function Complete-LocalReplicationRefresh {
    param($Context)
    if($null -eq $Context -or -not $Context.Enabled){return}
    Write-Step 'Recreating local publications/subscriptions and verifying all replicated tables'
    Invoke-LocalReplicationRecoveryScript -Path $Context.ScriptPath -PublisherPort $Context.PublisherPort
}

function Invoke-LocalReplicationRecoveryScript {
    param([Parameter(Mandatory)][string]$Path,[Parameter(Mandatory)][int]$PublisherPort)
    & $Path -AllDomainTables -PublisherPort $PublisherPort
}
