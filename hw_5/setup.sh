#!/bin/bash

cd "$(dirname "$0")"

if [ ! -f .env ]; then
    echo "Ошибка: не найден файл .env, скопируйте .env.example в .env"
    exit 1
fi

source .env

docker compose up -d sonarqube nexus
if [ $? -ne 0 ]; then
    echo "Ошибка: не удалось запустить sonarqube и nexus"
    exit 1
fi

echo "Ожидание запуска sonarqube"
until curl -s localhost:9000/api/system/status | grep -q '"status":"UP"'; do
    sleep 5
done

if [ -z "$SONAR_TOKEN" ]; then
    curl -s -f -u admin:admin -X POST localhost:9000/api/users/change_password \
        --data-urlencode "login=admin" \
        --data-urlencode "previousPassword=admin" \
        --data-urlencode "password=$SONAR_PASSWORD" > /dev/null
    if [ $? -ne 0 ]; then
        echo "Ошибка: не удалось сменить пароль admin в sonarqube"
        exit 1
    fi

    SONAR_TOKEN=$(curl -s -f -u "admin:$SONAR_PASSWORD" -X POST localhost:9000/api/user_tokens/generate \
        --data-urlencode "name=jenkins" | sed 's/.*"token":"\([^"]*\)".*/\1/')
    if [ -z "$SONAR_TOKEN" ]; then
        echo "Ошибка: не удалось создать токен в sonarqube"
        exit 1
    fi

    echo "SONAR_TOKEN=$SONAR_TOKEN" >> .env
    echo "Пароль sonarqube изменён, токен для jenkins сохранён в .env"
fi

echo "Ожидание запуска nexus"
until curl -s -f localhost:8081/service/rest/v1/status/writable > /dev/null; do
    sleep 5
done

NEXUS_INIT_PASSWORD=$(docker compose exec -T nexus cat /nexus-data/admin.password 2>/dev/null)
if [ -n "$NEXUS_INIT_PASSWORD" ]; then
    curl -s -f -u "admin:$NEXUS_INIT_PASSWORD" -X PUT -H "Content-Type: text/plain" \
        --data "$NEXUS_PASSWORD" localhost:8081/service/rest/v1/security/users/admin/change-password
    if [ $? -ne 0 ]; then
        echo "Ошибка: не удалось сменить пароль admin в nexus"
        exit 1
    fi
    echo "Пароль nexus изменён"
fi

curl -s -f -u "admin:$NEXUS_PASSWORD" localhost:8081/service/rest/v1/system/eula \
    | sed 's/"accepted" : false/"accepted" : true/' \
    | curl -s -f -u "admin:$NEXUS_PASSWORD" -X POST -H "Content-Type: application/json" -d @- \
        localhost:8081/service/rest/v1/system/eula
if [ $? -ne 0 ]; then
    echo "Ошибка: не удалось принять лицензионное соглашение nexus"
    exit 1
fi
echo "Лицензионное соглашение nexus принято"

docker compose up -d --build
if [ $? -ne 0 ]; then
    echo "Ошибка: не удалось запустить jenkins"
    exit 1
fi

echo "Готово"
echo "Jenkins: http://localhost:8080"
echo "SonarQube: http://localhost:9000"
echo "Nexus: http://localhost:8081"
