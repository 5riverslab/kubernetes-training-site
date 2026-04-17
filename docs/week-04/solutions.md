# Week 4 — Solutions

### Ex 4.1
```bash
kubectl create ns week4 && kubectl config set-context --current --namespace=week4
kubectl create deploy echo --image=hashicorp/http-echo:1.0 --replicas=3 $do > echo.yaml
# add args: ["-text=v1"] and containerPort 5678
kubectl apply -f echo.yaml
kubectl expose deploy echo --port=80 --target-port=5678
kubectl run tmp --rm -it --image=curlimages/curl:8.7.1 --restart=Never -- curl -s echo
```

### Ex 4.2
```bash
kubectl edit svc web-broken
# change selector.app from "webzzz" to "web" (or matching label)
kubectl get endpoints web-broken
```

### Ex 4.3
```bash
kubectl patch svc echo -p '{"spec":{"type":"NodePort","ports":[{"port":80,"targetPort":5678,"nodePort":30500}]}}'
kubectl port-forward svc/echo 8080:80
curl localhost:8080
```

### Ex 4.4
```yaml
apiVersion: v1
kind: Service
metadata: { name: echo-h }
spec:
  clusterIP: None
  selector: { app: echo }
  ports: [{ port: 80, targetPort: 5678 }]
```
```bash
kubectl run ns --rm -it --image=nicolaka/netshoot --restart=Never -- \
  dig +short echo-h.week4.svc.cluster.local
```
Expect 3 IPs.

### Ex 4.5
```bash
kubectl apply -f https://raw.githubusercontent.com/kubernetes/ingress-nginx/controller-v1.11.0/deploy/static/provider/cloud/deploy.yaml

kubectl create deploy app-a --image=hashicorp/http-echo:1.0 $do \
  | sed 's|args:.*||' > app-a.yaml
# edit app-a.yaml → args: ["-text=A"], containerPort 5678
kubectl apply -f app-a.yaml
kubectl expose deploy app-a --port=80 --target-port=5678

# same for app-b with -text=B
```
```yaml
# ingress.yaml
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: demo
  annotations:
    nginx.ingress.kubernetes.io/rewrite-target: /
spec:
  ingressClassName: nginx
  rules:
  - host: demo.lab.local
    http:
      paths:
      - path: /a
        pathType: Prefix
        backend: { service: { name: app-a, port: { number: 80 } } }
      - path: /b
        pathType: Prefix
        backend: { service: { name: app-b, port: { number: 80 } } }
```
```bash
curl -H 'Host: demo.lab.local' http://<unraid-ip>/a
curl -H 'Host: demo.lab.local' http://<unraid-ip>/b
```

### Ex 4.6
```yaml
# default-deny.yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata: { name: default-deny, namespace: week4-np }
spec:
  podSelector: {}
  policyTypes: [Ingress]
---
# allow.yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata: { name: allow-ok, namespace: week4-np }
spec:
  podSelector:
    matchLabels: { role: server }
  policyTypes: [Ingress]
  ingress:
  - from:
    - podSelector: { matchLabels: { role: client-ok } }
    ports:
    - protocol: TCP
      port: 80
```

### Ex 4.7
```bash
kubectl run tmp --rm -it --image=busybox:1.36 --restart=Never -- sh
  nslookup echo
  nslookup echo.week4
  nslookup echo.week4.svc.cluster.local
```

### Ex 4.8
```bash
kubectl delete ns week4 week4-np
```
