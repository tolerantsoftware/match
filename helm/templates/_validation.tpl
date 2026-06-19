{{- define "tolerant-match.validate.core" -}}
{{- if not (or (eq (include "tolerant-match.dbType" .) "rocksdb") (eq (include "tolerant-match.dbType" .) "postgres") (eq (include "tolerant-match.dbType" .) "mariadb")) }}
{{- fail "invalid configuration: global.db.type must be one of rocksdb, postgres, mariadb" }}
{{- end }}
{{- if not (or (eq .Values.config.managementMode "declarative") (eq .Values.config.managementMode "runtime")) }}
{{- fail "invalid configuration: config.managementMode must be one of declarative, runtime" }}
{{- end }}
{{- end -}}

{{- define "tolerant-match.validate.runtimeConfig" -}}
{{- $isRuntimeConfigMode := eq (include "tolerant-match.isRuntimeConfigMode" .) "true" -}}
{{- if and $isRuntimeConfigMode .Values.persistence.configFiles.enabled }}
{{- fail "invalid configuration: persistence.configFiles.enabled cannot be true when config.managementMode=runtime" }}
{{- end }}
{{- if and $isRuntimeConfigMode (gt (int .Values.replicaCount) 1) (not .Values.persistence.runtimeConfig.existingClaim) (ne .Values.persistence.runtimeConfig.accessMode "ReadWriteMany") }}
{{- fail "invalid configuration: config.managementMode=runtime with replicaCount>1 requires persistence.runtimeConfig.accessMode=ReadWriteMany for chart-managed runtime config PVC (or set persistence.runtimeConfig.existingClaim to a suitable shared claim)" }}
{{- end }}
{{- end -}}

{{- define "tolerant-match.validate.guiIngressSecurityMetrics" -}}
{{- $isMasterMode := eq (include "tolerant-match.isMasterMode" .) "true" -}}
{{- if and $isMasterMode (ne (include "tolerant-match.dbType" .) "rocksdb") }}
{{- fail "invalid configuration: master.enabled=true currently supports only global.db.type=rocksdb" }}
{{- end }}
{{- if and $isMasterMode .Values.containers.gui.enabled }}
{{- fail "invalid configuration: containers.gui.enabled must be false when master.enabled=true (use master.gui.enabled instead)" }}
{{- end }}
{{- if and $isMasterMode .Values.master.gui.enabled (not .Values.master.guiEnabled) }}
{{- fail "invalid configuration: master.gui.enabled=true requires master.guiEnabled=true so backend GUI_ENABLED is enabled on master" }}
{{- end }}
{{- if and (or (and $isMasterMode .Values.master.gui.enabled) (and (not $isMasterMode) .Values.containers.gui.enabled)) (eq (int .Values.containers.gui.port) 8080) }}
{{- fail "invalid configuration: containers.gui.port must not be 8080 when the GUI sidecar is enabled because the Match backend uses port 8080 in the same pod" }}
{{- end }}
{{- if and .Values.ingress.gui.enabled $isMasterMode (not .Values.master.gui.enabled) }}
{{- fail "invalid configuration: ingress.gui.enabled=true with master.enabled=true requires master.gui.enabled=true" }}
{{- end }}
{{- if and .Values.ingress.gui.enabled (not $isMasterMode) (not .Values.containers.gui.enabled) }}
{{- fail "invalid configuration: ingress.gui.enabled=true requires containers.gui.enabled=true" }}
{{- end }}
{{- if and .Values.ingress.gui.enabled (not .Values.ingress.enabled) }}
{{- fail "invalid configuration: ingress.gui.enabled=true requires ingress.enabled=true" }}
{{- end }}
{{- if and .Values.ingress.gui.enabled (eq (len (.Values.ingress.gui.paths | default (list))) 0) }}
{{- fail "invalid configuration: ingress.gui.enabled=true requires ingress.gui.paths with at least one entry" }}
{{- end }}
{{- if and .Values.metrics.serviceMonitor.enabled (not .Values.metrics.enabled) }}
{{- fail "invalid configuration: metrics.serviceMonitor.enabled=true requires metrics.enabled=true" }}
{{- end }}
{{- if and .Values.security.enabled (not .Values.security.oidc.identityProviderUrl) }}
{{- fail "invalid configuration: security.oidc.identityProviderUrl is required when security.enabled=true" }}
{{- end }}
{{- if and .Values.security.enabled (not .Values.security.oidc.realm) }}
{{- fail "invalid configuration: security.oidc.realm is required when security.enabled=true" }}
{{- end }}
{{- if and .Values.security.enabled (not .Values.security.oidc.clientId) }}
{{- fail "invalid configuration: security.oidc.clientId is required when security.enabled=true" }}
{{- end }}
{{- end -}}

