FROM python:3.12-slim
ENV PYTHONUNBUFFERED=1 PYTHONDONTWRITEBYTECODE=1 NIGHTJAR_DATA=/var/lib/nightjar
WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt && \
    groupadd --gid 10001 nightjar && \
    useradd --uid 10001 --gid 10001 --no-create-home nightjar && \
    mkdir -p /var/lib/nightjar && chown 10001:10001 /var/lib/nightjar && chmod 700 /var/lib/nightjar
COPY rooktrace ./rooktrace
COPY nightjar ./nightjar
USER 10001:10001
ENTRYPOINT ["python", "-m", "rooktrace"]
