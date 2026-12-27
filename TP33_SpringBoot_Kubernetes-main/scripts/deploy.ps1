$ErrorActionPreference = 'Stop'

mvn -B -DskipTests package
if ($LASTEXITCODE -ne 0) { throw 'Maven package failed.' }

minikube start
if ($LASTEXITCODE -ne 0) { throw 'Minikube failed to start.' }

minikube image build -t demo-k8s:1.0.0 .
if ($LASTEXITCODE -ne 0) { throw 'Minikube image build failed.' }

kubectl apply -f k8s/namespace.yaml
kubectl apply -f k8s/deployment.yaml
kubectl apply -f k8s/service.yaml
kubectl rollout status deployment/demo-k8s-deployment -n lab-k8s --timeout=180s
kubectl get pods,svc -n lab-k8s -o wide
$url = minikube service demo-k8s-service -n lab-k8s --url
Write-Host "API URL: $url/api/hello"
Invoke-RestMethod -Uri "$url/api/hello" -TimeoutSec 20
