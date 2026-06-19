# Runtime Config Playbook

Use this playbook when `config.managementMode=runtime` and configuration is edited via GUI/API.

## Prerequisites

- Runtime config PVC is shared across pods (`ReadWriteMany`) for multi-replica deployments, or an existing shared claim is configured.
- GUI sidecar is enabled if you want to edit via browser.
- In master mode, set both `master.gui.enabled=true` and `master.guiEnabled=true` so the GUI sidecar is present and backend `GUI_ENABLED` is turned on.
- Optional bootstrap: with `persistence.runtimeConfig.seedFromConfigMaps.enabled=true` (default), missing runtime files are copied once from chart ConfigMaps and existing files are preserved.

## Enable Runtime + GUI

Preferred ingress routing for GUI is backend `/` plus GUI `/ui` (do not restrict backend to only a subset of paths unless you enumerate all required backend routes).

```sh
NS=<namespace>
RELEASE=tolerant-match

helm upgrade --install ${RELEASE} ./helm \
  --namespace ${NS} \
  --reuse-values \
  --set config.managementMode=runtime \
  --set master.enabled=true \
  --set containers.gui.enabled=false \
  --set master.gui.enabled=true \
  --set master.guiEnabled=true \
  --set ingress.enabled=true \
  --set ingress.gui.enabled=true \
  --set persistence.runtimeConfig.accessMode=ReadWriteMany
```

```powershell
$NS="<namespace>"
$RELEASE="tolerant-match"

helm upgrade --install $RELEASE ./helm `
  --namespace $NS `
  --reuse-values `
  --set config.managementMode=runtime `
  --set master.enabled=true `
  --set containers.gui.enabled=false `
  --set master.gui.enabled=true `
  --set master.guiEnabled=true `
  --set ingress.enabled=true `
  --set ingress.gui.enabled=true `
  --set persistence.runtimeConfig.accessMode=ReadWriteMany
```

## Edit Configuration

Open the GUI through Ingress (preferred) or port-forward the master pod:

```sh
GUI_PORT=8081 # set to 8080 if your GUI image listens on 8080
kubectl -n ${NS} port-forward deployment/${RELEASE}-match-master 18081:${GUI_PORT}
```

```powershell
$GUI_PORT=8081 # set to 8080 if your GUI image listens on 8080
kubectl -n $NS port-forward deployment/$RELEASE-match-master "18081:$GUI_PORT"
```

Then save/apply changes in GUI.

Optional verification:

```sh
kubectl -n ${NS} exec deployment/${RELEASE}-match-master -c match -- ls -l /opt/tolerant/config
```

Quick ingress sanity checks (backend `/` and GUI `/ui`):

```sh
kubectl -n ${NS} get ingress ${RELEASE}-match -o yaml
kubectl -n ${NS} get ingress ${RELEASE}-match -o jsonpath="{.spec.rules[0].http.paths[*].path}"
kubectl -n ${NS} get svc ${RELEASE}-match -o jsonpath="{.spec.ports[*].name}"
```

```powershell
kubectl -n $NS get ingress $RELEASE-match -o yaml
kubectl -n $NS get ingress $RELEASE-match -o jsonpath="{.spec.rules[0].http.paths[*].path}"
kubectl -n $NS get svc $RELEASE-match -o jsonpath="{.spec.ports[*].name}"
```

Expected:
- ingress paths include `/` and `/ui`
- service ports include `http` and `gui-http`

## Reload All Pods

Use explicit rollouts to ensure pods restart and pick up edited runtime files.

```sh
kubectl -n ${NS} rollout restart statefulset/${RELEASE}-match
kubectl -n ${NS} rollout status statefulset/${RELEASE}-match
kubectl -n ${NS} rollout restart deployment/${RELEASE}-match-master
kubectl -n ${NS} rollout status deployment/${RELEASE}-match-master
```

```powershell
kubectl -n $NS rollout restart statefulset/$RELEASE-match
kubectl -n $NS rollout status statefulset/$RELEASE-match
kubectl -n $NS rollout restart deployment/$RELEASE-match-master
kubectl -n $NS rollout status deployment/$RELEASE-match-master
```

## Optional: Disable GUI After Editing

```sh
helm upgrade --install ${RELEASE} ./helm \
  --namespace ${NS} \
  --reuse-values \
  --set master.gui.enabled=false \
  --set master.guiEnabled=false \
  --set containers.gui.enabled=false \
  --set ingress.gui.enabled=false
```

```powershell
helm upgrade --install $RELEASE ./helm `
  --namespace $NS `
  --reuse-values `
  --set master.gui.enabled=false `
  --set master.guiEnabled=false `
  --set containers.gui.enabled=false `
  --set ingress.gui.enabled=false
```
