#!/bin/bash
############################################################
#Author           : Kyle Dawson
#Author email     : Kyle.Dawson@us.ibm.com
#Original Date    : 2023-09-17
############################################################
#   This will delete pods(Succeeded, Error and Failed)
#   Requirements:
#           oc access to cluster with cluster admin privileges
############################################################
DIR="$( cd "$( dirname "$0" )" && pwd )"
source ${DIR}/../../common.sh
NAMESPACE=${1}
if [[ -z "${NAMESPACE}" ]]; then
    getTelkoNamespace
        NAMESPACES=${NAMESPACE}
fi
if [[ "${NAMESPACE}" == "all" ]]; then
    NAMESPACES=$(oc projects -q | awk '{print $1}')
fi
deletePods()
{
        TYPE=${1}
        printHeaderMessage "Delete ${TYPE} Pods"
        for NAMESPACE in ${NAMESPACES} ; do
                echo "Namespace - ${NAMESPACE}"
                for POD in $(oc get pod --field-selector=status.phase==${TYPE} --no-headers -n ${NAMESPACE}  2> /dev/null |  awk '{print $1}'); do
                        oc delete pod ${POD} -n ${NAMESPACE}
                done
        done
        echo ""
}
deletePods Succeeded
deletePods Error
deletePods Failed