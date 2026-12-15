#!/bin/bash
############################################################
#Author           : Kyle Dawson
#Author email     : Kyle.Dawson@us.ibm.com
#Original Date    : 2026-12-14
############################################################
# Remove stale cluster-scoped objects left behind by OLM
# after a CP4BA operator namespace is deleted/reinstalled.
#
# Deletes ClusterRoles, ClusterRoleBindings and Validating/
# MutatingWebhookConfigurations labelled
#   olm.owner.namespace=<namespace>
# whose owning CSV (olm.owner label) no longer exists in <namespace>.
#
# Usage:
#   cleanup-cluster-scoped.sh <namespace> [-n|--dry-run]
#
# Example:
#   ./cleanup-cluster-scoped.sh cp4ba-decisions-dev1 --dry-run
#   ./cleanup-cluster-scoped.sh cp4ba-decisions-dev1
############################################################
NAME_SPACE=""
DRY_RUN=0
for arg in "$@"; do
  case "${arg}" in
    -n|--dry-run) DRY_RUN=1 ;;
    -h|--help)    sed -n '2,17p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
    -*)           echo "Unknown option: ${arg}"; exit 1 ;;
    *)            NAME_SPACE="${arg}" ;;
  esac
done

if [ -z "${NAME_SPACE}" ]; then
  read -e -p "What namespace do you want to clean up " -i "cp4ba-dev1" NAME_SPACE
fi

# Must be logged in, otherwise an empty CSV list would make every object look stale
if ! oc whoami >/dev/null 2>&1; then
  echo "Not logged in to a cluster. Run 'oc login' first."
  exit 1
fi

# CSVs that still exist in the namespace
LIVE=$(oc get csv -n "${NAME_SPACE}" -o name 2>/dev/null | sed 's#.*/##')

# If the namespace exists but has no CSVs yet, OLM may still be installing,
# and every cluster role would look stale. Refuse to continue.
if oc get ns "${NAME_SPACE}" >/dev/null 2>&1 && [ -z "${LIVE}" ]; then
  echo "Namespace ${NAME_SPACE} exists but has no CSVs yet (OLM may still be installing)."
  echo "Refusing to continue."
  exit 1
fi

COUNT=0
for KIND in clusterrole clusterrolebinding validatingwebhookconfiguration mutatingwebhookconfiguration; do
  while read -r NAME OWNER; do
    [ -z "${NAME}" ] && continue
    # Owned by the OperatorGroup, not a CSV
    [ "${OWNER}" = "ibm-cp4a-operator-catalog-group" ] && continue
    # Owning CSV still exists
    echo "${LIVE}" | grep -qx "${OWNER}" && continue

    if [ "${DRY_RUN}" -eq 1 ]; then
      echo "[dry-run] ${KIND}/${NAME}  (owner: ${OWNER})"
    else
      oc delete "${KIND}" "${NAME}" --wait=false
    fi
    COUNT=$((COUNT + 1))
  done < <(oc get "${KIND}" -l "olm.owner.namespace=${NAME_SPACE}" --no-headers \
             -o custom-columns='NAME:.metadata.name,OWNER:.metadata.labels.olm\.owner' 2>/dev/null)
done

if [ "${DRY_RUN}" -eq 1 ]; then
  echo "Stale cluster-scoped objects found: ${COUNT} (dry run, nothing deleted)"
else
  echo "Stale cluster-scoped objects deleted: ${COUNT}"
fi