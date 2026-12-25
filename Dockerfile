FROM python:3.12-slim

WORKDIR /app

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY . .

# Браузер живёт в отдельном контейнере Selenium. Аргументы из docker run
# добавляются после этих и при повторе перекрывают их.
ENTRYPOINT ["pytest", "--remote", "--executor=host.docker.internal", "--base_url=http://host.docker.internal:8081"]
