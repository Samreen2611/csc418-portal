FROM python:3.12-slim
WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY app.py .
COPY tests ./tests
RUN useradd -m appuser && mkdir -p /data /app/results && chown -R appuser /data /app
ENV DATA_DIR=/data PORT=5000
USER appuser
EXPOSE 5000
CMD ["python", "app.py"]