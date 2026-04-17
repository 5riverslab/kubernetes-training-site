#!/usr/bin/env bash
# Smoke test the K3s lab cluster.
# Usage: ./verify.sh
set -euo pipefail

K="docker exec k3s-server kubectl"

echo ">>> Node status"
$K get nodes -o wide
echo ""

echo ">>> Core pods"
$K get pods -A
echo ""

echo ">>> Deploying test Nginx..."
$K create deployment smoketest --image=nginx:1.27-alpine --replicas=2 \
  --dry-run=client -o yaml | $K apply -f -

$K rollout status deployment/smoketest --timeout=90s

$K expose deployment smoketest --port=80 --target-port=80 --type=ClusterIP

echo ""
echo ">>> Hitting service from inside the cluster..."
$K run curltest --rm -i --restart=Never --image=curlimages/curl:8.7.1 -- \
  curl -s -m 5 http://smoketest | grep -q "Welcome to nginx" && \
  echo "   HTTP 200 from Nginx ✅" || { echo "   HTTP test FAILED ❌"; exit 1; }

echo ""
echo ">>> Cleaning up..."
$K delete deployment smoketest
$K delete service smoketest

echo ""
echo "✅ Cluster is healthy. You are ready for Week 1."
