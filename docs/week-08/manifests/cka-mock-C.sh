#!/usr/bin/env bash
# CKA Mock C — simulate a NotReady node by cordoning and taint-evicting.
# Run on Unraid.
set -e

echo ">>> Cordoning k3s-agent2 and adding a NoExecute taint to simulate failure"
docker exec k3s-server kubectl cordon k3s-agent2
docker exec k3s-server kubectl taint node k3s-agent2 lab-broken=true:NoExecute --overwrite

echo ">>> The cluster will now evict all non-tolerating pods from k3s-agent2."
echo ">>> Your task: restore k3s-agent2 to Ready + schedulable without restarting the container."
echo ">>> Fix by removing the taint and uncordoning the node."
echo ">>>    kubectl taint node k3s-agent2 lab-broken-"
echo ">>>    kubectl uncordon k3s-agent2"
