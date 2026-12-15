#!/bin/bash
############################################################
#Author           : Kyle Dawson
#Author email     : Kyle.Dawson@us.ibm.com
#Original Date    : 2023-09-17
############################################################
#   This will delete the ICP4ACluster CR
#   Requirements:
#           oc access to cluster with cluster admin privileges
############################################################
NAME_SPACE=${1}
if [[ -z "${NAME_SPACE}" ]]; then
    read -e -p "Please enter namespace to cleanup PVCs? " -i "cp4ba-dev1" NAME_SPACE
fi

echo "###############################################################"
echo "Delete all PVCs"
echo "###############################################################"
PVCS=`oc get pvc -n ${NAME_SPACE} | grep -v NAME | awk '{print $1 }' `
for PVC in $PVCS
do
        oc delete pvc -n ${NAME_SPACE} $PVC > /dev/null 2>&1 &
done