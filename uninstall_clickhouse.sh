#!/usr/bin/env bash
set -euo pipefail

RELEASE_NAME="${RELEASE_NAME:-ch-single}"
NAMESPACE="${NAMESPACE:-clickhouse-single}"

step () {
echo
echo "==== $* ===="
echo
}

require_cmd () {
	if ! command -v "$1" >/dev/null 2>&1; then
		echo "Ошибеп: команда '$1' отсутствует!"
		exit 1
	fi
}


step "Проверка наличия kubectl & helm"

require_cmd kubectl
require_cmd helm



step "Удаление Helm-релиза"
if helm status "$RELEASE_NAME"  -n "$NAMESPACE" >/dev/null 2>&1; then
	helm uninstall "$RELEASE_NAME" -n "$NAMESPACE"
else
	echo "Релиз не найден"
fi

step "DEL namespace"
if kubectl get namespace "$NAMESPACE" >/dev/null 2>&1; then
	kubectl delete namespace "$NAMESPACE"
else
	echo "Namespace не найден"
fi

echo
echo "Удаление завершено!"
