#!/bin/bash
############################################################
#Author           : Kyle Dawson
#Author email     : Kyle.Dawson@us.ibm.com
#Original Date    : 2025-08-14
############################################################
DIR="$( cd "$( dirname "$0" )" && pwd )"

BAI_VERSION=${1}
if [ -z "${BAI_VERSION}" ]; then
    read -e -p "What version of cp4ba is this for?(24.0.0, 24.0.1 or 25.0.0) " -i "25.0.0" BAI_VERSION
fi
NAME_SPACE=${2}
if [ -z "${NAME_SPACE}" ]; then
    read -e -p "What namespace do you want to deploy to? " -i "bai-dev1" NAME_SPACE
fi
BAI_AIR_GAP=${3}
if [ -z "${BAI_AIR_GAP}" ]; then
        read -e -p "Airgap Mode (Yes/No):  " -i "No"  BAI_AIR_GAP
fi

BAI_MULTIPLE_DEPLOYED=${4}

${DIR}/delete.sh ${BAI_VERSION} ${NAME_SPACE} ${BAI_MULTIPLE_DEPLOYED}
${DIR}/install.sh ${BAI_VERSION} ${NAME_SPACE} ${BAI_AIR_GAP}