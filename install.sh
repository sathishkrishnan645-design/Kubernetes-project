#!/bin/bash

# ==============================
# Setup Counter App Lab on Minikube
# ==============================

NAMESPACE="counter-app"
COUNTER_IMAGE="counter-app:latest"

echo "1️⃣ Creating namespace: $NAMESPACE"
kubectl create namespace $NAMESPACE 2>/dev/null || echo "Namespace already exists"

# ------------------------------
# 2️⃣ Deploy PostgreSQL via Helm
# ------------------------------
echo "2️⃣ Installing PostgreSQL..."
helm repo add bitnami https://charts.bitnami.com/bitnami
helm repo update

helm upgrade --install postgresql bitnami/postgresql \
  --namespace $NAMESPACE \
  --set auth.username=myuser,auth.password=mypassword,auth.database=counterdb

# ------------------------------
# 3️⃣ Deploy Counter App
# ------------------------------
echo "3️⃣ Deploying Counter app..."
kubectl apply -n $NAMESPACE -f - <<EOF
apiVersion: apps/v1
kind: Deployment
metadata:
  name: counter-app
  namespace: $NAMESPACE
spec:
  replicas: 1
  selector:
    matchLabels:
      app: counter-app
  template:
    metadata:
      labels:
        app: counter-app
    spec:
      containers:
        - name: counter-app
          image: $COUNTER_IMAGE
          imagePullPolicy: IfNotPresent
          ports:
            - containerPort: 80
          env:
            - name: FIRST_NAME
              value: "Sathish Krishnan"
            - name: DB_HOST
              value: postgresql.$NAMESPACE.svc.cluster.local
            - name: DB_USER
              value: myuser
            - name: DB_PASSWORD
              value: mypassword
            - name: DB_NAME
              value: counterdb
---
apiVersion: v1
kind: Service
metadata:
  name: counter-service
  namespace: $NAMESPACE
spec:
  type: NodePort
  selector:
    app: counter-app
  ports:
    - port: 80
      targetPort: 80
      nodePort: 8080
EOF

# ------------------------------
# 4️⃣ Install Prometheus + Grafana
# ------------------------------
echo "4️⃣ Installing Prometheus + Grafana..."
helm repo add prometheus-community https://prometheus-community.github.io/helm-charts
helm repo add grafana https://grafana.github.io/helm-charts
helm repo update

helm upgrade --install monitoring prometheus-community/kube-prometheus-stack \
  --namespace $NAMESPACE

# ------------------------------
# 5️⃣ Port-forward Grafana
# ------------------------------
echo "5️⃣ Forwarding Grafana to http://localhost:3000"
kubectl port-forward svc/monitoring-grafana 3000:80 -n $NAMESPACE &
echo "✅ Setup complete! Counter app at http://<minikube-ip>:8080/"
echo "✅ Grafana at http://localhost:3000/"

