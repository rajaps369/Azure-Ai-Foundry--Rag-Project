# Use a secure, minimal Python base image
FROM mcr.microsoft.com/azureml/openmpi4.1.0-ubuntu20.04:latest

# Set environment variables
ENV AZUREML_MODEL_DIR=/var/azureml-model
ENV PYTHONUNBUFFERED=1

# Install dependencies (including the vector store and RAG framework)
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Copy the inference script
COPY inference_service.py .

# Expose the port for the web server (e.g., FastAPI/Gunicorn)
EXPOSE 8080

# Command to run the inference service
# This service will load the "telecom-rag-index" from the mounted AZUREML_MODEL_DIR
CMD ["gunicorn", "-w", "4", "-k", "uvicorn.workers.UvicornWorker", "inference_service:app", "--bind", "0.0.0.0:8080"]
