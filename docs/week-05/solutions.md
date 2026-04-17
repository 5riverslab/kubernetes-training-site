# Week 5 — Solutions

### Ex 5.1
```yaml
apiVersion: v1
kind: Pod
metadata: { name: twin }
spec:
  containers:
  - name: writer
    image: busybox:1.36
    command: ["sh","-c","i=0; while true; do echo line-$i >> /shared/out.log; i=$((i+1)); sleep 2; done"]
    volumeMounts: [{ name: shared, mountPath: /shared }]
  - name: reader
    image: busybox:1.36
    command: ["sh","-c","tail -f /shared/out.log"]
    volumeMounts: [{ name: shared, mountPath: /shared }]
  volumes:
  - name: shared
    emptyDir: {}
```

### Ex 5.2
```yaml
apiVersion: v1
kind: PersistentVolume
metadata: { name: pv-static }
spec:
  capacity: { storage: 500Mi }
  accessModes: [ReadWriteOnce]
  persistentVolumeReclaimPolicy: Retain
  storageClassName: manual
  hostPath: { path: /tmp/pv-static }
---
apiVersion: v1
kind: PersistentVolumeClaim
metadata: { name: pvc-static, namespace: week5 }
spec:
  accessModes: [ReadWriteOnce]
  storageClassName: manual
  resources: { requests: { storage: 300Mi } }
```

```bash
kubectl get pvc pvc-static      # Bound
```

Pod:
```yaml
apiVersion: v1
kind: Pod
metadata: { name: data-user, namespace: week5 }
spec:
  containers:
  - name: app
    image: busybox:1.36
    command: ["sh","-c","sleep 3600"]
    volumeMounts: [{ name: d, mountPath: /data }]
  volumes:
  - name: d
    persistentVolumeClaim: { claimName: pvc-static }
```

```bash
kubectl exec data-user -- sh -c 'echo hello > /data/greeting.txt'
kubectl delete pod data-user
kubectl apply -f data-user.yaml
kubectl exec data-user -- cat /data/greeting.txt    # hello
```

### Ex 5.3
```yaml
apiVersion: v1
kind: PersistentVolumeClaim
metadata: { name: pvc-dyn, namespace: week5 }
spec:
  accessModes: [ReadWriteOnce]
  resources: { requests: { storage: 1Gi } }
```

### Ex 5.4
**Why Pending:** `storageClassName: manual` with `ReadWriteMany` and 10Gi — our only `manual` PV is 500Mi RWO, so no match. (Also, no provisioner exists for `manual`.)

**Fix option A:** change PVC to use default SC & drop RWX:
```yaml
storageClassName: local-path
accessModes: [ReadWriteOnce]
resources: { requests: { storage: 1Gi } }
```
**Fix option B:** create a 10Gi RWX PV with `storageClassName: manual`.

### Ex 5.5
```yaml
apiVersion: v1
kind: Service
metadata: { name: nginx-h, namespace: week5 }
spec:
  clusterIP: None
  selector: { app: nginx }
  ports: [{ port: 80 }]
---
apiVersion: apps/v1
kind: StatefulSet
metadata: { name: nginx, namespace: week5 }
spec:
  serviceName: nginx-h
  replicas: 3
  selector:
    matchLabels: { app: nginx }
  template:
    metadata:
      labels: { app: nginx }
    spec:
      containers:
      - name: web
        image: nginx:1.27-alpine
        ports: [{ containerPort: 80 }]
        volumeMounts:
        - { name: www, mountPath: /usr/share/nginx/html }
  volumeClaimTemplates:
  - metadata: { name: www }
    spec:
      accessModes: [ReadWriteOnce]
      resources: { requests: { storage: 256Mi } }
```

Write unique content:
```bash
for i in 0 1 2; do
  kubectl exec nginx-$i -- sh -c "echo hello from $i > /usr/share/nginx/html/index.html"
done
kubectl run c --rm -it --image=curlimages/curl:8.7.1 --restart=Never -- \
  sh -c "for i in 0 1 2; do curl -s nginx-\$i.nginx-h; done"
```

### Ex 5.6
```bash
kubectl delete ns week5
kubectl get pv | grep Released    # manually delete retained PVs
kubectl delete pv pv-static
```
