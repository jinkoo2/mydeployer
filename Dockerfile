# Use an official Python runtime as a parent image.
FROM python:3.9-slim

# Set the working directory to /app.
WORKDIR /app

# Install any needed packages specified in requirements.txt.
# Copy requirements.txt first to leverage Docker cache.
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Copy the rest of the application code.
COPY . .

# Expose port 8000 to the outside world.
EXPOSE 8000

# Run the FastAPI application using uvicorn.
# The --host 0.0.0.0 makes the app accessible from outside the container.
CMD ["uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "8000"]
