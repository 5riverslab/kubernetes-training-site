# Week 7 — Observability & Troubleshooting

**Time budget:** 7-9 hours | **CKA domain:** Troubleshooting (30% — the biggest block)

If you only had one week to prepare, it would be this one. Most CKA failures come from time pressure on troubleshooting. Your goal: **build a repeatable triage flow you can execute in 3-5 minutes per problem**.

---

## 7.1 The universal triage order

Memorize this sequence:

```
1. What resource is unhealthy?         kubectl get <kind> -A
2. What does it say about itself?      kubectl describe <kind> <name>
3. What do its children say?           kubectl logs / kubectl describe pods
4. What does the cluster say?          kubectl get events --sort-by=.lastTimestamp
5. What does the node say?             kubectl describe node, journalctl -u kubelet
```

Every CKA troubleshooting task fits this flow. The first 3 commands answer 80%.

---

## 7.2 Reading pod status

`kubectl get pod` status column decoded:

| STATUS | What it means | First thing to check |
|--------|---------------|---------------------|
| `Pending` | Not scheduled yet | `describe pod` — scheduler events |
| `ContainerCreating` | Pulling image / mounting volumes | `describe pod` — events |
| `Running` | Containers up | Ready count — probes? |
| `CrashLoopBackOff` | Main container keeps exiting | `logs --previous` |
| `ImagePullBackOff` | Can't pull image | Typo, private registry, no pullSecret |
| `ErrImagePull` | First-attempt pull failed | Same |
| `Error` / `Completed` | Pod finished | Look at exit code |
| `OOMKilled` | Memory limit exceeded | Raise `resources.limits.memory` |
| `Evicted` | Node ran out of resources | Describe node — pressure condition |

## 7.3 Logs like a pro

```bash
kubectl logs <pod>                        # main container
kubectl logs <pod> -c <container>         # specific container (multi-container)
kubectl logs <pod> --previous             # previous instance (after crash)
kubectl logs <pod> -f                     # follow
kubectl logs <pod> --tail=50 --since=5m
kubectl logs -l app=web --all-containers --tail=100
```

**Common sin:** forgetting `--previous` when a pod is CrashLoopBackOff. The current container has no output because it hasn't started yet. The *previous* one has the stack trace.

## 7.4 Events — often the answer

```bash
kubectl get events --sort-by=.lastTimestamp
kubectl get events --field-selector involvedObject.name=<pod>
kubectl get events -w
```

Events are cluster-scoped but namespaced. Add `-A` to see all.

## 7.5 `kubectl describe` — the swiss army knife

```bash
kubectl describe pod <pod>        # events, conditions, volumes, env
kubectl describe node <node>      # capacity, allocatable, conditions, taints
kubectl describe deployment <deploy>
kubectl describe pvc <pvc>
```

Scroll to the bottom of the output — the "Events" section usually tells you exactly what's wrong.

---

## 7.6 Metrics server & `kubectl top`

```bash
kubectl apply -f \
  https://github.com/kubernetes-sigs/metrics-server/releases/latest/download/components.yaml
# K3s gotcha: metrics-server needs --kubelet-insecure-tls in its args for lab setups.
kubectl -n kube-system edit deploy metrics-server
# add to args:   --kubelet-insecure-tls
```

Then:
```bash
kubectl top nodes
kubectl top pods -A
```

On the CKA, `top` is commonly used to find the most-resource-consuming pod.

---

## 7.7 Debug a broken pod — live exercise

Paste this manifest:
```yaml
apiVersion: v1
kind: Pod
metadata: { name: debug-me, namespace: week7 }
spec:
  containers:
  - name: app
    image: busybox:1.36
    command: ["sh","-c","echo starting; exit 1"]
```

```bash
kubectl get pod debug-me           # CrashLoopBackOff after ~30s
kubectl describe pod debug-me | tail -20
kubectl logs debug-me --previous
```

You'll see `echo starting` in the previous logs and a restart count climbing. The fix would be to make the command actually stay alive.

---

