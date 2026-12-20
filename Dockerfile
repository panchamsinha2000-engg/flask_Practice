# Use an official lightweight Python runtime
FROM python:3.12-slim

# Set the working directory inside the container
WORKDIR /app

# Prevent Python from writing bytecode files
ENV PYTHONDONTWRITEBYTECODE=1

# Ensure Python logs are sent directly to container logs
ENV PYTHONUNBUFFERED=1

# Copy dependency list first for better Docker layer caching
COPY requirements.txt .

# Install Python dependencies
RUN pip install --no-cache-dir -r requirements.txt

# Copy application source code
COPY app.py .

# Copy Flask HTML templates
COPY templates/ ./templates/

# Document the application port
EXPOSE 5000

# Start the Flask application
CMD ["python", "app.py"]
