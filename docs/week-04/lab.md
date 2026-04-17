# Week 4 — Services & Networking

**Time budget:** 6-8 hours | **CKA domain:** Services & Networking (20%)

This is one of the two heaviest CKA blocks. Go slow.

## The Kubernetes networking model — 3 rules

1. Every Pod gets its own IP, routable inside the cluster.
2. Pods can talk to each other without NAT.
3. Nodes can talk to Pods without NAT.

Services and Ingress sit on top of that foundation.

---

## 4.1 Why Services?

Pod IPs are ephemeral — they change every time a pod restarts. A **Service** is a stable virtual IP + DNS name that load-balances across a set of pods chosen by label selector.

```
Client → Service VIP (stable) → kube-proxy → one of N pod IPs (ephemeral)
```

### Four Service types

| Type | Reachable from | Use case |
|------|----------------|----------|
| `ClusterIP` *(default)* | Inside cluster only | Pod-to-pod |
| `NodePort` | Any node IP on a high port | Dev / expose without Ingress |
| `LoadBalancer` | External LB (cloud) | Production external |
| `ExternalName` | DNS CNAME | Redirect to external service |

---

## 4.2 ClusterIP — the default

```bash
kubectl create namespace week4 && kubectl config set-context --current --namespace=week4
kubectl create deployment web --image=nginx:1.27-alpine --replicas=3
kubectl expose deployment web --port=80 --target-port=80
kubectl get svc web
```

`--port` is the Service port, `--target-port` is the container port. DNS name inside the cluster:

```
web.week4.svc.cluster.local
```

Shorter forms work inside the same namespace:
```
web
web.week4
```

Test:
```bash
kubectl run tmp --rm -it --image=curlimages/curl:8.7.1 --restart=Never -- \
  sh -c "curl -s web | head -5"
```

### Anatomy

```yaml
apiVersion: v1
kind: Service
metadata:
  name: web
spec:
  type: ClusterIP
  selector:
    app: web                  # matches pods with label app=web
  ports:
  - name: http
    port: 80                  # service port (what clients hit)
    targetPort: 80            # container port (can be a name too)
    protocol: TCP
```

**Troubleshooting tip:** `kubectl get endpoints web` — if empty, your selector doesn't match any pods. That's the #1 Service bug.

---

## 4.3 NodePort — expose on a port across all nodes

```yaml
spec:
  type: NodePort
  ports:
  - port: 80
    targetPort: 80
    nodePort: 30080         # optional; auto-assigned from 30000-32767 if omitted
```

Now `http://<any-node-ip>:30080` hits the service. On our K3s-in-Docker cluster, this means you'd need to add the port to `docker-compose.yml` or `kubectl port-forward` from your laptop — easier just to port-forward.

```bash
kubectl port-forward service/web 8080:80
# now localhost:8080 works on your laptop
```

---

## 4.4 LoadBalancer in a K3s lab?

K3s ships a built-in cloud-controller that turns `LoadBalancer` services into host-port bindings (via a daemon set called `svclb-*`). In our compose setup, that means the Service's port gets published on the k3s-server container's host ports 80/443 (which we mapped to Unraid). For the labs, we'll use ClusterIP + port-forward, and cover Ingress below as the real external-access story.

---

## 4.5 Service discovery via DNS

CoreDNS runs automatically. Every Service gets:

```
<svc>.<namespace>.svc.<cluster-domain>     # default cluster-domain = cluster.local
```

And every Pod (if `hostname`/`subdomain` set) gets its own A record too.

From inside any pod:
```bash
nslookup web                              # same namespace
nslookup web.week4.svc.cluster.local      # fully qualified
```

---

## 4.6 Headless Services

Set `clusterIP: None` and DNS returns pod IPs directly (one A record per endpoint) instead of a VIP. Useful for StatefulSets where you want to talk to specific replicas (e.g., `mysql-0.mysql.default.svc`).

```yaml
spec:
  clusterIP: None
  selector: { app: web }
  ports:
  - port: 80
```

---

