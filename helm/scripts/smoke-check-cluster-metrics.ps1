param(
  [Parameter(Mandatory = $true)][string]$Namespace,
  [Parameter(Mandatory = $true)][string]$Release,
  [Parameter(Mandatory = $true)][string]$ProjectId
)

$podsRaw = kubectl -n $Namespace get pods -l "app.kubernetes.io/name=tolerant-match,app.kubernetes.io/instance=$Release,app.kubernetes.io/component=match" -o jsonpath="{.items[*].metadata.name}"
$pods = $podsRaw -split '\s+' | Where-Object { $_ -ne "" }
$refMemberCount = $null

foreach ($p in $pods) {
  $memberState = kubectl -n $Namespace exec $p -c match -- sh -c "wget -qO- 'http://127.0.0.1:8080/metrics/cluster.member.state'" |
    Select-String -Pattern '"value"\s*:\s*([0-9.]+)' |
    ForEach-Object { $_.Matches[0].Groups[1].Value } |
    Select-Object -First 1

  $projectMemberCount = kubectl -n $Namespace exec $p -c match -- sh -c "wget -qO- 'http://127.0.0.1:8080/metrics/cluster.project.member-count?tag=projectId:$ProjectId'" |
    Select-String -Pattern '"value"\s*:\s*([0-9.]+)' |
    ForEach-Object { $_.Matches[0].Groups[1].Value } |
    Select-Object -First 1

  $projectState = kubectl -n $Namespace exec $p -c match -- sh -c "wget -qO- 'http://127.0.0.1:8080/metrics/cluster.project.state?tag=projectId:$ProjectId'" |
    Select-String -Pattern '"value"\s*:\s*([0-9.]+)' |
    ForEach-Object { $_.Matches[0].Groups[1].Value } |
    Select-Object -First 1

  Write-Host "$p`: cluster_member_state=$memberState project_member_count=$projectMemberCount project_state=$projectState"

  if ($null -eq $projectMemberCount -or $projectMemberCount -eq "") {
    Write-Error "Metric read failed on pod $p"
    exit 1
  }
  if ($null -eq $refMemberCount -or $refMemberCount -eq "") {
    $refMemberCount = $projectMemberCount
  } elseif ($projectMemberCount -ne $refMemberCount) {
    Write-Error "Mismatch detected: $p has project_member_count=$projectMemberCount, expected $refMemberCount"
    exit 1
  }
}

Write-Host "All worker pods report identical project_member_count=$refMemberCount"
