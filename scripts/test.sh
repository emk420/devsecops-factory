#!/bin/bash
# Test script for WordPress application

set -e

echo "🧪 Running tests for WordPress application..."

# Check if Docker is running
if ! docker info &> /dev/null; then
    echo " Docker is not running. Please start Docker first."
    exit 1
fi

# Navigate to WordPress app
cd ~/devsecops-factory/app/wordpress-app

# Build the image
echo " Building Docker image..."
docker build -t wordpress-test .

# Run the container
echo " Starting container..."
docker run -d -p 8080:80 --name wordpress-test-container wordpress-test

# Wait for WordPress to start
echo " Waiting for WordPress to start..."
sleep 10

# Test the site
echo " Testing WordPress site..."
if curl -s -o /dev/null -w "%{http_code}" http://localhost:8080 | grep -q "200"; then
    echo " WordPress is running!"
else
    echo " WordPress failed to start!"
    docker logs wordpress-test-container
    exit 1
fi

# Clean up
echo " Cleaning up..."
docker rm -f wordpress-test-container

echo " All tests passed!"
