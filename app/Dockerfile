FROM python:3.12.16-slim

WORKDIR /app

RUN useradd -r -M appuser

COPY requirements.txt /app/

RUNN pip install --no-cache-dir -r requirements.txt

COPY . .

USER appuser

ENV ENVIRONMENT=default

EXPOSE 8000

CMD ["uvicorn" , "main:app", "--host",  "0.0.0.0", "--port", "9000"]

