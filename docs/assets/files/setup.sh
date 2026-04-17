#!/usr/bin/env bash
# Bootstrap the K3s lab cluster on Unraid.
# Usage: ./setup.sh
set -euo pipefail

LAB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ENV_FILE="${LAB_DIR}/.env"

echo ">>> K3s Lab bootstrap"
echo ">>> Working dir: ${LAB_DIR}"

# --- 1. Detect Unraid host IP ------------------------------------------------
if [[ -z "${UNRAID_HOST_IP:-}" ]]; then
  UNRAID_HOST_IP=$(ip route get 1.1.1.1 2>/dev/null | awk '{print $7; exit}')
  : "${UNRAID_HOST_IP:=127.0.0.1}"
fi
echo ">>> Unraid host IP: ${UNRAID_HOST_IP}"

# --- 2. Generate or load cluster token --------------------------------------
if [[ ! -f "${ENV_FILE}" ]]; then
  K3S_TOKEN=$(openssl rand -hex 32)
  cat > "${ENV_FILE}" <<EOF
K3S_TOKEN=${K3S_TOKEN}
UNRAID_HOST_IP=${UNRAID_HOST_IP}
EOF
  echo ">>> Generated new K3S_TOKEN and wrote .env"
else
  echo ">>> Reusing existing .env"
fi

# Export for docker compose
set -a
# shellcheck disable=SC1090
source "${ENV_FILE}"
set +a

mkdir -p "${LAB_DIR}/kubeconfig"

# --- 3. Bring up the cluster ------------------------------------------------
echo ">>> Starting cluster..."
docker compose -f "${LAB_DIR}/docker-compose.yml" up -d

echo ">>> Waiting for kubeconfig (up to 90s)..."
for i in $(seq 1 18); do
  if [[ -s "${LAB_DIR}/kubeconfig/kubeconfig.yaml" ]]; then
    break
  fi
  sleep 5
done

if [[ ! -s "${LAB_DIR}/kubeconfig/kubeconfig.yaml" ]]; then
  echo "!!! kubeconfig.yaml not produced. Check: docker logs k3s-server"
  exit 1
fi

# --- 4. Rewrite server address for external access --------------------------
cp "${LAB_DIR}/kubeconfig/kubeconfig.yaml" "${LAB_DIR}/kubeconfig.yaml"
sed -i "s#server: https://127.0.0.1:6443#server: https://${UNRAID_HOST_IP}:6443#" \
  "${LAB_DIR}/kubeconfig.yaml"

echo ""
echo ">>> Waiting for all 3 nodes to be Ready..."
for i in $(seq 1 24); do
  NODES_READY=$(docker exec k3s-server kubectl get nodes --no-headers 2>/dev/null \
                  | grep -c " Ready " || true)
  if [[ "${NODES_READY}" -ge 3 ]]; then
    break
  fi
  sleep 5
done

echo ""
docker exec k3s-server kubectl get nodes
echo ""
echo "✅ Cluster is up!"
echo ""
echo "  kubeconfig (external):   ${LAB_DIR}/kubeconfig.yaml"
echo "  API endpoint:            https://${UNRAID_HOST_IP}:6443"
echo ""
echo "On your laptop:"
echo "  scp root@${UNRAID_HOST_IP}:${LAB_DIR}/kubeconfig.yaml ~/.kube/unraid-k3s.yaml"
echo "  export KUBECONFIG=~/.kube/unraid-k3s.yaml"
echo "  kubectl get nodes"
echo ""
echo "Run ./verify.sh to smoke test the cluster."
