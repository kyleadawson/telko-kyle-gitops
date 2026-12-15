#!/bin/bash
############################################################
#Author           : Kyle Dawson
#Author email     : Kyle.Dawson@us.ibm.com
#Original Date    : 2023-10-27
############################################################
#   This will get FNCM operator logs
#   Requirements:
#           oc access to cluster with cluster admin privileges
############################################################
if [[ -z "${1}" ]]; then
    read -e -p "What namespace is this for? " -i "fncm-dev1" NAMESPACE
else
    NAMESPACE=${1}
fi
oc logs -n ${NAMESPACE} --tail=100 -f deployment/ibm-fncm-operator | grep -v proxy | grep -v reflector.go:148
