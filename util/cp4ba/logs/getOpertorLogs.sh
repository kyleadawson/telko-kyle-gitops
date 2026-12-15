#!/bin/bash
############################################################
#Author           : Kyle Dawson
#Author email     : Kyle.Dawson@us.ibm.com
#Original Date    : 2024-11-20
############################################################
#   This will get CP4BA operator logs
#   Requirements:
#           oc access to cluster with cluster admin privileges
############################################################
DIR="$( cd "$( dirname "$0" )" && pwd )"
source ${DIR}/../../common.sh
NAMESPACE=${1}
if [[ -z "${NAMESPACE}" ]]; then   
    getTelkoNamespace
fi
printHeaderMessage "Opertor Logs"
echo "Please select the operator you want to view logs from:"
select OPERATOR_LIST in ibm-cp4a-operator ibm-content-operator ibm-odm-operator ibm-workflow-operator ibm-iam-operator ibm-zen-operator ibm-ads-operator ibm-cp4a-wfps-operator ibm-pfs-operator
do
    case ${OPERATOR_LIST} in
        ibm-cp4a-operator|ibm-content-operator|ibm-odm-operator|ibm-iam-operator|ibm-workflow-operator|ibm-zen-operator|ibm-ads-operator|ibm-cp4a-wfps-operator|ibm-pfs-operator)
            OPERATOR=${OPERATOR_LIST}
            break
            ;;
        *)
            echo "Invalid entry. Please enter number from list above"
            ;;
    esac
done
oc logs -n ${NAMESPACE} --tail=100 -f deployment/${OPERATOR} | grep -v proxy | grep -v reflector.go:148