## 7.8 Debug a broken service

**Symptom:** "My Deployment is Running but nothing responds on the Service."

Triage:
```bash
kubectl get svc,ep <name>
```
`endpoints` empty → selector mismatch. Fix labels.

`endpoints` populated but no response:
```bash
kubectl exec -it <some-pod-in-cluster> -- curl -v <svc-name>
kubectl describe svc <name>       # is targetPort correct?
```

Readiness probe failing? `kubectl get pod` will show `READY 0/1` even though `STATUS: Running`.

---

## 7.9 Debug an Ingress

```bash
kubectl describe ingress <name>
kubectl -n ingress-nginx logs -l app.kubernetes.io/component=controller
kubectl -n ingress-nginx get svc      # what IP is the controller LB?
curl -H "Host: <your-host>" http://<ingress-ip>/path -v
```

Common issues: wrong `ingressClassName`, backend Service doesn't exist, path type mismatch.

---

## 7.10 Debug a node

`kubectl get nodes` shows `NotReady`?

```bash
kubectl describe node <node>
# Look at Conditions: MemoryPressure / DiskPressure / PIDPressure / Ready
# Look at Taints
```

On the actual node (SSH):
```bash
systemctl status kubelet
journalctl -u kubelet --since "10 min ago"
```

Classic causes:
- kubelet down
- CNI misconfigured (cni0, flannel pod not Running)
- Full disk (`df -h`)
- Expired client cert (`openssl x509 -in /var/lib/kubelet/pki/kubelet-client-current.pem -noout -dates`)

For K3s: `systemctl status k3s` on server, `systemctl status k3s-agent` on workers.

---

## 7.11 `kubectl debug` — ephemeral containers

Attach a debug container to a running pod without restarting it:

```bash
kubectl debug -it <pod> --image=nicolaka/netshoot --target=<container>
# shares network/PID namespace — you can nc, dig, ps, etc.
```

Or create a copy of a pod with a different image:
```bash
kubectl debug <pod> --copy-to=<pod>-debug --container=<c> --image=busybox:1.36 --share-processes
```

## 7.12 Probing the API server directly

```bash
kubectl get --raw /healthz
kubectl get --raw /readyz?verbose
kubectl get --raw /livez?verbose
kubectl get componentstatuses         # deprecated but still on exam
```

## 7.13 A systematic "it's broken" checklist

```
☐ Is the namespace correct?               kubectl config view --minify
☐ Does the object exist?                  kubectl get <kind> <name>
☐ Is it scheduled?                        kubectl get pod -o wide
☐ Did it start?                           kubectl logs [--previous]
☐ Is it passing probes?                   kubectl describe pod → Ready: True
☐ Does the Service have endpoints?        kubectl get ep <svc>
☐ Can you reach it from inside?           kubectl run tmp --image=netshoot ...
☐ Is there an Ingress rule matching?      kubectl describe ing
☐ Are RBAC denials involved?              kubectl auth can-i ... --as=...
☐ Is the node healthy?                    kubectl describe node / journalctl
```

Print this. It's 50% of passing the CKA.

---

## 7.14 kubelet & static pods

Control-plane components in real (non-K3s) clusters run as **static pods** defined by manifests on disk, watched by kubelet directly (not via the API).

Standard location: `/etc/kubernetes/manifests/`

```bash
ls /etc/kubernetes/manifests/
# kube-apiserver.yaml  kube-controller-manager.yaml
# kube-scheduler.yaml  etcd.yaml
```

Edit any of these and kubelet restarts the pod. CKA scenario: "The API server isn't starting — fix the manifest." You'll be editing YAML on a node.

---

## Summary

- [ ] Execute the 5-step triage flow without thinking
- [ ] Decode every common pod STATUS
- [ ] Use `logs --previous`, `describe`, `events` fluently
- [ ] Debug Service/Ingress/Node/RBAC problems
- [ ] Know where static pod manifests live

Drills: [`exercises.md`](exercises.md) — these are designed as broken-cluster puzzles.
