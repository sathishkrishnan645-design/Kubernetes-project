#!/bin/bash
set -e

# Use Minikube Docker environment
eval $(minikube -p minikube docker-env)

echo "🚀 Building Docker image..."
docker build -t counter-app:latest .

echo "📦 Applying Kubernetes resources..."
kubectl apply -f deployment.yaml
kubectl apply -f service.yaml

echo "✅ Deployment complete! Access your app:"
minikube service counter-service -n counter-app --url

