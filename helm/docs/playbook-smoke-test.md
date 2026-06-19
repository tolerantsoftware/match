# Helm Smoke Test Playbook

Use this quick flow to sanity-check chart rendering and a basic deployment.

## 1) Local chart checks

```sh
helm lint helm
helm template tolerant-match helm > /dev/null
helm unittest ./helm
helm template tolerant-match helm -f helm/docs/examples/values-gui-cluster.yaml > /dev/null
helm template tolerant-match helm -f helm/docs/examples/values-gui-cluster.yaml --set global.db.type=postgres --set global.db.rocksdbCluster.enabled=false > /dev/null
```

```powershell
helm lint helm
helm template tolerant-match helm > $null
helm unittest ./helm
helm template tolerant-match helm -f helm/docs/examples/values-gui-cluster.yaml > $null
helm template tolerant-match helm -f helm/docs/examples/values-gui-cluster.yaml --set global.db.type=postgres --set global.db.rocksdbCluster.enabled=false > $null
```

## 2) Install to a test namespace

```sh
NS=tolerant-match-smoke
RELEASE=tolerant-match-smoke

kubectl create namespace ${NS}

helm upgrade --install ${RELEASE} ./helm \
  --namespace ${NS} \
  --set ingress.enabled=false \
  --set ingress.gui.enabled=false
```

```powershell
$NS="tolerant-match-smoke"
$RELEASE="tolerant-match-smoke"

kubectl create namespace $NS

helm upgrade --install $RELEASE ./helm `
  --namespace $NS `
  --set ingress.enabled=false `
  --set ingress.gui.enabled=false
```

## 3) Verify workloads

```sh
kubectl -n ${NS} get pods
kubectl -n ${NS} rollout status statefulset/${RELEASE}-match
kubectl -n ${NS} get svc
```

```powershell
kubectl -n $NS get pods
kubectl -n $NS rollout status statefulset/$RELEASE-match
kubectl -n $NS get svc
```

## 4) Verify health endpoint

```sh
kubectl -n ${NS} port-forward svc/${RELEASE}-match 18080:8080
curl -f http://127.0.0.1:18080/health/readiness
```

```powershell
kubectl -n $NS port-forward svc/$RELEASE-match 18080:8080
Invoke-WebRequest -UseBasicParsing http://127.0.0.1:18080/health/readiness | Out-Null
```

## 5) Smoke with master/runtime example

If you already ran step 2 with the same `${RELEASE}`, do a reinstall before this step.
Reason: this profile can change immutable `StatefulSet.spec` fields (for example storage-related settings), and Kubernetes rejects in-place updates for those fields.

```sh
helm uninstall ${RELEASE} -n ${NS}
```

PowerShell equivalent:

```powershell
helm uninstall $RELEASE -n $NS
```

```sh
helm upgrade --install ${RELEASE} ./helm \
  --namespace ${NS} \
  -f helm/docs/examples/values-master-runtime.yaml \
  --set metrics.enabled=true \
  --set ingress.enabled=false \
  --set ingress.gui.enabled=false

kubectl -n ${NS} rollout status deployment/${RELEASE}-match-master
kubectl -n ${NS} rollout status statefulset/${RELEASE}-match
```

```powershell
helm upgrade --install $RELEASE ./helm `
  --namespace $NS `
  -f helm/docs/examples/values-master-runtime.yaml `
  --set metrics.enabled=true `
  --set ingress.enabled=false `
  --set ingress.gui.enabled=false

kubectl -n $NS rollout status deployment/$RELEASE-match-master
kubectl -n $NS rollout status statefulset/$RELEASE-match
```

## 6) Run initial load on master

Copy a small CSV input to the master pod, then run the initial-load job:

```sh
PROJECT_ID=matchProject-1
CSV_FILE=/path/to/initial-load.csv

MASTER_POD=$(kubectl -n ${NS} get pods -l "app.kubernetes.io/name=tolerant-match,app.kubernetes.io/instance=${RELEASE},app.kubernetes.io/component=match-master" -o jsonpath="{.items[0].metadata.name}")

kubectl -n ${NS} cp ${CSV_FILE} ${MASTER_POD}:/opt/tolerant/data/initial-load.csv -c match
kubectl -n ${NS} exec ${MASTER_POD} -c match -- ls -l /opt/tolerant/data

helm upgrade --install ${RELEASE} ./helm \
  --namespace ${NS} \
  --reuse-values \
  --set initialLoad.job.enabled=true \
  --set initialLoad.job.projectId=${PROJECT_ID} \
  --set initialLoad.job.dataEpoch=now

kubectl -n ${NS} logs job/${RELEASE}-initial-load -f
```

```powershell
$PROJECT_ID="matchProject-1"
$CSV_FILE=".\initial-load.csv" # relative path to avoid kubectl cp Windows drive-letter parsing issues
$MASTER_POD = kubectl -n $NS get pods -l "app.kubernetes.io/name=tolerant-match,app.kubernetes.io/instance=$RELEASE,app.kubernetes.io/component=match-master" -o jsonpath="{.items[0].metadata.name}"

kubectl -n $NS cp $CSV_FILE "${MASTER_POD}:/opt/tolerant/data/initial-load.csv" -c match
kubectl -n $NS exec $MASTER_POD -c match -- ls -l /opt/tolerant/data

helm upgrade --install $RELEASE ./helm `
  --namespace $NS `
  --reuse-values `
  --set initialLoad.job.enabled=true `
  --set initialLoad.job.projectId=$PROJECT_ID `
  --set initialLoad.job.dataEpoch=now

kubectl -n $NS logs job/$RELEASE-initial-load -f
```

Windows hint:
- prefer relative local file paths for `kubectl cp` (for example `.\initial-load.csv`) instead of `C:\...`.

Disable the one-shot job after execution:

```sh
helm upgrade --install ${RELEASE} ./helm \
  --namespace ${NS} \
  --reuse-values \
  --set initialLoad.job.enabled=false
```

```powershell
helm upgrade --install $RELEASE ./helm `
  --namespace $NS `
  --reuse-values `
  --set initialLoad.job.enabled=false
```

## 7) Check sync on all pods via metric equality

Verify Micronaut metric `project.index-size` is equal on all worker pods for the loaded project.

```sh
./helm/scripts/smoke-check-sync.sh "${NS}" "${RELEASE}" "${PROJECT_ID}"
```

PowerShell equivalent:

```powershell
./helm/scripts/smoke-check-sync.ps1 -Namespace $NS -Release $RELEASE -ProjectId $PROJECT_ID
```

## 8) Check cluster metrics on all pods (when clustering is enabled)

Verify the new cluster gauges are exposed and consistent:

- `cluster.member.state`
- `cluster.project.member-count` (tagged with `projectId`)
- `cluster.project.state` (tagged with `projectId`)

```sh
./helm/scripts/smoke-check-cluster-metrics.sh "${NS}" "${RELEASE}" "${PROJECT_ID}"
```

PowerShell equivalent:

```powershell
./helm/scripts/smoke-check-cluster-metrics.ps1 -Namespace $NS -Release $RELEASE -ProjectId $PROJECT_ID
```

## 9) Cleanup

```sh
helm uninstall ${RELEASE} -n ${NS}
kubectl delete namespace ${NS}
```

```powershell
helm uninstall $RELEASE -n $NS
kubectl delete namespace $NS
```
