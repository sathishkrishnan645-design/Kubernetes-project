# Counter App with PostgreSQL, Prometheus, and Grafana

## Overview
This project deploys a simple Nginx-based Counter application on Kubernetes, connecting to a PostgreSQL database. The deployment includes monitoring using Prometheus and Grafana.
- Counter App: Node.js + Nginx
- Database: PostgreSQL (Helm chart)
- Monitoring: Prometheus + Grafana (Helm chart)
- Kubernetes: Minikube or cloud-based cluster

---

## Features
- Display user’s first name via environment variable `FIRST_NAME`.
- Incremental/Decremental counter functionality.
- PostgreSQL integration (no code changes needed from scenario 1).
- Real-time monitoring with Prometheus and Grafana.

---

## Prerequisites
- Kubernetes cluster (Minikube or cloud-based)
- Helm 3.x installed
- Docker installed for building images
- Kubectl configured
- Ports 8080, 32000, 32001 open in firewall/security group

---

## Directory Structure
terraform-nginx-project/
├── website/ # HTML, CSS, JS for Counter app
├── Dockerfile # Container build instructions
├── counter-deployment.  # Kubernetes Deployment manifest
├── counter-service.  # Kubernetes Service manifest
├── deploy.sh #   script to deploy the application
└── README.md

 
---

## Deployment Instructions

### 1. Build Docker Image
``` 
cd website
docker build -t counter-app:latest .
2. Push Image to Cluster (Optional for Minikube)
 
# For Minikube
eval $(minikube -p minikube docker-env)
docker build -t counter-app:latest .
3. Create Kubernetes Namespace
 
kubectl create namespace counter-app
4. Deploy PostgreSQL
 
helm repo add bitnami https://charts.bitnami.com/bitnami
helm repo update
helm install postgresql bitnami/postgresql \
  --namespace counter-app \
  --set auth.username=myuser,auth.password=mypassword,auth.database=counterdb
5. Deploy Counter App
kubectl apply -f counter-deployment.  -n counter-app
kubectl apply -f counter-service.  -n counter-app
6. Deploy Prometheus and Grafana

helm repo add prometheus-community https://prometheus-community.github.io/helm-charts
helm repo add grafana https://grafana.github.io/helm-charts
helm repo update

helm install monitoring prometheus-community/kube-prometheus-stack \
  --namespace counter-app \
  --set grafana.service.type=NodePort \
  --set grafana.service.nodePort=32000 \
  --set prometheus.service.type=NodePort \
  --set prometheus.service.nodePort=32001
Access URLs
Service			Type		URL/Port
Counter App		NodePort	http://<EC2_PUBLIC_IP>:8080
Grafana			NodePort	http://<EC2_PUBLIC_IP>:32000
Prometheus		NodePort	http://<EC2_PUBLIC_IP>:32001

Grafana login:
 
kubectl get secret monitoring-grafana -n counter-app -o jsonpath="{.data.admin-password}" | base64 --decode
Username: admin
Password: (from command above)
Prometheus datasource in Grafana:

 
http://monitoring-kube-prometheus-prometheus.counter-app.svc.cluster.local:9090
Environment Variables
FIRST_NAME → Displayed in the counter app
PostgreSQL connection variables:

 
 
DB_HOST: postgresql.counter-app.svc.cluster.local
DB_USER: myuser
DB_NAME: counterdb

Deployment Script (deploy.sh)
 
 
#!/bin/ 

# Apply Kubernetes manifests
kubectl apply -f counter-deployment.  -n counter-app
kubectl apply -f counter-service.  -n counter-app

# Forward ports for local testing (optional)
kubectl port-forward svc/counter-service 8080:80 -n counter-app &
kubectl port-forward svc/monitoring-grafana 3000:80 -n counter-app &
kubectl port-forward svc/monitoring-kube-prometheus-prometheus 9090:9090 -n counter-app &
Assumptions
Application HTML/JS files are located in website/.
Docker is used to build and run the container locally or in Minikube.
Prometheus and Grafana are deployed using Helm charts.
External access is via NodePort; cloud security groups/firewall rules allow traffic.

Troubleshooting
Port conflicts → Check if local ports 8080/3000/9090/32000/32001 are free.
CrashLoopBackOff on counter-app → Verify Docker image is built and imagePullPolicy: Never is set for local Minikube.
Grafana datasource error → Use internal cluster URL:
http://monitoring-kube-prometheus-prometheus.counter-app.svc.cluster.local:9090
Minikube NodePort access → Use EC2 public IP with NodePort.

References
Bitnami PostgreSQL Helm Chart
Prometheus Helm Chart
Grafana Helm Chart
Minikube Documentation
