# Лабораторная работа №5. Jenkins

## Запуск

```bash
cd hw_5
cp .env.example .env
./setup.sh
docker compose ps
```

В `.env` нужно поменять пароли.

Дальше открыть http://localhost:8080, войти как `admin` с паролем `JENKINS_ADMIN_PASSWORD` и запустить job `build` ("Собрать сейчас"). После неё автоматически запустится `deploy`.

Задеплоить конкретную версию: job `deploy`, "Собрать с параметрами", `VERSION`, например `1.0.1`.

## Проверка

Приложение на хосте:

```bash
curl localhost:8088/health
curl localhost:8088/visits
docker compose exec app-server cat /opt/app/app.pid
docker compose exec app-server tail /opt/app/logs/app.log
```

Артефакты в nexus:

```bash
curl -u admin:<NEXUS_PASSWORD> "localhost:8081/service/rest/v1/search?repository=maven-releases&name=health-app"
```

Результаты:
- отчёт allure: job `build`, сборка, "Allure Report"
- анализ кода: http://localhost:9000/dashboard?id=health-app
- артефакты: http://localhost:8081/#browse/browse:maven-releases

## Остановка

```bash
docker compose down
```

С удалением всех данных:

```bash
docker compose down -v
```
