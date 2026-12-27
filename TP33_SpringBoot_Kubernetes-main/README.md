# TP33 — Déployer Spring Boot sur Kubernetes

Projet du [TP33](https://mliaedu.toubkalit.com/student/courses/7/labs/280) : petite API Spring Boot, image Docker, namespace `lab-k8s`, Deployment à deux pods et Service NodePort sur le port 30080. Une variante lit le message d’accueil depuis un ConfigMap.

## Prérequis

Java 17 ou plus récent, Maven, Docker Desktop, Minikube et kubectl. Le profil Docker doit être démarré avant Minikube.

## Déployer sur Minikube (Windows PowerShell)

Depuis la racine du dépôt :

```powershell
.
scripts\deploy.ps1
```

Le script compile le JAR, démarre Minikube, construit l’image directement dans Minikube, applique namespace, Deployment et Service, attend le rollout puis appelle `/api/hello`. Cette construction locale permet au cluster de trouver `demo-k8s:1.0.0` sans la publier dans un registre.

Pour exécuter les étapes manuellement :

```powershell
mvn -B -DskipTests package
minikube start
minikube image build -t demo-k8s:1.0.0 .
kubectl apply -f k8s/namespace.yaml
kubectl apply -f k8s/deployment.yaml
kubectl apply -f k8s/service.yaml
kubectl rollout status deployment/demo-k8s-deployment -n lab-k8s
kubectl get pods,svc -n lab-k8s -o wide
$url = minikube service demo-k8s-service -n lab-k8s --url
Invoke-RestMethod "$url/api/hello"
```

Le point d’accès renvoie du JSON avec `message` et `status`. Les probes readiness et liveness utilisent l’API et Actuator. Le NodePort configuré est `30080`.

## Variante ConfigMap

Appliquer le ConfigMap, puis utiliser la variante du Deployment à la place du Deployment simple :

```powershell
kubectl apply -f k8s/configmap.yaml
kubectl apply -f k8s/deployment-configmap.yaml
kubectl rollout status deployment/demo-k8s-deployment -n lab-k8s
```

Le champ `APP_MESSAGE` est injecté comme variable d’environnement et Spring le lit dans `/api/hello`.

## Observer et diagnostiquer

```powershell
kubectl get pods -n lab-k8s -o wide
kubectl describe deployment demo-k8s-deployment -n lab-k8s
kubectl logs -n lab-k8s -l app=demo-k8s --all-containers=true --tail=100
kubectl get events -n lab-k8s --sort-by=.metadata.creationTimestamp
```

Si un pod reste `ImagePullBackOff`, vérifier que l’image a été construite dans l’environnement Minikube et que `imagePullPolicy` reste `IfNotPresent`.

## Nettoyage

```powershell
kubectl delete namespace lab-k8s
```

La suppression du namespace retire le Deployment, les pods, le Service et le ConfigMap du TP.

## Validation locale

Les manifests couvrent l’étape pédagogique du TP33. Le déploiement doit être exécuté sur une machine avec Docker Desktop et Minikube actifs ; aucun résultat de cluster n’est annoncé sans cette exécution.