## 4.7 Ingress — HTTP routing by hostname/path

Ingress is L7. One public entry point; routes traffic to many services.

We disabled K3s's built-in Traefik in Week 0, so let's install **ingress-nginx**:

```bash
kubectl apply -f \
  https://raw.githubusercontent.com/kubernetes/ingress-nginx/controller-v1.11.0/deploy/static/provider/cloud/deploy.yaml
kubectl -n ingress-nginx get pods --watch
```

Wait for `ingress-nginx-controller` to be Running.

### An Ingress resource

```yaml
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: web
  annotations:
    nginx.ingress.kubernetes.io/rewrite-target: /
spec:
  ingressClassName: nginx
  rules:
  - host: web.lab.local
    http:
      paths:
      - path: /
        pathType: Prefix
        backend:
          service:
            name: web
            port: { number: 80 }
```

Test with a custom host header:
```bash
curl -H 'Host: web.lab.local' http://<unraid-ip>/
```

### Path-based routing

```yaml
paths:
- path: /api
  pathType: Prefix
  backend: { service: { name: api, port: { number: 80 } } }
- path: /web
  pathType: Prefix
  backend: { service: { name: web, port: { number: 80 } } }
```

### TLS

```yaml
spec:
  tls:
  - hosts: [web.lab.local]
    secretName: tls-cert           # TLS secret you created in Week 3
```

---

## 4.8 NetworkPolicy — firewall rules for pods

By default, all pods can talk to all pods. NetworkPolicy says "only these ingress/egress flows are allowed for this set of pods."

**Important:** NetworkPolicy is enforced by the CNI. K3s's default Flannel CNI does *not* enforce them. To actually test them you need to switch CNIs (or install `kube-router`). For the CKA you just need to write them correctly — the grading cluster has a CNI that enforces them. We'll focus on the YAML.

### Deny-all default

```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata: { name: default-deny, namespace: week4 }
spec:
  podSelector: {}                  # applies to all pods in namespace
  policyTypes: [Ingress, Egress]
# no ingress/egress rules = deny all
```

### Allow from a specific pod label

```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata: { name: allow-frontend, namespace: week4 }
spec:
  podSelector:
    matchLabels: { app: api }        # target: pods labeled app=api
  policyTypes: [Ingress]
  ingress:
  - from:
    - podSelector:
        matchLabels: { app: frontend }
    ports:
    - protocol: TCP
      port: 8080
```

### Allow from a namespace

```yaml
ingress:
- from:
  - namespaceSelector:
      matchLabels: { name: trusted }
```

### Allow DNS egress (very common gotcha)

When you deny-all-egress, pods can't resolve names. You need to allow port 53 to kube-system:

```yaml
egress:
- to:
  - namespaceSelector: {}
    podSelector:
      matchLabels: { k8s-app: kube-dns }
  ports:
  - protocol: UDP
    port: 53
```

---

## 4.9 Port-forward, exec, and debugging networking

```bash
# Forward from your laptop to any pod or service
kubectl port-forward pod/web 8080:80
kubectl port-forward svc/web 8080:80
kubectl port-forward deploy/web 8080:80

# Debug DNS from inside the cluster
kubectl run dnstools --rm -it --image=infoblox/dnstools --restart=Never -- nslookup web

# Test connectivity from a temporary pod
kubectl run tmp --rm -it --image=nicolaka/netshoot --restart=Never -- bash
  curl -s web.week4.svc.cluster.local
  nc -zv web 80
```

`nicolaka/netshoot` is your go-to network debug image — has `dig`, `curl`, `tcpdump`, `iperf`, `nc`, everything.

---

## Summary

- [ ] Create ClusterIP/NodePort services and explain the difference
- [ ] Use `kubectl get endpoints` to debug broken selectors
- [ ] Write an Ingress with host + path rules and TLS
- [ ] Write NetworkPolicies — deny-all, allow-specific, including DNS egress
- [ ] Know the DNS naming convention for Services and Pods

Drills: [`exercises.md`](exercises.md).