{{- define "tolerant-match.validate.databaseCluster" -}}
{{- $isSqlDb := eq (include "tolerant-match.isSqlDb" .) "true" -}}
{{- $isRocksDb := eq (include "tolerant-match.isRocksDb" .) "true" -}}
{{- $isRocksClusterMode := eq (include "tolerant-match.isRocksClusterMode" .) "true" -}}
{{- if and $isSqlDb .Values.global.db.embeddedPagingDatabase.enabled .Values.global.db.host }}
{{- fail "invalid configuration: global.db.host cannot be set when global.db.embeddedPagingDatabase.enabled=true for postgres or mariadb" }}
{{- end }}
{{- if and $isRocksDb (gt (int .Values.replicaCount) 1) (not .Values.global.db.rocksdbCluster.enabled) }}
{{- fail "invalid configuration: global.db.type=rocksdb does not support replicaCount > 1 unless global.db.rocksdbCluster.enabled=true" }}
{{- end }}
{{- if and .Values.global.match.hazelcast.enabled (not (or $isSqlDb $isRocksClusterMode)) }}
{{- fail "invalid configuration: global.match.hazelcast.enabled requires global.db.type=postgres, global.db.type=mariadb, or rocksdb cluster mode" }}
{{- end }}
{{- if and $isRocksClusterMode (not .Values.global.match.hazelcast.enabled) }}
{{- fail "invalid configuration: global.db.rocksdbCluster.enabled=true requires global.match.hazelcast.enabled=true" }}
{{- end }}
{{- end -}}

{{- define "tolerant-match.validate.initialLoadSyncState" -}}
{{- if and .Values.initialLoad.job.enabled (not .Values.initialLoad.job.projectId) }}
{{- fail "invalid configuration: initialLoad.job.projectId is required when initialLoad.job.enabled=true" }}
{{- end }}
{{- if and .Values.initialLoad.job.enabled (not .Values.initialLoad.job.dataEpoch) }}
{{- fail "invalid configuration: initialLoad.job.dataEpoch is required when initialLoad.job.enabled=true" }}
{{- end }}
{{- if and .Values.initialLoad.job.enabled (not (regexMatch "^(now|[0-9]{13,})$" (toString .Values.initialLoad.job.dataEpoch))) }}
{{- fail "invalid configuration: initialLoad.job.dataEpoch must be 'now' or epoch-millis (13+ digits) when initialLoad.job.enabled=true" }}
{{- end }}
{{- if not (or (eq .Values.global.match.syncState.store "file") (eq .Values.global.match.syncState.store "hazelcast") (eq .Values.global.match.syncState.store "jdbc")) }}
{{- fail "invalid configuration: global.match.syncState.store must be one of file, hazelcast, jdbc" }}
{{- end }}
{{- if and (eq .Values.global.match.syncState.store "hazelcast") (not .Values.global.match.hazelcast.enabled) }}
{{- fail "invalid configuration: global.match.syncState.store=hazelcast requires global.match.hazelcast.enabled=true" }}
{{- end }}
{{- if and (eq .Values.global.match.syncState.store "jdbc") (not .Values.global.match.syncState.jdbc.url) }}
{{- fail "invalid configuration: global.match.syncState.jdbc.url is required when global.match.syncState.store=jdbc" }}
{{- end }}
{{- end -}}

