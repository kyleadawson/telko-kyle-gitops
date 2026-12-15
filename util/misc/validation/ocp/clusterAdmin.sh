#!/bin/bash
############################################################
#Author           : Kyle Dawson
#Author email     : Kyle.Dawson@us.ibm.com
#Original Date    : 2025-08-28
############################################################
ICON_CHECK_MARK=`echo -e "\xE2\x9C\x85" `
ICON_RED_X=`echo -e "\xE2\x9D\x8C" `
OC_ID=$(oc whoami)
JQ_COMMAND=`which jq | grep -c "jq$"`
if [ ${JQ_COMMAND} == 0 ] ;then
    echo "Missing jq command, installing now."
    yum -y install jq > /dev/null
fi
CLUSTER_ADMIN_ACCESS=$(oc get clusterrolebindings -o json | jq '.items[] | select(.metadata.name=="cluster-admins") | .userNames')
echo "Testing cluster-admin access"
echo "######################################"
if [[ "${CLUSTER_ADMIN_ACCESS}" == *"Forbidden"* ]]; then
     echo "${ICON_RED_X} Failed ${OC_ID}"  
else
    echo "${ICON_CHECK_MARK} Success ${OC_ID}"
fi
