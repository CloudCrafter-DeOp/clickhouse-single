#!/usr/bin/env bash
set -euo pipefail

REPO_URL="${REPO_URL:-https://github.com/CloudCrafter-DeOp/clickhouse-single.git}"
CHART_DIR="${CHART_DIR:-clickhouse-single}"
NAMESPACE="${NAMESPACE:-clickhouse-single}"
RELEASE_NAME="${RELEASE_NAME:-ch-single}"

step () {
	echo
	echo "==== $* ===="
	echo
}

require_cmd () {
	if ! command -v "$1" >/dev/null 2>&1; then
		echo "Ошибка: команда '$1' не найдена! Необходимо установить"
		exit 1
	fi
}


step "Check"
require_cmd kubectl
require_cmd helm
require_cmd git


step "Клонирование"

if [ -d "$CHART_DIR" ]; then
	echo "Каталог '$CHART_DIR' уже существует!"
else
	git clone "$REPO_URL" "$CHART_DIR"
fi

cd "$CHART_DIR"

step "Создание namespace '$NAMESPACE'"

if kubectl get namespace "$NAMESPACE" >/dev/null 2>&1; then
	echo "Namespace '$NAMESPACE' уже существует!"
else
	kubectl create namespace "$NAMESPACE"
fi



step "Установка(обновление) helm-релиза"

helm upgrade --install "$RELEASE_NAME" ./ -n "$NAMESPACE"



step "Проверка!"

kubectl get pods -n "$NAMESPACE"
kubectl get svc -n "$NAMESPACE"

echo
echo "Установка Clickhouse Завершена!"
