FROM python:3.12-slim
WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt && useradd -m exam && mkdir /data && chown exam:exam /data
COPY --chown=exam:exam . .
USER exam
EXPOSE 8080
VOLUME ["/data"]
CMD ["python", "app.py", "--production", "--host", "0.0.0.0", "--port", "8080", "--data", "/data"]
