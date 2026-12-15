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
if [ "$EUID" -ne 0 ] ; then
    echo "Please run as root!!!!!!"
    echo "Exiting Script!!!!!!!"
    exit 99
fi
NAME_SPACE=${1}
ENV_NAME=${2}
FNCM_CASE_VERSION=${3}
DEPLOYMENT_TYPE=${4}
${DIR}/delete.sh ${NAME_SPACE} ${ENV_NAME} ${FNCM_CASE_VERSION} ${DEPLOYMENT_TYPE}
echo "Create DB2 Databases"
echo "###############################################################"
${DIR}/../../database/db2/createDBs.sh ${ENV_NAME}
echo "###############################################################"
echo "Deploy Secrets"
echo "###############################################################"
cp -fR /root/secrets/fncm/${ENV_NAME}/* ${DIR}/../../../../overlays/fncm/${ENV_NAME}/secrets/instance01
echo "Deploy FNCM Operators"
echo "###############################################################"
${DIR}/../../operators/install.sh ${FNCM_CASE_VERSION} ${NAME_SPACE} ${DEPLOYMENT_TYPE}
echo "Deploy FNCM CR"
echo "###############################################################"
oc apply -k ${DIR}/../../../../overlays/fncm/${ENV_NAME}/
