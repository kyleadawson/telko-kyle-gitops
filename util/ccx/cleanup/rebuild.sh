#!/bin/bash
############################################################
#Author           : Kyle Dawson
#Author email     : Kyle.Dawson@us.ibm.com
#Original Date    : 2023-09-17
############################################################
#   This will delete and rebuild the FNCMCluster CR and Databases
#   Requirements:
#           oc access to cluster with cluster admin privileges
#           run as linux root id
############################################################
DIR="$( cd "$( dirname "$0" )" && pwd )"
if [[ -z "${1}" ]]; then
    read -e -p "What namespace is this for? " -i "fncm-dev1" NAMESPACE
else
    NAMESPACE=${1}
fi
if [[ -z "${2}" ]]; then
    read -e -p "What env is this for? " -i "dev1" ENVIRONMENT_NAME
else
    ENVIRONMENT_NAME=${2}
fi
if [[ -z "${3}" ]]; then
    read -e -p "What version is this for? " -i "5.6.4" FNCM_CASE_VERSION
else
    FNCM_CASE_VERSION=${3}
fi
if [[ -z "${4}" ]]; then
    read -e -p "What platform do you want to cleanup?(ocp, roks or cncf)" -i "ocp" DEPLOYMENT_TYPE
else
    DEPLOYMENT_TYPE=${4}
fi
${DIR}/common/rebuild.sh ${NAMESPACE} ${ENVIRONMENT_NAME} ${FNCM_CASE_VERSION} ${DEPLOYMENT_TYPE}