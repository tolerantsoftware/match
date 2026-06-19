# Initial Load Playbook

Initial load is manual-only.

Target pod:

- default mode: `<release>-match-0`
- master mode (`master.enabled=true`): master pod (`<release>-match-master`)

## Copy Input Data

```sh
kubectl -n <namespace> cp <local-file.csv> <release>-match-0:/opt/tolerant/data/<file.csv> -c match
kubectl -n <namespace> exec <release>-match-0 -c match -- ls -l /opt/tolerant/data
```

```powershell
$NS="<namespace>"
$RELEASE="<release>"
$CSV_FILE=".\input.csv" # relative path to avoid kubectl cp Windows drive-letter parsing issues

kubectl -n $NS cp $CSV_FILE "$RELEASE-match-0:/opt/tolerant/data/<file.csv>" -c match
kubectl -n $NS exec "$RELEASE-match-0" -c match -- ls -l /opt/tolerant/data
```

Master mode example:

```sh
MASTER_POD=$(kubectl -n <namespace> get pods -l "app.kubernetes.io/name=tolerant-match,app.kubernetes.io/instance=<release>,app.kubernetes.io/component=match-master" -o jsonpath="{.items[0].metadata.name}")
kubectl -n <namespace> cp <local-file.csv> ${MASTER_POD}:/opt/tolerant/data/<file.csv> -c match
kubectl -n <namespace> exec ${MASTER_POD} -c match -- ls -l /opt/tolerant/data
```

```powershell
$NS="<namespace>"
$RELEASE="<release>"
$CSV_FILE=".\input.csv" # relative path to avoid kubectl cp Windows drive-letter parsing issues
$MASTER_POD = kubectl -n $NS get pods -l "app.kubernetes.io/name=tolerant-match,app.kubernetes.io/instance=$RELEASE,app.kubernetes.io/component=match-master" -o jsonpath="{.items[0].metadata.name}"

kubectl -n $NS cp $CSV_FILE "${MASTER_POD}:/opt/tolerant/data/<file.csv>" -c match
kubectl -n $NS exec $MASTER_POD -c match -- ls -l /opt/tolerant/data
```

Windows hint:
- prefer relative local file paths for `kubectl cp` (for example `.\input.csv`) instead of `C:\...`.

## Run Initial Load Job

Use `now` or epoch-millis for `dataEpoch`.

```sh
helm upgrade --install tolerant-match ./helm \
  --namespace <namespace> \
  --set upgrade.stopMatchBeforeUpgrade.enabled=false \
  --set initialLoad.job.enabled=true \
  --set initialLoad.job.projectId=matchProject-1 \
  --set initialLoad.job.dataEpoch=now
```

```powershell
$NS="<namespace>"

helm upgrade --install tolerant-match ./helm `
  --namespace $NS `
  --set upgrade.stopMatchBeforeUpgrade.enabled=false `
  --set initialLoad.job.enabled=true `
  --set initialLoad.job.projectId=matchProject-1 `
  --set initialLoad.job.dataEpoch=now
```

## Verify and Disable Job

```sh
kubectl -n <namespace> logs job/tolerant-match-initial-load
kubectl -n <namespace> get jobs

helm upgrade --install tolerant-match ./helm \
  --namespace <namespace> \
  --set initialLoad.job.enabled=false
```

```powershell
$NS="<namespace>"
kubectl -n $NS logs job/tolerant-match-initial-load
kubectl -n $NS get jobs

helm upgrade --install tolerant-match ./helm `
  --namespace $NS `
  --set initialLoad.job.enabled=false
```
