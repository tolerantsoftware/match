param(
  [Parameter(Mandatory = $true)][string]$Namespace,
  [Parameter(Mandatory = $true)][string]$Release,
  [Parameter(Mandatory = $true)][string]$ProjectId
)

$podsRaw = kubectl -n $Namespace get pods -l "app.kubernetes.io/name=tolerant-match,app.kubernetes.io/instance=$Release,app.kubernetes.io/component=match" -o jsonpath="{.items[*].metadata.name}"
$pods = $podsRaw -split '\s+' | Where-Object { $_ -ne "" }
$ref = $null

foreach ($p in $pods) {
  $v = kubectl -n $Namespace exec $p -c match -- sh -c "wget -qO- 'http://127.0.0.1:8080/metrics/project.index-size?tag=projectId:$ProjectId'" |
    Select-String -Pattern '"value"\s*:\s*([0-9.]+)' |
    ForEach-Object { $_.Matches[0].Groups[1].Value } |
    Select-Object -First 1

  Write-Host "$p`: project_index_size=$v"

  if ($null -eq $ref -or $ref -eq "") {
    $ref = $v
  } elseif ($null -eq $v -or $v -eq "") {
    Write-Error "Metric read failed on pod $p"
    exit 1
  } elseif ($v -ne $ref) {
    Write-Error "Mismatch detected: $p has $v, expected $ref"
    exit 1
  }
}

Write-Host "All worker pods report identical project_index_size=$ref"
