#!/bin/bash
############################################################
#Author           : Kyle Dawson
#Author email     : Kyle.Dawson@us.ibm.com
#Original Date    : 2025-08-14
############################################################
#   This will delete the InsightsEngine CR
#   Requirements:
#           oc access to cluster with cluster admin privileges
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
BAI_VERSION=${2}
if [[ -z "${BAI_VERSION}" ]]; then
        read -e -p "Please enter BAI Version:  " -i "25.0.0"  BAI_VERSION
fi
BAI_MULTIPLE_DEPLOYED=${3}
${DIR}/../operators/delete.sh ${BAI_VERSION} ${NAME_SPACE}  ${BAI_MULTIPLE_DEPLOYED}