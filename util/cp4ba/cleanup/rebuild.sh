#!/bin/bash
############################################################
#Author           : Kyle Dawson
#Author email     : Kyle.Dawson@us.ibm.com
#Original Date    : 2023-09-17
############################################################
#   This will delete and rebuild the ICP4ACluster CR and Databases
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
         read -e -p "Please enter namespace:  " -i "cp4ba-dev1"  NAME_SPACE
fi
ENV_NAME=${2}
if [[ -z "${ENV_NAME}" ]]; then
        read -e -p "Please enter environment name:  " -i "dev1"  ENV_NAME
fi
CP4BA_VERSION=${3}
if [[ -z "${CP4BA_VERSION}" ]]; then
        read -e -p "Please enter CP4BA Version:  " -i "24.1.0"  CP4BA_VERSION
fi
CP4BA_COMPONENT=${4}
if [[ -z "${CP4BA_COMPONENT}" ]]; then
        read -e -p "Please enter CP4BA component(odm/baw/filenet/adp/none):  " -i "all"  CP4BA_COMPONENT
fi
CP4BA_COMPONENT=$(echo "${CP4BA_COMPONENT}" | tr '[:upper:]' '[:lower:]' )
CP4BA_DEPLOYMENT_TYPE=${5}
if [ -z "${CP4BA_DEPLOYMENT_TYPE}" ]; then
    read -e -p " Deployment Type (production/starter):  " -i "Production"  CP4BA_STARTER
fi
CP4BA_MULTIPLE_DEPLOYED=${6}
CLUSTER_USER=${7}
DB_TYPE=${8}
DB_ENV_NAME=dev1
echo "Running command"
echo "#################################################################################"
echo "${DIR}/delete.sh ${NAME_SPACE} ${CP4BA_VERSION} ${CP4BA_MULTIPLE_DEPLOYED} ${CP4BA_COMPONENT} ${DB_ENV_NAME} ${DB_TYPE}"
echo ""
${DIR}/delete.sh ${NAME_SPACE} ${CP4BA_VERSION} ${CP4BA_MULTIPLE_DEPLOYED} ${CP4BA_COMPONENT} ${DB_ENV_NAME} ${DB_TYPE}
echo "###############################################################"
echo "Create Databases"
echo "###############################################################"

case ${CP4BA_COMPONENT} in
  odm)
          #Decisions
          #####################################
          ${DIR}/../database/odm/createDBs.sh ${DB_ENV_NAME} ${DB_TYPE}
          ;;
  baw)
          #Workflow
          #####################################
          ${DIR}/../database/baw/createDBs.sh ${DB_ENV_NAME} ${DB_TYPE}
          echo ""
          echo ""
          ;;
  filenet)
          #Content
          #####################################
          ${DIR}/../database/filenet/createDBs.sh ${DB_ENV_NAME} ${DB_TYPE}
          echo ""
          echo ""
          ;;
  none)
          echo "No databases will be created"
          echo ""
          echo ""
          ;;
  *)
          echo "Invalid Component name  - ${CP4BA_COMPONENT}"
          echo "Supported Options odm/baw/filenet/none "
          exit 1
          ;;
esac
echo "###############################################################" 
echo "Deploy CP4BA Operators"
echo "###############################################################"
echo "Running command"
echo "#################################################################################"
echo "${DIR}/../../../util/cp4ba/operators/install.sh ${CP4BA_VERSION} ${NAME_SPACE} No ${CP4BA_DEPLOYMENT_TYPE}  ${CLUSTER_USER}"
echo ""
${DIR}/../../../util/cp4ba/operators/install.sh ${CP4BA_VERSION} ${NAME_SPACE} No ${CP4BA_DEPLOYMENT_TYPE} ${CLUSTER_USER} 

echo "###############################################################" 
echo "Deploy CP4BA CR"
echo "###############################################################"
echo "Running command"
echo "#################################################################################"
echo "oc apply -k ${DIR}/../../../overlays/cp4ba/${ENV_NAME}/"
echo ""
oc apply -k ${DIR}/../../../overlays/cp4ba/${ENV_NAME}/
echo ""