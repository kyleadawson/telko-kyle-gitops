#!/bin/bash
############################################################
# Wait until the CP4BA operators in a namespace are installed
# and healthy.
#
# Healthy means ALL of the following, for several checks in a row:
#   - the required operator CSV exists and is Succeeded
#     (default: ibm-cp4a-operator)
#   - every CatalogSource in the namespace is READY
#   - every Subscription has an installed CSV and is AtLatestKnown
#   - every InstallPlan is Complete
#   - every CSV is Succeeded
#   - every operator Deployment (label olm.owner) has all replicas ready
#   - the image pull secret exists (default: ibm-entitlement-key)
#
# Usage:
#   wait-operators-healthy.sh <namespace> [options]
#
# Options:
#   -t, --timeout <sec>     Give up after this many seconds (default 1800)
#   -i, --interval <sec>    Seconds between checks           (default 30)
#   -s, --stable <count>    Consecutive healthy checks needed (default 2)
#   -r, --require-csv <p>   CSV name prefix that must be Succeeded
#                           (default ibm-cp4a-operator)
#   -p, --pull-secret <n>   Pull secret that must exist (default ibm-entitlement-key)
#       --no-pull-secret    Do not check for a pull secret
#       --once              Check once and exit, do not wait
#   -h, --help              Show this help
#
# Exit codes:
#   0  healthy
#   1  not healthy (timed out, or --once and not healthy)
#   2  usage error / not logged in / namespace not found
#
# Example:
#   ./wait-operators-healthy.sh cp4ba-workflow-dev1
#   ./wait-operators-healthy.sh cp4ba-workflow-dev1 --once
############################################################

NAME_SPACE=""
TIMEOUT=1800
INTERVAL=30
STABLE=2
REQUIRE_CSV="ibm-cp4a-operator"
PULL_SECRET="ibm-entitlement-key"
ONCE=0

usage() { sed -n '2,38p' "$0" | sed 's/^# \{0,1\}//'; exit "${1:-0}"; }

while [ $# -gt 0 ]; do
  case "$1" in
    -t|--timeout)      TIMEOUT="$2"; shift 2 ;;
    -i|--interval)     INTERVAL="$2"; shift 2 ;;
    -s|--stable)       STABLE="$2"; shift 2 ;;
    -r|--require-csv)  REQUIRE_CSV="$2"; shift 2 ;;
    -p|--pull-secret)  PULL_SECRET="$2"; shift 2 ;;
    --no-pull-secret)  PULL_SECRET=""; shift ;;
    --once)            ONCE=1; shift ;;
    -h|--help)         usage 0 ;;
    -*)                echo "Unknown option: $1"; usage 2 ;;
    *)                 NAME_SPACE="$1"; shift ;;
  esac
done

if [ -z "${NAME_SPACE}" ]; then
  read -e -p "What namespace do you want to check " -i "cp4ba-dev1" NAME_SPACE
fi

if ! oc whoami >/dev/null 2>&1; then
  echo "Not logged in to a cluster. Run 'oc login' first."
  exit 2
fi

PROBLEMS=()

