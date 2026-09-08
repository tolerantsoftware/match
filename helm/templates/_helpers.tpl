{{- define "tolerant-match.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" -}}
{{- end -}}

{{- define "tolerant-match.fullname" -}}
{{- if .Values.fullnameOverride -}}
{{- .Values.fullnameOverride | trunc 63 | trimSuffix "-" -}}
{{- else -}}
{{- $name := default .Chart.Name .Values.nameOverride -}}
{{- if contains $name .Release.Name -}}
{{- .Release.Name | trunc 63 | trimSuffix "-" -}}
{{- else -}}
{{- printf "%s-%s" .Release.Name $name | trunc 63 | trimSuffix "-" -}}
{{- end -}}
{{- end -}}
{{- end -}}

{{- define "tolerant-match.chart" -}}
{{- printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" -}}
{{- end -}}

{{- define "tolerant-match.labels" -}}
helm.sh/chart: {{ include "tolerant-match.chart" . }}
app.kubernetes.io/name: {{ include "tolerant-match.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- end -}}

{{- define "tolerant-match.selectorLabels" -}}
app.kubernetes.io/name: {{ include "tolerant-match.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end -}}

{{- define "tolerant-match.serviceAccountName" -}}
default
{{- end -}}

{{- define "tolerant-match.dbType" -}}
{{- default "rocksdb" .Values.global.db.type -}}
{{- end -}}

{{- define "tolerant-match.dbHost" -}}
{{- $dbType := include "tolerant-match.dbType" . -}}
{{- if or (eq $dbType "postgres") (eq $dbType "mariadb") -}}
{{- if .Values.global.db.host -}}
{{ .Values.global.db.host }}
{{- else if .Values.global.db.embeddedPagingDatabase.enabled -}}
{{- if eq $dbType "mariadb" -}}
{{ include "tolerant-match.fullname" . }}-mariadb
{{- else -}}
{{ include "tolerant-match.fullname" . }}-postgres
{{- end -}}
{{- else if eq $dbType "postgres" -}}
{{ required "global.db.host is required when global.db.type=postgres and global.db.embeddedPagingDatabase.enabled=false" .Values.global.db.host }}
{{- else -}}
{{ required "global.db.host is required when global.db.type=mariadb and global.db.embeddedPagingDatabase.enabled=false" .Values.global.db.host }}
{{- end -}}
{{- else -}}
localhost
{{- end -}}
{{- end -}}

{{- define "tolerant-match.dbPort" -}}
{{- $dbType := include "tolerant-match.dbType" . -}}
{{- $embeddedPagingDb := and (or (eq $dbType "postgres") (eq $dbType "mariadb")) (not .Values.global.db.host) .Values.global.db.embeddedPagingDatabase.enabled -}}
{{- if $embeddedPagingDb -}}
{{- if eq $dbType "postgres" -}}
5432
{{- else -}}
3306
{{- end -}}
{{- else if eq $dbType "postgres" -}}
{{- default 5432 .Values.global.db.port -}}
{{- else if eq $dbType "mariadb" -}}
{{- default 3306 .Values.global.db.port -}}
{{- else -}}
0
{{- end -}}
{{- end -}}

{{- define "tolerant-match.dbJdbcUrl" -}}
{{- $dbType := include "tolerant-match.dbType" . -}}
{{- if eq $dbType "postgres" -}}
{{- printf "jdbc:postgresql://%s:%s/%s" (include "tolerant-match.dbHost" .) (include "tolerant-match.dbPort" .) (default "match" .Values.global.db.name) -}}
{{- else if eq $dbType "mariadb" -}}
{{- printf "jdbc:mariadb://%s:%s/%s" (include "tolerant-match.dbHost" .) (include "tolerant-match.dbPort" .) (default "match" .Values.global.db.name) -}}
{{- else -}}
{{- default "/opt/tolerant/data/paging" .Values.global.db.url -}}
{{- end -}}
{{- end -}}

{{- define "tolerant-match.dbTypeMatch" -}}
{{- $dbType := include "tolerant-match.dbType" . -}}
{{- if eq $dbType "postgres" -}}
POSTGRESQL
{{- else if eq $dbType "mariadb" -}}
MYSQL
{{- else -}}
ROCKS
{{- end -}}
{{- end -}}

{{- define "tolerant-match.matchConfigMapName" -}}
{{- $dbType := include "tolerant-match.dbType" . -}}
{{- if eq $dbType "postgres" -}}
{{ include "tolerant-match.fullname" . }}-match-config-postgres
{{- else if eq $dbType "mariadb" -}}
{{ include "tolerant-match.fullname" . }}-match-config-mariadb
{{- else -}}
{{ include "tolerant-match.fullname" . }}-match-config-rocksdb
{{- end -}}
{{- end -}}

{{- define "tolerant-match.serviceId" -}}
{{- if or (eq (include "tolerant-match.dbType" .) "postgres") (eq (include "tolerant-match.dbType" .) "mariadb") -}}
{{- default "$(POD_NAME)" .Values.global.match.serviceId -}}
{{- else if and (eq (include "tolerant-match.dbType" .) "rocksdb") .Values.global.db.rocksdbCluster.enabled -}}
{{- default "$(POD_NAME)" .Values.global.match.serviceId -}}
{{- else -}}
{{- default (printf "%s-match" (include "tolerant-match.fullname" .)) .Values.global.match.serviceId -}}
{{- end -}}
{{- end -}}

{{- define "tolerant-match.dbTablePrefix" -}}
{{- if or (eq (include "tolerant-match.dbType" .) "postgres") (eq (include "tolerant-match.dbType" .) "mariadb") -}}
{{- default "$(POD_NAME)" .Values.global.db.tablePrefix -}}
{{- else -}}
{{- default "" .Values.global.db.tablePrefix -}}
{{- end -}}
{{- end -}}

{{- define "tolerant-match.dbPasswordSecretName" -}}
{{- default (printf "%s-db-secret" (include "tolerant-match.fullname" .)) .Values.global.db.passwordSecretName -}}
{{- end -}}

{{- define "tolerant-match.dbPasswordSecretKey" -}}
{{- default "db-password" .Values.global.db.passwordSecretKey -}}
{{- end -}}

{{- define "tolerant-match.hazelcastServiceDNS" -}}
{{- default (printf "%s-match-headless" (include "tolerant-match.fullname" .)) .Values.global.match.hazelcast.kubernetesServiceDNS -}}
{{- end -}}

{{- define "tolerant-match.hazelcastJoinMode" -}}
{{- $configured := default "" .Values.global.match.hazelcast.joinMode -}}
{{- if ne $configured "" -}}
{{- $configured -}}
{{- else if eq .Values.global.match.environmentProfile "k8s" -}}
kubernetes
{{- else -}}
tcp
{{- end -}}
{{- end -}}

{{- define "tolerant-match.isSqlDb" -}}
{{- $dbType := include "tolerant-match.dbType" . -}}
{{- if or (eq $dbType "postgres") (eq $dbType "mariadb") -}}true{{- else -}}false{{- end -}}
{{- end -}}

{{- define "tolerant-match.isRocksDb" -}}
{{- if eq (include "tolerant-match.dbType" .) "rocksdb" -}}true{{- else -}}false{{- end -}}
{{- end -}}

{{- define "tolerant-match.isRuntimeConfigMode" -}}
{{- if eq .Values.config.managementMode "runtime" -}}true{{- else -}}false{{- end -}}
{{- end -}}

{{- define "tolerant-match.isMasterMode" -}}
{{- if .Values.master.enabled -}}true{{- else -}}false{{- end -}}
{{- end -}}

{{- define "tolerant-match.isRocksClusterMode" -}}
{{- if and (eq (include "tolerant-match.dbType" .) "rocksdb") .Values.global.db.rocksdbCluster.enabled -}}true{{- else -}}false{{- end -}}
{{- end -}}

{{- define "tolerant-match.renderPvc" -}}
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: {{ .name }}
  {{- if .keepPVCOnUninstall }}
  annotations:
    helm.sh/resource-policy: keep
  {{- end }}
spec:
  accessModes:
    - {{ .accessMode }}
  {{- with .storageClassName }}
  storageClassName: {{ . | quote }}
  {{- end }}
  resources:
    requests:
      storage: {{ .size }}
{{- end -}}

{{- define "tolerant-match.renderMatchEnv" -}}
{{- $root := .root -}}
{{- $dbType := include "tolerant-match.dbType" $root -}}
{{- $isSql := or (eq $dbType "postgres") (eq $dbType "mariadb") -}}
{{- $isRocksdb := eq $dbType "rocksdb" -}}
{{ tpl (toYaml $root.Values.containers.match.envCommon) $root }}
{{ if $isSql }}
{{ with $root.Values.containers.match.envPostgres }}
{{ tpl (toYaml .) $root }}
{{ end }}
{{ else if $isRocksdb }}
{{ with $root.Values.containers.match.envRocksdbCluster }}
{{ tpl (toYaml .) $root }}
{{ end }}
{{ end }}
{{ if $root.Values.global.match.hazelcast.enabled }}
{{ with $root.Values.containers.match.envHazelcast }}
{{ tpl (toYaml .) $root }}
{{ end }}
{{ end }}
- name: TMATCH_CLUSTER_SYNC_STATE_STORE
  value: {{ $root.Values.global.match.syncState.store | quote }}
- name: TMATCH_CLUSTER_ENV_PROFILE
  value: {{ $root.Values.global.match.environmentProfile | quote }}
- name: TMATCH_CLUSTER_SYNC_LEASE_TTL_MILLIS
  value: {{ int $root.Values.global.match.syncLease.ttlMillis | quote }}
- name: TMATCH_CLUSTER_SYNC_LEASE_HEARTBEAT_MILLIS
  value: {{ int $root.Values.global.match.syncLease.heartbeatMillis | quote }}
- name: TMATCH_CLUSTER_FORCED_RESYNC_WAIT_ALL_SYNCHRONIZED_TIMEOUT_MILLIS
  value: {{ int $root.Values.global.match.syncLease.waitAllSynchronizedTimeoutMillis | quote }}
- name: TMATCH_CLUSTER_SYNC_EVENT_WATERMARK_GRACE_MILLIS
  value: {{ int $root.Values.global.match.syncEvent.watermarkGraceMillis | quote }}
- name: TMATCH_CLUSTER_SYNC_EVENT_WATERMARK_CHECK_INTERVAL_MILLIS
  value: {{ int $root.Values.global.match.syncEvent.watermarkCheckIntervalMillis | quote }}
- name: TMATCH_CLUSTER_RECONCILIATION_BLOCK_TIMEOUT_MILLIS
  value: {{ int $root.Values.global.match.syncEvent.reconciliationBlockTimeoutMillis | quote }}
- name: TMATCH_CLUSTER_SYNC_EVENT_RECOVERY_BUFFER_MAX_EVENTS
  value: {{ int $root.Values.global.match.syncEvent.recoveryBufferMaxEvents | quote }}
- name: TMATCH_CLUSTER_SYNC_EVENT_GAP_RECOVERY_MAX_ATTEMPTS
  value: {{ int $root.Values.global.match.syncEvent.gapRecovery.maxAttempts | quote }}
- name: TMATCH_CLUSTER_SYNC_EVENT_GAP_RECOVERY_RETRY_MILLIS
  value: {{ int $root.Values.global.match.syncEvent.gapRecovery.retryMillis | quote }}
- name: TMATCH_CLUSTER_SYNC_EVENT_GAP_RECOVERY_MAX_CONCURRENT_PROJECTS
  value: {{ int $root.Values.global.match.syncEvent.gapRecovery.maxConcurrentProjects | quote }}
- name: TMATCH_CLUSTER_RESYNC_ALLOW_SAME_EPOCH_VERSION_MISMATCH
  value: {{ $root.Values.global.match.initialLoadMetadata.allowSameEpochVersionMismatch | quote }}
- name: TMATCH_CLUSTER_SYNC_STATE_MAP_NAME
  value: {{ $root.Values.global.match.syncState.hazelcastMapName | quote }}
- name: TMATCH_CLUSTER_SYNC_CURSOR_MAP_NAME
  value: {{ $root.Values.global.match.syncState.hazelcastCursorMapName | quote }}
- name: GUI_ENABLED
  value: {{ .guiEnabled | quote }}
- name: TL_PROMETHEUS_METRICS_ENABLED
  value: {{ $root.Values.metrics.enabled | quote }}
- name: SECURITY_ENABLED
  value: {{ $root.Values.security.enabled | quote }}
{{ if $root.Values.security.enabled }}
- name: IDENTITY_PROVIDER_URL
  value: {{ $root.Values.security.oidc.identityProviderUrl | quote }}
- name: INTERNAL_IDENTITY_PROVIDER_URL
  value: {{ $root.Values.security.oidc.identityProviderUrl | quote }}
- name: TOLERANT_REALM
  value: {{ $root.Values.security.oidc.realm | quote }}
- name: TOLERANT_CLIENT_ID
  value: {{ $root.Values.security.oidc.clientId | quote }}
{{ end }}
{{ if eq $root.Values.global.match.syncState.store "jdbc" }}
- name: TMATCH_CLUSTER_SYNC_STATE_JDBC_URL
  value: {{ $root.Values.global.match.syncState.jdbc.url | quote }}
- name: TMATCH_CLUSTER_SYNC_STATE_JDBC_USER
  value: {{ $root.Values.global.match.syncState.jdbc.user | quote }}
- name: TMATCH_CLUSTER_SYNC_STATE_JDBC_TABLE
  value: {{ $root.Values.global.match.syncState.jdbc.table | quote }}
- name: TMATCH_CLUSTER_SYNC_CURSOR_JDBC_TABLE
  value: {{ $root.Values.global.match.syncState.jdbc.cursorTable | quote }}
- name: TMATCH_CLUSTER_SYNC_STATE_JDBC_PASSWORD
  {{- if $root.Values.global.match.syncState.jdbc.passwordSecretName }}
  valueFrom:
    secretKeyRef:
      name: {{ $root.Values.global.match.syncState.jdbc.passwordSecretName | quote }}
      key: {{ $root.Values.global.match.syncState.jdbc.passwordSecretKey | quote }}
  {{- else }}
  value: {{ $root.Values.global.match.syncState.jdbc.password | quote }}
  {{- end }}
{{ end }}
{{- end -}}

{{- define "tolerant-match.renderGuiContainer" -}}
- name: match-gui
  image: {{ .Values.containers.gui.image | quote }}
  imagePullPolicy: {{ .Values.containers.gui.imagePullPolicy | default .Values.image.pullPolicy | quote }}
  ports:
    - containerPort: {{ int .Values.containers.gui.port }}
      name: gui-http
  env:
    - name: GUI_BASE_PATH
      value: {{ .Values.containers.gui.basePath | quote }}
    - name: API_BASE_PATH
      value: {{ .Values.containers.gui.apiBasePath | quote }}
    {{- range .Values.containers.gui.env }}
    {{- if and (ne .name "GUI_BASE_PATH") (ne .name "API_BASE_PATH") }}
    {{- toYaml (list .) | nindent 4 }}
    {{- end }}
    {{- end }}
  {{- with .Values.containers.gui.resources }}
  resources:
    {{- toYaml . | nindent 4 }}
  {{- end }}
  {{- with .Values.containers.gui.securityContext }}
  securityContext:
    {{- toYaml . | nindent 4 }}
  {{- end }}
  {{- with .Values.containers.gui.volumeMounts }}
  volumeMounts:
    {{- toYaml . | nindent 4 }}
  {{- end }}
{{- end -}}

{{- define "tolerant-match.renderConfigProjectedSources" -}}
- configMap:
    name: {{ include "tolerant-match.matchConfigMapName" . }}
{{- if .Values.global.match.hazelcast.enabled }}
- configMap:
    name: {{ include "tolerant-match.fullname" . }}-match-hazelcast-config
{{- end }}
{{- if not .Values.persistence.configFiles.enabled }}
- configMap:
    name: {{ include "tolerant-match.fullname" . }}-match-normalizer
- configMap:
    name: {{ include "tolerant-match.fullname" . }}-match-synonyms
{{- end }}
{{- if .Values.global.match.license }}
- secret:
    name: {{ include "tolerant-match.fullname" . }}-match-license
{{- end }}
{{- end -}}
