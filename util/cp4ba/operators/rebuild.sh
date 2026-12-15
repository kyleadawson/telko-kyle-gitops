#!/bin/bash
############################################################
#Author           : Kyle Dawson
#Author email     : Kyle.Dawson@us.ibm.com
#Original Date    : 2025-06-06
############################################################
DIR="$( cd "$( dirname "$0" )" && pwd )"

CP4BA_VERSION=${1}
if [ -z "${CP4BA_VERSION}" ]; then
    read -e -p "What version of cp4ba is this for?(24.0.X, 24.1.X , 25.0.X or 26.0.X) " -i "26.0.1" CP4BA_CASE_VERSION
fi
NAME_SPACE=${2}
if [ -z "${NAME_SPACE}" ]; then
    read -e -p "What namespace do you want to redeploy to? " -i "cp4ba-dev1" NAME_SPACE
fi
CP4BA_AIR_GAP=${3}
if [ -z "${CP4BA_AIR_GAP}" ]; then
        read -e -p "Airgap Mode (Yes/No):  " -i "No"  CP4BA_AIR_GAP
fi
CP4BA_DEPLOYMENT_TYPE=${4}
if [ -z "${CP4BA_DEPLOYMENT_TYPE}" ]; then
    read -e -p " Deployment Type (production/starter):  " -i "Production"  CP4BA_STARTER
fi
CP4BA_MULTIPLE_DEPLOYED=${5}
CLUSTER_USER=${6}
${DIR}/delete.sh ${CP4BA_VERSION} ${NAME_SPACE} ${CP4BA_MULTIPLE_DEPLOYED}
${DIR}/install.sh ${CP4BA_VERSION} ${NAME_SPACE} ${CP4BA_AIR_GAP} ${CP4BA_DEPLOYMENT_TYPE} ${CLUSTER_USER}