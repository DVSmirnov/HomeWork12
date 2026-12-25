# opencart-tests-docker-jenkins

Учебный проект по автоматизации тестирования веб-интерфейса на Python.

UI-тесты интернет-магазина [OpenCart](https://www.opencart.com/) (версия 3) на Selenium и pytest
по паттерну Page Object, с отчётами Allure, логами по каждому тесту и возможностью запуска
в Selenium Grid или Selenoid.

Отличие от [opencart-selenium-allure-tests](https://github.com/DVSmirnov/opencart-selenium-allure-tests):
тесты те же, добавлены запуск в Docker и пайплайн Jenkins.

Что проверяется:

- вход в админку;
- открытие формы нового товара, добавление и удаление товара;
- регистрация, вход и выход покупателя;
- смена валюты (фунт, доллар, евро).

## Что нужно

- Python 3 и один из браузеров: Chrome, Firefox. 
- Запущенный магазин OpenCart 3 с демо-данными. Как его поднять в Docker, написано в проекте
  [opencart-selenium-smoke-tests](https://github.com/DVSmirnov/opencart-selenium-smoke-tests),
  папка `docker`.
- Логин и пароль администратора магазина (те, что заданы при установке).

## Запуск

```
python -m venv .venv
.venv\Scripts\activate
pip install -r requirements.txt
pytest --admin_user ЛОГИН --admin_password ПАРОЛЬ
```

Тесты независимы друг от друга, поэтому их можно запускать параллельно:

```
pytest -n 2 --admin_user ЛОГИН --admin_password ПАРОЛЬ
```

## Запуск в Docker

Магазин должен быть запущен. Команды выполняются по очереди:

```
docker run -d --name selenium -p 4444:4444 --shm-size=2g --add-host=host.docker.internal:host-gateway selenium/standalone-chrome
docker build -t opencart-tests .
docker run --name tests_run --add-host=host.docker.internal:host-gateway opencart-tests --admin_user ЛОГИН --admin_password ПАРОЛЬ
docker cp tests_run:/app/allure-results/. allure-results
docker rm tests_run
```

Отчёт копируется и тогда, когда тесты упали. Адрес магазина меняется опцией `--base_url`.
Он должен совпадать с адресом в настройках самого OpenCart (`config.php`), иначе ссылки и редиректы
уведут браузер не туда.

## Jenkins

1. Установить на агенте Docker, в Jenkins плагин Allure.
2. Добавить credentials типа «Username with password» с ID `opencart-admin`.
3. Создать Pipeline-джобу: «Pipeline script from SCM», путь `Jenkinsfile`.

Selenium и магазин должны быть уже запущены.

## Отчёт Allure

После запуска результаты лежат в папке `allure-results/`. Чтобы посмотреть красивый отчёт
(шаги, скриншоты упавших тестов), нужна программа
[Allure Commandline](https://allurereport.org/docs/install/):

```
allure serve allure-results
```

Папку результатов можно очищать перед запуском флагом `--clean-alluredir`

## Логи

Каждый тест пишет свой файл `logs/<имя теста>.log`. 

## Удалённый запуск

```
pytest --remote --executor 192.168.0.10 --browser chrome --bv 120.0
```

## Где что лежит

```
page_object/    классы страниц: базовый, вход в админку, админка, товар, покупатель, валюта
test_data/      генерация данных (товары и покупатели с уникальными именами)
tests/          тесты: админка, покупатель, валюта
Dockerfile      образ с тестами
Jenkinsfile     пайплайн: сборка, тесты, отчёт
conftest.py     опции командной строки, браузер, логи, скриншот при падении, вход в админку
allure-results/ результаты для отчёта (создаётся при запуске, в git не попадает)
logs/           логи тестов (создаётся при запуске, в git не попадает)
```

## Важно

Тесты создают в магазине товары и покупателей с уникальными именами. Удаляется только товар
из теста удаления, остальные остаются, так что в магазине со временем накапливаются
тестовые данные. Тесты рассчитаны на стандартную тему OpenCart 3.
