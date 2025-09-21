# --- builder ---
FROM alpine:3.22 AS builder
RUN apk add --no-cache python3 py3-pip
RUN python3 -m venv /opt/venv \
 && . /opt/venv/bin/activate \
 && pip install -U pip \
 && pip install --no-cache-dir --pre yt-dlp

# --- runtime ---
FROM alpine:3.22
RUN apk add --no-cache ffmpeg python3 ca-certificates

# Copy only site-packages (works across 3.x minor bumps)
COPY --from=builder /opt/venv/lib/python*/site-packages/ /opt/yt-dlp/

# Trim caches (optional)
RUN find /opt/yt-dlp -name '__pycache__' -type d -exec rm -rf {} + \
 && find /opt/yt-dlp -name '*.pyc' -delete

ENV PYTHONPATH=/opt/yt-dlp
WORKDIR /data
ENTRYPOINT ["python3","-m","yt_dlp","--no-cache-dir"]
