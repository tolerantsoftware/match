# Grafana Playbook

Use this playbook to visualize Match metrics in Kubernetes.

## 1) Enable Metrics in Helm

```sh
NS=<namespace>
RELEASE=tolerant-match

helm upgrade --install ${RELEASE} ./helm \
  --namespace ${NS} \
  --reuse-values \
  --set metrics.enabled=true \
  --set metrics.serviceMonitor.enabled=true
```

```powershell
$NS="<namespace>"
$RELEASE="tolerant-match"

helm upgrade --install $RELEASE ./helm `
  --namespace $NS `
  --reuse-values `
  --set metrics.enabled=true `
  --set metrics.serviceMonitor.enabled=true
```

If you do not run Prometheus Operator, keep `metrics.serviceMonitor.enabled=false` and scrape via service annotations.

## 2) Verify Prometheus Scrape

- In Prometheus UI, check `Status -> Targets` and verify Match targets are `UP`.
- Quick probe:

```promql
up{namespace="<namespace>"}
```

## 3) Import Dashboards

Import these JSON files in Grafana:

- Main service/cluster dashboard: `docs/examples/grafana/match-k8s-main-dashboard.json`
- Cluster sync dashboard: `docs/examples/grafana/match-k8s-cluster-sync-dashboard.json`

On import, map `${DS_PROMETHEUS}` to your Prometheus datasource.

## 4) Use Dashboard Variables

- `Namespace`: namespace containing Match pods
- `Pod`: single pod or all pods
- `projectId` (cluster-sync dashboard): project filter (regex)

## 5) Cluster Metrics Added

The cluster-sync dashboard visualizes metrics from service metric binders:

- `cluster.sync.request-dedupe.*`
- `cluster.sync.sync-state-cas.*`
- `cluster.sync.transfer.backpressure.*`
- `cluster.sync.slo.*`

Useful cluster health metrics:

- `cluster.member.state`
- `cluster.project.member-count`
- `cluster.project.state`

State code mapping (`cluster.member.state` / `ClusterMemberState`):

| Code | Meaning |
|---:|---|
| `0` | not available / cluster disabled |
| `1` | `UNCONFIGURED`, `CONFIGURED`, `CONNECTED`, `SPLIT_BRAIN` |
| `4` | `ERROR` |

State code mapping (`cluster.project.state` / `ClusterProjectState`):

| Code | Meaning |
|---:|---|
| `0` | not available / cluster disabled |
| `1` | `UNCONFIGURED`, `CONFIGURED_ACTIVE`, `CONFIGURED_INACTIVE` |
| `2` | `SYNCHRONIZING`, `SYNCHRONIZING_WAITING` |
| `3` | `SYNCHRONIZED` |
| `4` | `ERROR` |
