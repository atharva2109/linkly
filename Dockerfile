FROM python:3.13-slim

# Install security fixes released since the base image was built
RUN apt-get update && apt-get upgrade -y && rm -rf /var/lib/apt/lists/*

WORKDIR /srv
COPY requirements.txt .
# pip is only needed during the build, so remove it afterwards
RUN pip install --no-cache-dir -r requirements.txt && pip uninstall -y pip

COPY app ./app
RUN useradd --no-create-home --uid 10001 appuser
USER appuser
EXPOSE 8000
CMD ["uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "8000"]