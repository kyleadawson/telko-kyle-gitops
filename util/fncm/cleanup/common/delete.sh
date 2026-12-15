#!/bin/bash
############################################################
#Author           : Kyle Dawson
#Author email     : Kyle.Dawson@us.ibm.com
#Original Date    : 2023-09-17
############################################################
#   This will delete the FNCMCluster CR, namespaces, databases
#   and PVCs
#   Requirements:
#           oc access to cluster with cluster admin privileges
############################################################
DIR="$( cd "$( dirname "$0" )" && pwd )"
NAME_SPACE=${1}
ENV_NAME=${2}
FNCM_CASE_VERSION=${3}
DEPLOYMENT_TYPE=${4}
${DIR}/../../operators/delete.sh ${FNCM_CASE_VERSION} ${NAME_SPACE} ${DEPLOYMENT_TYPE}
# oc delete FNCMCluster fncmdeploy01  -n ${NAME_SPACE} 
# echo "###############################################################"
# echo "Sleeping for 2 min to wait for operators cleanup all resources"
# echo "###############################################################"
# sleep 120
echo "###############################################################"
echo "Dropping DB2 Databases"
echo "###############################################################"
${DIR}/../../database/db2/dropDBs.sh ${ENV_NAME}
echo "###############################################################"
echo "Deleting Namespace" 
echo "###############################################################"
oc delete namespace ${NAME_SPACE} --force
echo "Delete all PVCs"
echo "###############################################################"
PVCS=`oc get pvc -n ${NAME_SPACE} | grep -v NAME | awk '{print $1 }' `
for PVC in $PVCS
do
        oc delete pvc -n ${NAME_SPACE} $PVC > /dev/null 2>&1 &
done