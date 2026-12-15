#!/bin/bash
############################################################
#Author           : Kyle Dawson
#Author email     : Kyle.Dawson@us.ibm.com
#Original Date    : 2023-11-12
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

printHeaderMessage "CPAdmin ID/Password"
ADMIN_USERNAME=$(oc get secret platform-auth-idp-credentials -n ${NAMESPACE} -o jsonpath='{.data.admin_username}' | base64 -d)
ADMIN_PASSWORD=$(oc get secret platform-auth-idp-credentials -n ${NAMESPACE} -o jsonpath='{.data.admin_password}' | base64 -d)
DASHBOARD_URL=$(oc get routes cpd --no-headers -n ${NAMESPACE} | awk '{print $2}')
echo "Cloud Pak Default Admin UserName:   ${ADMIN_USERNAME}"
echo "Cloud Pak Default Admin Password:   ${ADMIN_PASSWORD}"
echo "Cloud Pak Dashboard URL:            ${BLUE_TEXT}https://${DASHBOARD_URL}${RESET_TEXT}"




