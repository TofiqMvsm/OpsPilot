FROM python:3.12.16-slim

WORKDIR /app

RUN useradd -r -M appuser

COPY . .

USER appuser

ENV ENVIRONMENT=default

CMD ["python3", "main.py"]

