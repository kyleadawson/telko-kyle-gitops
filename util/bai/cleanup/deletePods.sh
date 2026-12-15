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
    read -e -p "Please enter namespace to cleanup pods? " -i "bai-dev1" NAME_SPACE
fi

oc delete pod --field-selector=status.phase==Succeeded  -n ${NAME_SPACE} 
oc delete pod --field-selector=status.phase==Error  -n ${NAME_SPACE} 
oc delete pod --field-selector=status.phase==Failed  -n ${NAME_SPACE} 