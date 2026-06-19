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
REF_MEMBER_COUNT=""

for p in ${PODS}; do
  member_state=$(kubectl -n "${NS}" exec "${p}" -c match -- sh -c "wget -qO- \"http://127.0.0.1:8080/metrics/cluster.member.state\" | sed -n 's/.*\"value\"[[:space:]]*:[[:space:]]*\\([0-9.][0-9.]*\\).*/\\1/p' | head -n1")
  project_member_count=$(kubectl -n "${NS}" exec "${p}" -c match -- sh -c "wget -qO- \"http://127.0.0.1:8080/metrics/cluster.project.member-count?tag=projectId:${PROJECT_ID}\" | sed -n 's/.*\"value\"[[:space:]]*:[[:space:]]*\\([0-9.][0-9.]*\\).*/\\1/p' | head -n1")
  project_state=$(kubectl -n "${NS}" exec "${p}" -c match -- sh -c "wget -qO- \"http://127.0.0.1:8080/metrics/cluster.project.state?tag=projectId:${PROJECT_ID}\" | sed -n 's/.*\"value\"[[:space:]]*:[[:space:]]*\\([0-9.][0-9.]*\\).*/\\1/p' | head -n1")

  echo "${p}: cluster_member_state=${member_state} project_member_count=${project_member_count} project_state=${project_state}"

  if [ -z "${project_member_count}" ]; then
    echo "Metric read failed on pod ${p}"
    exit 1
  fi
  if [ -z "${REF_MEMBER_COUNT}" ]; then
    REF_MEMBER_COUNT="${project_member_count}"
  elif [ "${project_member_count}" != "${REF_MEMBER_COUNT}" ]; then
    echo "Mismatch detected: ${p} has project_member_count=${project_member_count}, expected ${REF_MEMBER_COUNT}"
    exit 1
  fi
done

echo "All worker pods report identical project_member_count=${REF_MEMBER_COUNT}"
