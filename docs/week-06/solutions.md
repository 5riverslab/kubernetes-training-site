# Week 6 — Solutions

### Ex 6.1
```bash
kubectl create ns week6 && kubectl config set-context --current --namespace=week6
kubectl create sa viewer-sa
kubectl create role viewer --verb=get,list,watch --resource=pods,services
kubectl create rolebinding viewer-sa-binding \
  --role=viewer --serviceaccount=week6:viewer-sa
kubectl auth can-i list pods --as=system:serviceaccount:week6:viewer-sa
kubectl auth can-i delete pods --as=system:serviceaccount:week6:viewer-sa
```

### Ex 6.2
```yaml
apiVersion: v1
kind: Pod
metadata: { name: probe, namespace: week6 }
spec:
  serviceAccountName: viewer-sa
  containers:
  - name: kctl
    image: bitnami/kubectl:1.29
    command: ["sleep","3600"]
```
```bash
kubectl exec -it probe -- sh
  kubectl get pods
  kubectl delete pod probe   # Error: forbidden
```

### Ex 6.3
```bash
kubectl taint node k3s-agent1 workload=batch:NoSchedule
kubectl create deploy plain --image=nginx --replicas=3
kubectl get po -l app=plain -o wide    # all on agent2
```
```yaml
# batch.yaml
apiVersion: apps/v1
kind: Deployment
metadata: { name: batch }
spec:
  replicas: 3
  selector: { matchLabels: { app: batch } }
  template:
    metadata: { labels: { app: batch } }
    spec:
      tolerations:
      - key: workload
        operator: Equal
        value: batch
        effect: NoSchedule
      containers:
      - { name: n, image: nginx:1.27-alpine }
```
```bash
kubectl apply -f batch.yaml
kubectl get po -l app=batch -o wide    # spread across both agents
kubectl taint node k3s-agent1 workload-
```

### Ex 6.4
```bash
kubectl label node k3s-agent2 disktype=ssd
```
```yaml
# fast-only.yaml
apiVersion: apps/v1
kind: Deployment
metadata: { name: fast-only }
spec:
  replicas: 2
  selector: { matchLabels: { app: fast-only } }
  template:
    metadata: { labels: { app: fast-only } }
    spec:
      affinity:
        nodeAffinity:
          requiredDuringSchedulingIgnoredDuringExecution:
            nodeSelectorTerms:
            - matchExpressions:
              - { key: disktype, operator: In, values: [ssd] }
      containers:
      - { name: n, image: nginx:1.27-alpine }
```

### Ex 6.5
```yaml
# spread.yaml
apiVersion: apps/v1
kind: Deployment
metadata: { name: spread }
spec:
  replicas: 4
  selector: { matchLabels: { app: spread } }
  template:
    metadata: { labels: { app: spread } }
    spec:
      topologySpreadConstraints:
      - maxSkew: 1
        topologyKey: kubernetes.io/hostname
        whenUnsatisfiable: DoNotSchedule
        labelSelector: { matchLabels: { app: spread } }
      containers:
      - { name: n, image: nginx:1.27-alpine }
```

### Ex 6.6
```bash
kubectl drain k3s-agent1 --ignore-daemonsets --delete-emptydir-data
kubectl get po -A -o wide | grep k3s-agent1       # only daemonsets
kubectl uncordon k3s-agent1
```

### Ex 6.7
```bash
kubectl create clusterrolebinding mani-admin \
  --clusterrole=cluster-admin --user=mani
kubectl auth can-i '*' '*' --all-namespaces --as=mani
```

### Ex 6.8
```bash
kubectl delete ns week6
kubectl label node k3s-agent2 disktype-
kubectl delete clusterrolebinding mani-admin
```
