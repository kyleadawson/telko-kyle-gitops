#!/bin/bash
############################################################
#Author           : Kyle Dawson
#Author email     : Kyle.Dawson@us.ibm.com
#Original Date    : 2025-08-14
############################################################
#   This will delete and rebuild the InsightsEngine CR 
#   Requirements:
#           oc access to cluster with cluster admin privileges
#           run as linux root id
############################################################
DIR="$( cd "$( dirname "$0" )" && pwd )"
if [ "$EUID" -ne 0 ] ; then
    echo "Please run as root!!!!!!"
    echo "Exiting Script!!!!!!!"
    exit 99
fi
NAME_SPACE=${1}
if [[ -z "${NAME_SPACE}" ]]; then
         read -e -p "Please enter namespace:  " -i "bai-dev1"  NAME_SPACE
fi
ENV_NAME=${2}
if [[ -z "${ENV_NAME}" ]]; then
        read -e -p "Please enter environment name:  " -i "bai-dev1"  ENV_NAME
fi
BAI_VERSION=${3}
if [[ -z "${BAI_VERSION}" ]]; then
        read -e -p "Please enter BAI Version:  " -i "25.0.0"  BAI_VERSION
fi
BAI_MULTIPLE_DEPLOYED=${4}
if [[ -z "${BAI_MULTIPLE_DEPLOYED}" ]]; then
        read -e -p "Are there multiple BAI deployments in your cluster? (Yes/No)" -i "Yes"  BAI_MULTIPLE_DEPLOYED
fi
BAI_AIR_GAP=${5}
if [ -z "${BAI_AIR_GAP}" ]; then
        read -e -p "Airgap Mode (Yes/No):  " -i "No"  BAI_AIR_GAP
fi
${DIR}/delete.sh ${NAME_SPACE} ${BAI_VERSION} ${BAI_MULTIPLE_DEPLOYED}

echo "###############################################################" 
echo "Deploy BAI Operators"
echo "###############################################################"
${DIR}/../operators/install.sh ${BAI_VERSION} ${NAME_SPACE} ${BAI_AIR_GAP}

echo "###############################################################" 
echo "Deploy BAI CR"
echo "###############################################################"
oc apply -k ${DIR}/../../../overlays/bai/${ENV_NAME}/