{{- define "tolerant-match.validate.hazelcast" -}}
{{- $hzJoinMode := include "tolerant-match.hazelcastJoinMode" . -}}
{{- if not (or (eq .Values.global.match.environmentProfile "k8s") (eq .Values.global.match.environmentProfile "aws") (eq .Values.global.match.environmentProfile "on-prem")) }}
{{- fail "invalid configuration: global.match.environmentProfile must be one of k8s, aws, on-prem" }}
{{- end }}
{{- if and .Values.global.match.hazelcast.enabled (not (or (eq $hzJoinMode "kubernetes") (eq $hzJoinMode "tcp") (eq $hzJoinMode "aws"))) }}
{{- fail "invalid configuration: global.match.hazelcast.joinMode must be one of kubernetes, tcp, aws (or empty for auto)" }}
{{- end }}
{{- if and .Values.global.match.hazelcast.enabled (eq $hzJoinMode "tcp") (eq (len .Values.global.match.hazelcast.tcpMembers) 0) }}
{{- fail "invalid configuration: global.match.hazelcast.tcpMembers must be set for non-k8s Hazelcast discovery" }}
{{- end }}
{{- if and .Values.global.match.hazelcast.enabled (eq $hzJoinMode "aws") (not (eq .Values.global.match.environmentProfile "aws")) }}
{{- fail "invalid configuration: global.match.hazelcast.joinMode=aws requires global.match.environmentProfile=aws" }}
{{- end }}
{{- if and .Values.global.match.hazelcast.enabled (eq $hzJoinMode "aws") (not .Values.global.match.hazelcast.aws.region) }}
{{- fail "invalid configuration: global.match.hazelcast.aws.region is required when global.match.hazelcast.joinMode=aws" }}
{{- end }}
{{- if and .Values.global.match.hazelcast.enabled (eq $hzJoinMode "aws")
      (not .Values.global.match.hazelcast.aws.securityGroupName)
      (or (not .Values.global.match.hazelcast.aws.tagKey) (not .Values.global.match.hazelcast.aws.tagValue)) }}
{{- fail "invalid configuration: for joinMode=aws set hazelcast.aws.securityGroupName or both hazelcast.aws.tagKey and hazelcast.aws.tagValue" }}
{{- end }}
{{- end -}}

{{- define "tolerant-match.validate.guiBasePath" -}}
{{- $guiApiPath := dict "value" (.Values.containers.gui.apiBasePath | default "") -}}
{{- $guiBasePath := dict "value" (.Values.containers.gui.basePath | default "") -}}
{{- range .Values.containers.gui.env }}
  {{- if and (eq .name "API_BASE_PATH") (eq (toString (get $guiApiPath "value")) "") }}
    {{- $_ := set $guiApiPath "value" (toString .value) -}}
  {{- end }}
  {{- if and (eq .name "GUI_BASE_PATH") (eq (toString (get $guiBasePath "value")) "") }}
    {{- $_ := set $guiBasePath "value" (toString .value) -}}
  {{- end }}
{{- end }}
{{- $normalizedGuiBasePath := trimSuffix "/" (trimPrefix "/" (lower (get $guiBasePath "value"))) -}}
{{- if eq (trim (get $guiBasePath "value")) "" }}
{{- fail "invalid configuration: containers.gui.basePath (or GUI_BASE_PATH) must not be empty" }}
{{- end }}
{{- if not (hasPrefix "/" (toString (get $guiBasePath "value"))) }}
{{- fail "invalid configuration: containers.gui.basePath (or GUI_BASE_PATH) must start with '/'" }}
{{- end }}
{{- if and (eq (get $guiApiPath "value") "/") (or (eq (get $guiBasePath "value") "/") (eq (get $guiBasePath "value") "/ ")) }}
{{- fail "invalid configuration: when API_BASE_PATH=/, GUI_BASE_PATH cannot be '/'" }}
{{- end }}
{{- if and (eq (get $guiApiPath "value") "/") (regexMatch "^(api|admin|gui|guiconfig|info|refresh|stop|health|metrics|prometheus|operations|license|configuration|swagger-ui|swagger|routes|execute)$" $normalizedGuiBasePath) }}
{{- fail "invalid configuration: when API_BASE_PATH=/, GUI_BASE_PATH cannot use a reserved backend route segment (api, admin, gui, guiconfig, info, refresh, stop, health, metrics, prometheus, operations, license, configuration, swagger-ui, swagger, routes, execute)" }}
{{- end }}
{{- if .Values.ingress.gui.enabled }}
{{- $guiIngressHasBasePath := dict "value" false -}}
{{- range .Values.ingress.gui.paths }}
  {{- if eq .path (get $guiBasePath "value") }}
    {{- $_ := set $guiIngressHasBasePath "value" true -}}
  {{- end }}
{{- end }}
{{- if not (get $guiIngressHasBasePath "value") }}
{{- fail "invalid configuration: ingress.gui.paths must include containers.gui.basePath (or GUI_BASE_PATH) when ingress.gui.enabled=true" }}
{{- end }}
{{- end }}
{{- end -}}
