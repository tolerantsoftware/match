# Cluster Environment Variables Appendix

This appendix documents backend cluster environment variables relevant for Kubernetes deployments of the chart.

## Chart-managed variables

These are rendered by this chart from `values.yaml`:

- `TLMATCH_SERVICE_ID`: stable node identity used by Match (`global.match.serviceId` or pod name in SQL modes)
- `CLUSTER_SYNC_SERVICE_PORT`: sync socket port (`global.match.clusterSyncServicePort`)
- `HAZELCAST_PORT`: Hazelcast member port (`global.match.hazelcast.port`)
- `HAZELCAST_CLUSTER_NAME`: Hazelcast cluster name (`global.match.hazelcast.clusterName`)
- `POD_NAME`: pod name from Kubernetes fieldRef (set when Hazelcast is enabled)
- `TMATCH_CLUSTER_SYNC_STATE_STORE`: sync state backend (`global.match.syncState.store`)
- `TMATCH_CLUSTER_ENV_PROFILE`: deployment profile for cluster transfer defaults (`global.match.environmentProfile`)
- `TMATCH_CLUSTER_SYNC_LEASE_TTL_MILLIS`: distributed sync lease TTL (`global.match.syncLease.ttlMillis`)
- `TMATCH_CLUSTER_SYNC_LEASE_HEARTBEAT_MILLIS`: sync lease heartbeat interval (`global.match.syncLease.heartbeatMillis`)
- `TMATCH_CLUSTER_FORCED_RESYNC_WAIT_ALL_SYNCHRONIZED_TIMEOUT_MILLIS`: max wait for all peers to be synchronized before forced rollout (`global.match.syncLease.waitAllSynchronizedTimeoutMillis`)
- `TMATCH_CLUSTER_SYNC_EVENT_WATERMARK_GRACE_MILLIS`: stable watermark-lag grace period (`global.match.syncEvent.watermarkGraceMillis`)
- `TMATCH_CLUSTER_SYNC_EVENT_WATERMARK_CHECK_INTERVAL_MILLIS`: interval for watermark lag checks (`global.match.syncEvent.watermarkCheckIntervalMillis`)
- `TMATCH_CLUSTER_RECONCILIATION_BLOCK_TIMEOUT_MILLIS`: maximum wait for a complete bidirectional reconciliation block (default `10800000`, three hours; `global.match.syncEvent.reconciliationBlockTimeoutMillis`)
- `TMATCH_CLUSTER_SYNC_EVENT_RECOVERY_BUFFER_MAX_EVENTS`: maximum live events buffered by one recovering project (`global.match.syncEvent.recoveryBufferMaxEvents`)
- `TMATCH_CLUSTER_SYNC_EVENT_GAP_RECOVERY_MAX_ATTEMPTS`: bounded recovery attempts across synchronized donors (`global.match.syncEvent.gapRecovery.maxAttempts`)
- `TMATCH_CLUSTER_SYNC_EVENT_GAP_RECOVERY_RETRY_MILLIS`: initial gap-recovery retry delay before exponential backoff (`global.match.syncEvent.gapRecovery.retryMillis`)
- `TMATCH_CLUSTER_SYNC_EVENT_GAP_RECOVERY_MAX_CONCURRENT_PROJECTS`: maximum concurrent project gap recoveries per service (`global.match.syncEvent.gapRecovery.maxConcurrentProjects`)
- `TMATCH_CLUSTER_RESYNC_ALLOW_SAME_EPOCH_VERSION_MISMATCH`: same-epoch metadata mismatch policy override (`global.match.initialLoadMetadata.allowSameEpochVersionMismatch`)
- `TMATCH_CLUSTER_SYNC_STATE_MAP_NAME`: Hazelcast map name for sync state (`global.match.syncState.hazelcastMapName`)
- `TMATCH_CLUSTER_SYNC_CURSOR_MAP_NAME`: Hazelcast map name for sync transfer cursors (`global.match.syncState.hazelcastCursorMapName`)
- `TMATCH_CLUSTER_SYNC_STATE_JDBC_URL`: JDBC URL for sync state (`global.match.syncState.jdbc.url`, only for `store=jdbc`)
- `TMATCH_CLUSTER_SYNC_STATE_JDBC_USER`: JDBC user for sync state (`global.match.syncState.jdbc.user`, only for `store=jdbc`)
- `TMATCH_CLUSTER_SYNC_STATE_JDBC_PASSWORD`: JDBC password for sync state (`global.match.syncState.jdbc.password` or secret ref, only for `store=jdbc`)
- `TMATCH_CLUSTER_SYNC_STATE_JDBC_TABLE`: JDBC table for sync state (`global.match.syncState.jdbc.table`, only for `store=jdbc`)
- `TMATCH_CLUSTER_SYNC_CURSOR_JDBC_TABLE`: JDBC table for sync transfer cursors (`global.match.syncState.jdbc.cursorTable`, only for `store=jdbc`)
- `GUI_ENABLED`: enables GUI-related backend mode (`containers.gui.enabled` for worker mode, `master.guiEnabled` for master backend)

