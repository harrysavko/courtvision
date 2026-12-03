FROM python:3.11-slim

WORKDIR /app

ENV PYTHONUNBUFFERED=1
ENV PYTHONDONTWRITEBYTECODE=1

COPY requirements-etl.txt .

RUN pip install --no-cache-dir -r requirements-etl.txt

COPY src/ ./src/
COPY data/ ./data/
COPY tests/ ./tests/

RUN mkdir -p /app/output

CMD ["python", "-m", "src.pipeline"]
