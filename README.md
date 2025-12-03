# ClickHouse single in Kubernetes with Helm

Helm-чарт для развёртывания **одиночной** (single) инсталляции ClickHouse
в Kubernetes с параметризацией:
- версии ClickHouse (tag Docker-образа)
- списка пользователей и паролей

## Структура

- clickhouse-single/
  - README.md
  - Chart.yaml
  - values.yaml
  - templates/
    - configmap-users.yaml
    - statefulset.yaml
    - service.yaml

## Параметризация

### Версия ClickHouse

В файле `values.yaml`:
    image:
      repository: clickhouse/clickhouse-server
      tag: "24.3"

Меняем `tag` на нужную версию (например, `"23.8"`), затем делаем:

    `helm upgrade ch-single ./ -n clickhouse-single`

### Пользователи и пароли

В том же `values.yaml`:

    users:
      - name: default
        password: ""
        profile: default
        quota: default
        networks:
          - "0.0.0.0/0"

      - name: app_user
        password: "app_pass"
        profile: default
        quota: default
        networks:
          - "0.0.0.0/0"

Список пользователей/паролей можно менять, на основе этого списка
шаблон `configmap-users.yaml` генерирует `users.xml`, который монтируется
в ClickHouse
Здесь пароли хранятся прямо в `values.yaml`, но в проде их стоит переносить хотя бы в Secret

## Установка

Нужны: `kubectl`, `helm`, работающий Kubernetes-кластер

1. Клонируем репозиторий

       git clone https://github.com/CloudCrafter-DeOp/clickhouse-single.git
       cd clickhouse-single

2. Создаём namespace:

       kubectl create namespace clickhouse-single

3. Устанавливаем чарт:

       helm install ch-single ./ -n clickhouse-single

4. Проверяем:

       kubectl get pods -n clickhouse-single
       kubectl get svc  -n clickhouse-single

## Проверка работы

### HTTP

    kubectl -n clickhouse-single port-forward svc/clickhouse 8123:8123

    curl 'http://127.0.0.1:8123/?user=app_user&password=app_pass&query=SELECT+1'

## Обновление версии или пользователей

1. Меняем `image.tag` или блок `users` в `values.yaml`
2. Выполняем:

       helm upgrade ch-single ./ -n clickhouse-single

## Удаление

    helm uninstall ch-single -n clickhouse-single
    kubectl delete namespace clickhouse-single