# Run all checks once. Fills the PROBLEMS array.
############################################################
check_once() {
  PROBLEMS=()
  local name state csv phase want have

  # Namespace
  if ! oc get ns "${NAME_SPACE}" >/dev/null 2>&1; then
    PROBLEMS+=("Namespace ${NAME_SPACE} does not exist yet")
    return
  fi

  # CatalogSources
  while read -r name state; do
    [ -z "${name}" ] && continue
    [ "${state}" = "READY" ] || PROBLEMS+=("CatalogSource ${name} is ${state}")
  done < <(oc get catalogsource -n "${NAME_SPACE}" --no-headers \
             -o custom-columns='N:.metadata.name,S:.status.connectionState.lastObservedState' 2>/dev/null)

  # Subscriptions
  local subs=0
  while read -r name state csv; do
    [ -z "${name}" ] && continue
    subs=$((subs + 1))
    if [ "${csv}" = "<none>" ] || [ -z "${csv}" ]; then
      PROBLEMS+=("Subscription ${name} has no installed CSV (state: ${state})")
    elif [ "${state}" != "AtLatestKnown" ]; then
      PROBLEMS+=("Subscription ${name} state is ${state}")
    fi
  done < <(oc get subscription -n "${NAME_SPACE}" --no-headers \
             -o custom-columns='N:.metadata.name,S:.status.state,C:.status.installedCSV' 2>/dev/null)
  [ "${subs}" -eq 0 ] && PROBLEMS+=("No Subscriptions found yet")

  # InstallPlans
  while read -r name phase; do
    [ -z "${name}" ] && continue
    [ "${phase}" = "Complete" ] || PROBLEMS+=("InstallPlan ${name} is ${phase}")
  done < <(oc get installplan -n "${NAME_SPACE}" --no-headers \
             -o custom-columns='N:.metadata.name,P:.status.phase' 2>/dev/null)

  # CSVs
  local required_ok=0
  while read -r name phase; do
    [ -z "${name}" ] && continue
    if [ "${phase}" != "Succeeded" ]; then
      PROBLEMS+=("CSV ${name} is ${phase}")
    elif [[ "${name}" == "${REQUIRE_CSV}"* ]]; then
      required_ok=1
    fi
  done < <(oc get csv -n "${NAME_SPACE}" --no-headers \
             -o custom-columns='N:.metadata.name,P:.status.phase' 2>/dev/null)
  [ "${required_ok}" -eq 1 ] || PROBLEMS+=("Required CSV ${REQUIRE_CSV}* is not Succeeded yet")

  # Operator Deployments
  while read -r name want have; do
    [ -z "${name}" ] && continue
    [ "${want}" = "0" ] && continue
    [ "${have}" = "<none>" ] && have=0
    [ "${want}" = "${have}" ] || PROBLEMS+=("Deployment ${name} ready ${have}/${want}")
  done < <(oc get deployment -n "${NAME_SPACE}" -l olm.owner --no-headers \
             -o custom-columns='N:.metadata.name,D:.spec.replicas,R:.status.readyReplicas' 2>/dev/null)

  # Pull secret
  if [ -n "${PULL_SECRET}" ] && ! oc get secret "${PULL_SECRET}" -n "${NAME_SPACE}" >/dev/null 2>&1; then
    local synced
    synced=$(oc get sealedsecret "${PULL_SECRET}" -n "${NAME_SPACE}" \
               -o jsonpath='{.status.conditions[?(@.type=="Synced")].message}' 2>/dev/null)
    if [ -n "${synced}" ]; then
      PROBLEMS+=("Secret ${PULL_SECRET} missing, SealedSecret not unsealed: ${synced}")
    else
      PROBLEMS+=("Secret ${PULL_SECRET} does not exist")
    fi
  fi
}

# Extra detail printed when giving up
############################################################
diagnostics() {
  echo ""
  echo "---- Diagnostics for ${NAME_SPACE} ----"
  echo "Pods with image pull or crash problems, or not scheduled/started:"
  oc get pods -n "${NAME_SPACE}" --no-headers 2>/dev/null \
    | grep -E "ImagePullBackOff|ErrImagePull|CrashLoopBackOff|CreateContainerConfigError|ContainerCreating|Init:|Pending|Terminating" \
    | head -15
  echo ""
  echo "Subscriptions without an installed CSV:"
  oc get subscription -n "${NAME_SPACE}" --no-headers \
     -o custom-columns='N:.metadata.name,C:.status.installedCSV,S:.status.state' 2>/dev/null | grep "<none>"
  echo ""
  echo "Recent warning events:"
  oc get events -n "${NAME_SPACE}" --field-selector type=Warning --sort-by=.lastTimestamp --no-headers 2>/dev/null \
    | tail -10 | cut -c1-220
}

# Main loop
############################################################
START=$(date +%s)
PASSES=0
LAST=""

echo "Checking CP4BA operators in ${NAME_SPACE} (timeout ${TIMEOUT}s, need ${STABLE} healthy check(s) in a row)"

while true; do
  check_once
  NOW=$(date +%s)
  ELAPSED=$((NOW - START))

  if [ "${#PROBLEMS[@]}" -eq 0 ]; then
    PASSES=$((PASSES + 1))
    echo "[$(date +%H:%M:%S)] healthy check ${PASSES}/${STABLE} (${ELAPSED}s)"
    if [ "${PASSES}" -ge "${STABLE}" ]; then
      echo ""
      echo "CP4BA operators in ${NAME_SPACE} are installed and healthy."
      exit 0
    fi
  else
    PASSES=0
    CURRENT=$(printf '%s\n' "${PROBLEMS[@]}")
    echo "[$(date +%H:%M:%S)] ${#PROBLEMS[@]} problem(s) (${ELAPSED}s)"
    if [ "${CURRENT}" != "${LAST}" ]; then
      printf '   - %s\n' "${PROBLEMS[@]}"
      LAST="${CURRENT}"
    fi
  fi

  if [ "${ONCE}" -eq 1 ]; then
    if [ "${#PROBLEMS[@]}" -eq 0 ]; then
      echo "CP4BA operators in ${NAME_SPACE} are healthy (single check)."
      exit 0
    fi
    exit 1
  fi

  if [ "${ELAPSED}" -ge "${TIMEOUT}" ]; then
    echo ""
    echo "Timed out after ${TIMEOUT}s. Still not healthy:"
    printf '   - %s\n' "${PROBLEMS[@]}"
    diagnostics
    exit 1
  fi

  sleep "${INTERVAL}"
done