## Advanced tuning variables (application defaults)

These are read by cluster code with built-in defaults. The chart does not expose dedicated values for them by default.

- `TMATCH_CLUSTER_MAX_RETRIES` (default `3`)
- `TMATCH_CLUSTER_CONNECT_TIMEOUT_MILLIS` (default `10000`)
- `TMATCH_CLUSTER_SOCKET_READ_TIMEOUT_MILLIS` (default `120000`)
- `TMATCH_CLUSTER_MAX_RESULT_LINES` (default `2000000`)
- `TMATCH_CLUSTER_MAX_RESULT_BYTES` (default `536870912`)
- `TMATCH_CLUSTER_SERVICE_READ_MAX_RETRIES` (default `3`)
- `TMATCH_CLUSTER_SERVICE_SOCKET_READ_TIMEOUT_MILLIS` (default `120000`)
- `TMATCH_CLUSTER_SERVICE_REQUEST_CACHE_SIZE` (default `2000`)
- `TMATCH_CLUSTER_SERVICE_REQUEST_CACHE_TTL_MILLIS` (default `120000`)
- `TMATCH_CLUSTER_TRANSFER_FRAGMENT_MAX_RETRIES` (default `3`)
- `TMATCH_CLUSTER_TRANSFER_FRAGMENT_RETRY_BACKOFF_MILLIS` (default `100`)
- `TMATCH_CLUSTER_TRANSFER_FRAGMENT_WINDOW_SIZE` (default `8`)
- `TMATCH_CLUSTER_TRANSFER_ADAPTIVE_ENABLED` (default `true`)
- `TMATCH_CLUSTER_TRANSFER_ADAPTIVE_MIN_PARALLELISM` (default `1`)
- `TMATCH_CLUSTER_TRANSFER_GLOBAL_MAX_INFLIGHT` (default `32`)
- `TMATCH_CLUSTER_TRANSFER_PER_PROJECT_MAX_INFLIGHT` (default `8`)
- `TMATCH_CLUSTER_TRANSFER_BACKPRESSURE_WAIT_MILLIS` (default `30000`)
- `TMATCH_CLUSTER_LISTENER_WAIT_ACCEPT_MILLIS` (default `1000`)
- `TMATCH_CLUSTER_LISTENER_WAIT_STOP_SERVICES_CYCLE_MILLIS` (default `50`)
- `TMATCH_CLUSTER_LISTENER_WAIT_STOP_SERVICES_MAX_MILLIS` (default `5000`)
- `TMATCH_CLUSTER_LISTENER_MAX_COUNT_RETRY_CONNECTION` (default `65`)
- `TMATCH_CLUSTER_LISTENER_SLEEP_RETRY_CONNECTION_MILLIS` (default `1000`)
- `TMATCH_CLUSTER_ROCKSDB_CHECKPOINT_FILE_FRAGMENT_SIZE_BYTES` (default `1048576`)
- `TMATCH_CLUSTER_TRANSFER_PARALLELISM` (optional bounded parallelism override for transfer-heavy syncs; capped at half the runtime service thread count)
- `PLATFORM` (optional; defaults internally to `"<platform not defined>"` if unset)

Test-only variable used by cluster synchronization tests:

- `ENV_SYNC_WAIT_TIME` (adds artificial delay before sync completion)
- `ENV_SYNC_EVENT_TEST_FAULT_INJECTION_ENABLED` (master opt-in required before sync-event drop, receiver-drop, donor-selection, or recovery-pause test hooks are honored)
