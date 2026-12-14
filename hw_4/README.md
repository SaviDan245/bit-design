# Лабораторная работа №4. Перенос docker-compose в Kubernetes

## Запуск

Сборка образв приложения:

```bash
cd hw_4
docker build -t health-app:2.0.0 ./app
docker images health-app
```

Создание секрета и деплой:

```bash
cp .env.example .env
kubectl apply -f k8s/namespace.yaml
kubectl -n lab4 create secret generic db-secret --from-env-file=.env
kubectl apply -f k8s/
kubectl -n lab4 get pods,svc,pvc
```

Перед созданием секрета в `.env` нужно поменять пароль `POSTGRES_PASSWORD`.

## Проверка

Приложение доступно через nginx на NodePort 30080:

```bash
curl localhost:30080/health
curl localhost:30080/visits
curl localhost:30080/visits
```

Если NodePort недоступен с хоста, то нужнр пробросить порт:

```bash
kubectl -n lab4 port-forward svc/nginx 8080:80
curl localhost:8080/health
```

Запрос изнутри кластерв:

```bash
kubectl -n lab4 run curl --rm -i --restart=Never --image=curlimages/curl -- sh -c 'curl -s nginx/health; echo; curl -s nginx/visits; echo'
```

Данные сохраняются после пересоздания пода с БД:

```bash
curl localhost:30080/visits
kubectl -n lab4 delete pod db-0
kubectl -n lab4 wait --for=condition=Ready pod/db-0
curl localhost:30080/visits
```

К БД есть доступ только у app и adminer, а из nginx подключиться нельзч:

```bash
kubectl -n lab4 exec deploy/app -- nc -zv -w 3 db 5432
kubectl -n lab4 exec deploy/nginx -- nc -zv -w 3 db 5432
```

Adminer: открыть `http://localhost:30080/adminer/`, система `PostgreSQL`, сервер `db`, логин, пароль и база из `.env`.

## Остановка

Удаление всех ресурсов вместе с данными БД:

```bash
kubectl delete namespace lab4
```

## Скриншоты

![](screenshots/01_deploy.png)
![](screenshots/02_curl.png)
![](screenshots/03_checks.png)
