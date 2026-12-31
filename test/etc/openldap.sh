#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/../.." && pwd)"
CONTAINER_NAME="dartdap-openldap"
IMAGE="ghcr.io/kubelauncher/openldap:latest"
LDAP_PORT="${LDAP_PORT:-1389}"
LDAPS_PORT="${LDAPS_PORT:-1636}"

usage() {
  cat <<EOF
Usage: $(basename "$0") [start|stop|restart|status|logs]

Manages a local OpenLDAP Docker container for dartdap integration tests.
Defaults to 'start' if no command is given.

Ports:
  LDAP:  localhost:${LDAP_PORT} -> 389
  LDAPS: localhost:${LDAPS_PORT} -> 636

Credentials (matches test/setup.dart):
  Base DN:  dc=example,dc=com
  Bind DN:  cn=admin,dc=example,dc=com
  Password: password
EOF
}

wait_for_ldap() {
  echo "Waiting for OpenLDAP to be ready..."
  for i in $(seq 1 30); do
    if docker exec "$CONTAINER_NAME" ldapsearch -x -H ldap://localhost:389 \
      -b "dc=example,dc=com" -D "cn=admin,dc=example,dc=com" -w "password" >/dev/null 2>&1; then
      echo "OpenLDAP is ready on localhost:${LDAP_PORT} (LDAP) and localhost:${LDAPS_PORT} (LDAPS)."
      return 0
    fi
    sleep 1
  done
  echo "Timed out waiting for OpenLDAP to start. Recent logs:" >&2
  docker logs "$CONTAINER_NAME" >&2 || true
  return 1
}

start_container() {
  if ! command -v docker >/dev/null 2>&1; then
    echo "Error: docker is not installed or not in PATH." >&2
    exit 1
  fi

  if ! docker info >/dev/null 2>&1; then
    echo "Error: Docker daemon is not running. Please start Docker Desktop." >&2
    exit 1
  fi

  if docker ps -a --format '{{.Names}}' | grep -qx "$CONTAINER_NAME"; then
    if docker ps --format '{{.Names}}' | grep -qx "$CONTAINER_NAME"; then
      echo "Container '$CONTAINER_NAME' is already running."
      wait_for_ldap
      return 0
    else
      echo "Removing stopped container '$CONTAINER_NAME'..."
      docker rm -f "$CONTAINER_NAME" >/dev/null
    fi
  fi

  echo "Starting OpenLDAP container '$CONTAINER_NAME' ($IMAGE)..."
  docker run -d \
    --name "$CONTAINER_NAME" \
    -p "${LDAP_PORT}:389" \
    -p "${LDAPS_PORT}:636" \
    -e LDAP_ORGANISATION="Example" \
    -e LDAP_ROOT="dc=example,dc=com" \
    -e LDAP_ADMIN_PASSWORD="password" \
    -v "${REPO_ROOT}/test/etc/certs:/certs:ro" \
    -v "${REPO_ROOT}/test/etc/init-tls.sh:/docker-entrypoint-initdb.d/01-tls.sh:ro" \
    "$IMAGE" \
    slapd -h "ldap://0.0.0.0:389/ ldaps://0.0.0.0:636/" >/dev/null

  wait_for_ldap
  echo ""
  echo "Run integration tests with:"
  echo "  dart test -t integration --run-skipped -j 1"
}

stop_container() {
  if docker ps -a --format '{{.Names}}' | grep -qx "$CONTAINER_NAME"; then
    echo "Stopping and removing '$CONTAINER_NAME'..."
    docker rm -f "$CONTAINER_NAME" >/dev/null
    echo "Stopped."
  else
    echo "Container '$CONTAINER_NAME' is not running."
  fi
}

cmd="${1:-start}"
case "$cmd" in
  start)
    start_container
    ;;
  stop)
    stop_container
    ;;
  restart)
    stop_container
    start_container
    ;;
  status)
    docker ps -a --filter "name=^/${CONTAINER_NAME}$"
    ;;
  logs)
    docker logs -f "$CONTAINER_NAME"
    ;;
  -h|--help|help)
    usage
    ;;
  *)
    echo "Unknown command: $cmd" >&2
    usage >&2
    exit 1
    ;;
esac
