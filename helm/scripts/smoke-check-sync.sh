#!/usr/bin/env sh
set -eu

if [ "${1:-}" = "" ] || [ "${2:-}" = "" ] || [ "${3:-}" = "" ]; then
  echo "Usage: $0 <namespace> <release> <project_id>"
  exit 2
fi

NS="$1"
RELEASE="$2"
PROJECT_ID="$3"

PODS=$(kubectl -n "${NS}" get pods -l "app.kubernetes.io/name=tolerant-match,app.kubernetes.io/instance=${RELEASE},app.kubernetes.io/component=match" -o jsonpath="{.items[*].metadata.name}")
REF=""

for p in ${PODS}; do
  v=$(kubectl -n "${NS}" exec "${p}" -c match -- sh -c "wget -qO- \"http://127.0.0.1:8080/metrics/project.index-size?tag=projectId:${PROJECT_ID}\" | sed -n 's/.*\"value\"[[:space:]]*:[[:space:]]*\\([0-9.][0-9.]*\\).*/\\1/p' | head -n1")
  echo "${p}: project_index_size=${v}"
  if [ -z "${REF}" ]; then
    REF="${v}"
  elif [ -z "${v}" ]; then
    echo "Metric read failed on pod ${p}"
    exit 1
  elif [ "${v}" != "${REF}" ]; then
    echo "Mismatch detected: ${p} has ${v}, expected ${REF}"
    exit 1
  fi
done

echo "All worker pods report identical project_index_size=${REF}"
