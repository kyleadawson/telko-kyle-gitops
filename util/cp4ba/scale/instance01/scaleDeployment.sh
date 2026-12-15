#!/bin/bash
############################################################
#Author           : Kyle Dawson
#Author email     : Kyle.Dawson@us.ibm.com
#Original Date    : 2026-09-30
############################################################
set -euo pipefail

NAMESPACE="${2:-}"
if [ -z "${NAMESPACE}" ]; then
    read -e -p "What namespace do you want to scale: " -i cp4ba-dev NAMESPACE
fi
STATE_FILE="${STATE_FILE:-/tmp/deployments-scale-state-${NAMESPACE}.json}"


usage() {
    echo "Usage: $0 {down|up|status} [namespace]"
    echo ""
    echo "Commands:"
    echo "  down    - Saves current replica counts and scales all deployments to 0"
    echo "  up      - Restores deployments to their saved replica counts"
    echo "  status  - Displays current replica counts for all deployments"
    echo ""
    echo "Environment Variables (optional):"
    echo "  NAMESPACE   (default: cp4ba-dev1)"
    echo "  STATE_FILE  (default: /tmp/deployments-scale-state-<namespace>.json)"
    exit 1
}

# Allow passing namespace as second argument
if [ $# -ge 2 ]; then
    NAMESPACE="$2"
    STATE_FILE="/tmp/deployments-scale-state-${NAMESPACE}.json"
fi

check_prerequisites() {
    if ! command -v oc &>/dev/null && ! command -v kubectl &>/dev/null; then
        echo "[ERROR] Neither 'oc' nor 'kubectl' command found in PATH."
        exit 1
    fi
    CLI="oc"
    if ! command -v oc &>/dev/null; then
        CLI="kubectl"
    fi

    if ! command -v jq &>/dev/null; then
        echo "[ERROR] 'jq' is required to parse replica state. Please install jq."
        exit 1
    fi
}

scale_down() {
    echo "=========================================================="
    echo "  SCALING DOWN DEPLOYMENTS IN NAMESPACE: ${NAMESPACE}"
    echo "=========================================================="

    echo "[1/3] Fetching deployments and recording current replica counts..."
    
    # Capture deployment names and their spec.replicas (default to 1 if undefined)
    $CLI get deploy -n "${NAMESPACE}" -o json | jq '[.items[] | {name: .metadata.name, replicas: (.spec.replicas // 1)}]' > "${STATE_FILE}"

    TOTAL_DEPLOYS=$(jq '. | length' "${STATE_FILE}")
    if [ "$TOTAL_DEPLOYS" -eq 0 ]; then
        echo "[INFO] No deployments found in namespace '${NAMESPACE}'."
        exit 0
    fi

    echo "[INFO] Saved state for ${TOTAL_DEPLOYS} deployments to: ${STATE_FILE}"
    echo ""

    echo "[2/3] Scaling all deployments to 0..."
    for row in $(jq -r '.[] | @base64' "${STATE_FILE}"); do
        _decode() { echo "$row" | base64 -d | jq -r "$1"; }
        DEPLOY_NAME=$(_decode '.name')
        ORIG_REPLICAS=$(_decode '.replicas')

        if [ "$ORIG_REPLICAS" -gt 0 ]; then
            echo " -> Scaling down deployment/${DEPLOY_NAME} (was ${ORIG_REPLICAS})..."
            $CLI scale deploy "${DEPLOY_NAME}" --replicas=0 -n "${NAMESPACE}"
        else
            echo " -> Deployment/${DEPLOY_NAME} is already 0. Skipping."
        fi
    done

    echo ""
    echo "[3/3] Scale-down complete."
}

scale_up() {
    echo "=========================================================="
    echo "  SCALING UP DEPLOYMENTS IN NAMESPACE: ${NAMESPACE}"
    echo "=========================================================="

    if [ ! -f "${STATE_FILE}" ]; then
        echo "[WARN] State file '${STATE_FILE}' not found."
        echo "       Falling back to scaling all deployments to 1 replica."
        
        DEPLOYMENTS=$($CLI get deploy -n "${NAMESPACE}" -o jsonpath='{.items[*].metadata.name}')
        for DEPLOY_NAME in $DEPLOYMENTS; do
            echo " -> Scaling up deployment/${DEPLOY_NAME} to 1 replica..."
            $CLI scale deploy "${DEPLOY_NAME}" --replicas=1 -n "${NAMESPACE}"
        done
    else
        echo "[1/2] Restoring deployment replicas from state file: ${STATE_FILE}..."
        for row in $(jq -r '.[] | @base64' "${STATE_FILE}"); do
            _decode() { echo "$row" | base64 -d | jq -r "$1"; }
            DEPLOY_NAME=$(_decode '.name')
            RESTORE_REPLICAS=$(_decode '.replicas')

            if [ "$RESTORE_REPLICAS" -gt 0 ]; then
                echo " -> Scaling up deployment/${DEPLOY_NAME} to ${RESTORE_REPLICAS} replicas..."
                $CLI scale deploy "${DEPLOY_NAME}" --replicas="${RESTORE_REPLICAS}" -n "${NAMESPACE}"
            else
                echo " -> Skipping deployment/${DEPLOY_NAME} (saved state was 0 replicas)."
            fi
        done
    fi

    echo ""
    echo "[2/2] Scale-up complete."
}

show_status() {
    echo "=========================================================="
    echo "  CURRENT DEPLOYMENT STATUS IN NAMESPACE: ${NAMESPACE}"
    echo "=========================================================="
    $CLI get deploy -n "${NAMESPACE}" -o custom-columns=NAME:.metadata.name,DESIRED:.spec.replicas,READY:.status.readyReplicas,UP-TO-DATE:.status.updatedReplicas,AVAILABLE:.status.availableReplicas
}

# Main routing
check_prerequisites

case "${1:-}" in
    down)
        scale_down
        ;;
    up)
        scale_up
        ;;
    status)
        show_status
        ;;
    *)
        usage
        ;;
esac

