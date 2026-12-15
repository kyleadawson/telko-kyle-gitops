#!/bin/bash
############################################################
#Author           : Kyle Dawson
#Author email     : Kyle.Dawson@us.ibm.com
#Original Date    : 2024-03-05
############################################################
#   This will delete all Persistent Volumes
#   Requirements:
#           oc access to cluster with cluster admin privileges
############################################################
NAME_SPACE=${1}
if [[ -z ${NAME_SPACE} ]]; then
    read -e -i "cp4ba-dev1" -p "Please enter the namespace for the PVs: " -i "bai-dev1" NAME_SPACE
fi
echo "###############################################################"
echo "Delete all PVs"
echo "###############################################################"
PVS=`oc get pv | grep Released | grep ${NAME_SPACE} | awk '{print $1 }' `
for PV in $PVS
do
        oc delete pv $PV
done