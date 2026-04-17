# kubectl Cheat Sheet (CKA edition)

Every command a CKA candidate needs, organized by what you're trying to do. Keep this open during labs.

## Setup (top of every exam task)

```bash
alias k=kubectl
complete -F __start_kubectl k
export do='--dry-run=client -o yaml'
export now='--grace-period=0 --force'
kubectl config use-context <given-context>
kubectl config set-context --current --namespace=<ns>
```

## Context & config

```bash
kubectl config get-contexts
kubectl config current-context
kubectl config use-context <name>
kubectl config view --minify
```

## Get / describe

```bash
k get <kind> [name] -n <ns>
k get <kind> -A                       # all namespaces
k get <kind> -o wide                  # extra columns
k get <kind> -o yaml                  # full YAML
k get <kind> -o jsonpath='{.items[*].metadata.name}'
k get <kind> -l app=web,tier=front    # label selector
k describe <kind> <name>
```

Common `<kind>` shortcuts: `po` (pods), `deploy` (deployments), `rs` (replicasets), `ds` (daemonsets), `sts` (statefulsets), `svc` (services), `ep` (endpoints), `ing` (ingresses), `cm` (configmaps), `pvc`/`pv`, `sa` (serviceaccounts), `ns` (namespaces), `no` (nodes).

## Create imperatively (generate YAML with `$do`)

```bash
k run web --image=nginx $do > pod.yaml
k create deploy web --image=nginx --replicas=3 $do > deploy.yaml
k create ns foo
k create sa bob
k create cm app --from-literal=FOO=bar --from-literal=BAZ=qux
k create cm nginx-site --from-file=default.conf
k create secret generic db --from-literal=u=a --from-literal=p=b
k create secret tls t --cert=t.crt --key=t.key
k create secret docker-registry r --docker-server=... --docker-username=... --docker-password=...
k create role r --verb=get,list --resource=pods
k create clusterrole cr --verb=get,list --resource=nodes
k create rolebinding rb --role=r --serviceaccount=ns:bob
k create clusterrolebinding crb --clusterrole=cr --user=alice
k create job one-off --image=busybox -- sh -c "echo hi"
k create cronjob every --image=busybox --schedule="*/5 * * * *" -- sh -c "date"
k expose deploy web --port=80 --target-port=80 --type=ClusterIP
k create ingress ing --rule="web.local/*=web:80"
```

## Apply / edit / patch

```bash
k apply -f file.yaml
k apply -f dir/
k edit <kind> <name>
k patch <kind> <name> -p '{"spec":{"replicas":5}}'
k patch <kind> <name> --type=merge -p '...'
k patch <kind> <name> --type=strategic -p '...'
k replace --force -f file.yaml        # nuclear: delete + create
```

## Delete

```bash
k delete <kind> <name>
k delete <kind> -l app=web            # by label
k delete -f file.yaml
k delete ns <name>                    # cleans EVERYTHING inside
k delete pod <name> $now              # immediate
```

## Scale & rollout

```bash
k scale deploy/web --replicas=5
k autoscale deploy/web --min=2 --max=10 --cpu-percent=70
k set image deploy/web nginx=nginx:1.28
k set env deploy/web --from=configmap/cfg
k set resources deploy/web -c=nginx --limits=cpu=500m,memory=256Mi
k rollout status deploy/web
k rollout history deploy/web
k rollout undo deploy/web [--to-revision=N]
k rollout restart deploy/web
k rollout pause deploy/web
k rollout resume deploy/web
```

## Logs & exec

```bash
k logs <pod>
k logs <pod> -c <container>
k logs <pod> --previous
k logs <pod> -f --tail=100
k logs -l app=web --all-containers
k exec -it <pod> -- sh
k exec <pod> -- cat /etc/hosts
k exec -it <pod> -c <container> -- bash
k cp <pod>:/path/in/pod ./local
k cp ./local <pod>:/path/in/pod
k port-forward <pod|svc|deploy> 8080:80
k top pods [-A]
k top nodes
k debug -it <pod> --image=nicolaka/netshoot --target=<c>
```

## Events & troubleshooting

```bash
k get events --sort-by=.lastTimestamp
k get events --field-selector involvedObject.name=<pod>
k get ep <svc>                         # no endpoints => selector mismatch
k auth can-i <verb> <resource> --as=<user|sa>
k auth can-i --list --as=<user|sa> -n <ns>
k explain pod.spec.containers --recursive
```

## Node admin

```bash
k get nodes -o wide
k cordon <node>
k drain <node> --ignore-daemonsets --delete-emptydir-data
k uncordon <node>
k taint node <n> key=value:NoSchedule
k taint node <n> key-                  # remove taint
k label node <n> disktype=ssd
```

## JSONPath output (useful for scripting)

```bash
k get pods -o jsonpath='{.items[*].metadata.name}'
k get pods -o jsonpath='{range .items[*]}{.metadata.name}{"\t"}{.status.phase}{"\n"}{end}'
k get pv -o jsonpath='{.items[?(@.spec.capacity.storage=="1Gi")].metadata.name}'
```

## One-liner recipes

```bash
# Delete all failed pods
k get po -A --field-selector=status.phase=Failed -o jsonpath='{range .items[*]}{.metadata.namespace}/{.metadata.name} {end}'

# Scale all deploys in a namespace to 0
for d in $(k get deploy -o name); do k scale $d --replicas=0; done

# Most CPU-hungry pod in a ns
k top pod --sort-by=cpu | head

# Drain a node by label
for n in $(k get no -l zone=old -o name); do k drain $n --ignore-daemonsets --delete-emptydir-data; done
```

## Etcd backup (kubeadm cluster)

```bash
ETCDCTL_API=3 etcdctl \
  --endpoints=https://127.0.0.1:2379 \
  --cacert=/etc/kubernetes/pki/etcd/ca.crt \
  --cert=/etc/kubernetes/pki/etcd/server.crt \
  --key=/etc/kubernetes/pki/etcd/server.key \
  snapshot save /data/backup.db

ETCDCTL_API=3 etcdctl snapshot restore /data/backup.db --data-dir /var/lib/etcd-new
```

## kubeadm upgrade (1.29 → 1.30 example)

```bash
# on control plane
kubeadm upgrade plan
apt install -y kubeadm=1.30.0-00
kubeadm upgrade apply v1.30.0
apt install -y kubelet=1.30.0-00 kubectl=1.30.0-00
systemctl daemon-reload && systemctl restart kubelet

# on each worker
kubectl drain <node> --ignore-daemonsets
apt install -y kubeadm=1.30.0-00
kubeadm upgrade node
apt install -y kubelet=1.30.0-00
systemctl daemon-reload && systemctl restart kubelet
kubectl uncordon <node>
```

## Keyboard life-savers

| Keys | Effect |
|------|--------|
| `Ctrl-R` | Shell history search |
| `!!` | Repeat last command |
| `sudo !!` | Repeat last command with sudo |
| `!$` | Last argument of previous command |
| `Alt-.` | Also: last argument of previous command |
| `Ctrl-A` / `Ctrl-E` | Jump to line start / end |
