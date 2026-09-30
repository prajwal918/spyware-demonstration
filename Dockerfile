FROM python:3.11-slim

# Security Metadata
LABEL maintainer="spyware-demonstration"
LABEL version="2.0.0"
LABEL description="Spyware Demonstration - Hardened Security Research Container"
LABEL security.hardened="true"

# Set environment variables to prevent pyc files and buffer
ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1

WORKDIR /app

# Install minimal system dependencies
RUN apt-get update && apt-get install -y --no-install-recommends \
    libgl1 \
    libglib2.0-0 \
    && rm -rf /var/lib/apt/lists/*

# Create dedicated unprivileged system user for sandboxed security research
RUN useradd -m -u 1000 spyuser

# Copy requirements and install python dependencies
COPY requirements.txt .
RUN pip install --no-cache-dir --upgrade pip && \
    pip install --no-cache-dir -r requirements.txt

# Copy source code with non-root ownership
COPY --chown=spyuser:spyuser src/ /app/src/

# Switch to non-root user
USER spyuser

# Container runtime healthcheck
HEALTHCHECK --interval=30s --timeout=5s --start-period=5s --retries=3 \
  CMD python -c "import sys; sys.exit(0)" || exit 1

# Default entry point
CMD ["python", "src/main.py"]