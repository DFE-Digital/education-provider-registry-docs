# Exercise the actual recovery script with simulated SQL; no database connections.
$ErrorActionPreference='Stop'
$workspace=Split-Path (Split-Path (Split-Path (Split-Path (Split-Path $PSScriptRoot))))
$recovery=Join-Path $workspace 'docs/transformation/low-level/ETL/replication-pipeline/native-local/restore-local-replication.ps1'
$text=[IO.File]::ReadAllText($recovery)
$tokens=$null;$errors=$null
$ast=[Management.Automation.Language.Parser]::ParseInput($text,[ref]$tokens,[ref]$errors)
if($errors.Count){throw 'Recovery script does not parse'}
$function=$ast.Find({param($node) $node -is [Management.Automation.Language.FunctionDefinitionAst] -and $node.Name -eq 'Invoke-LocalSql'},$true)
if(-not $function){throw 'SQL boundary not found'}
$stub=@'
function Invoke-LocalSql {
 param([int]$Port,[string]$Database,[string]$Sql)
 if($Database -ne 'read_projection' -and $Port -ne $global:EprRecoveryExpectedPort){throw 'Recovery contacted the wrong publisher port'}
 if($Database -eq 'read_projection' -and $Port -ne 5432){throw 'Recovery changed the read-server port'}
 if($Sql -match '^CREATE SUBSCRIPTION' -and $Sql -notmatch ('port='+$global:EprRecoveryExpectedPort+' ')){throw 'Subscription uses the wrong publisher port'}
 if($Database -eq 'establishment'){throw 'Recovery used the old source database'}
 if($Sql -match 'SELECT string_agg\(a.attname'){
   if($Sql -match 'education_provider.provider'){
     return 'provider_id:uuid,urn:integer,name:text,provider_type_id:integer'
   }
   if($global:EprRecoveryLegacyGovernance -and $Port -eq $global:EprRecoveryExpectedPort){
     return 'governance_appointment_id:uuid,establishment_urn:integer,governance_role_type_id:integer'
   }
   return 'governance_appointment_id:uuid,provider_urn:integer,governance_role_type_id:integer'
 }
 if($Sql -match 'count\(\*\)::text'){return '1|matching-fixture-digest'}
 if($Sql -match "current_setting\('wal_level'\)"){return 'logical'}
 if($Sql -match 'SELECT EXISTS\(SELECT 1 FROM pg_subscription'){
   if($Sql -match "subname='establishment_subscription'"){return 't'}
   return 'f'
 }
 if($Sql -match 'SELECT EXISTS\(SELECT 1 FROM pg_publication'){return 'f'}
 if($Sql -match 'SELECT EXISTS\(SELECT 1 FROM education_provider.provider WHERE urn=999998'){return 'f'}
 if($Sql -match '^SELECT '){
   if($Sql -match 'pg_drop_replication_slot'){[void]$global:EprRecoveryActions.Add('retire-slot')}
   return 't'
 }
 # Capture only action names, never generated replication credentials.
 $action=switch -Regex ($Sql){
   '^ALTER SUBSCRIPTION establishment_subscription DISABLE' {'disable-legacy';break}
   '^ALTER SUBSCRIPTION establishment_subscription SET' {'detach-legacy';break}
   '^DROP SUBSCRIPTION establishment_subscription' {'drop-legacy';break}
   '^CREATE SUBSCRIPTION education_provider_subscription' {'create-provider-subscription';break}
   '^CREATE SUBSCRIPTION governance_subscription' {'create-governance-subscription';break}
   '^INSERT INTO education_provider.provider\(' {'provider-insert';break}
   '^INSERT INTO governance.governance_appointment\(governance_appointment_id,provider_urn,' {'governance-insert';break}
   '^UPDATE governance.governance_appointment SET provider_urn=' {'governance-update';break}
   default {'other-write'}
 }
 [void]$global:EprRecoveryActions.Add($action)
 return ''
}
'@
$rewritten=$text.Substring(0,$function.Extent.StartOffset)+$stub+$text.Substring($function.Extent.EndOffset)
$runner=[scriptblock]::Create($rewritten)
try {
 foreach($publisherPort in @(5433,5434)){
 $global:EprRecoveryExpectedPort=$publisherPort
 foreach($legacyGovernance in @($false,$true)){
   $global:EprRecoveryLegacyGovernance=$legacyGovernance
   $global:EprRecoveryActions=[Collections.Generic.List[string]]::new()
   $failed=$false;$message=''
   try {& $runner -AllDomainTables:$false -PublisherPort $publisherPort}catch{$failed=$true;$message=$_.Exception.Message}
   if($legacyGovernance){
     if(-not $failed -or $message -notlike '*missing provider_urn*' -or $global:EprRecoveryActions.Count){
       throw 'Old Governance schema must fail before subscriptions or data change'
     }
   }else{
     if($failed){throw $message}
     $actual=$global:EprRecoveryActions.ToArray()
     foreach($required in @('disable-legacy','detach-legacy','drop-legacy','retire-slot','create-provider-subscription','create-governance-subscription','provider-insert','governance-insert','governance-update')){
       if($required -notin $actual){throw "Missing renamed recovery action: $required"}
     }
     if(($actual[0..3] -join ',') -ne 'disable-legacy,detach-legacy,drop-legacy,retire-slot'){
       throw 'Legacy subscription must be detached before replacement'
     }
   }
 }
 }
 'PASS: renamed source, subscriptions and probe columns; legacy retirement; old Governance rejected before writes. No databases changed.'
} finally {
 Remove-Variable EprRecoveryLegacyGovernance,EprRecoveryActions,EprRecoveryExpectedPort -Scope Global -ErrorAction SilentlyContinue
}
