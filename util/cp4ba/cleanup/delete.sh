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
CP4BA_VERSION=${2}
if [[ -z "${CP4BA_VERSION}" ]]; then
        read -e -p "Please enter CP4BA Version:  " -i "24.1.0"  CP4BA_VERSION
fi
CP4BA_MULTIPLE_DEPLOYED=${3}
${DIR}/../operators/delete.sh ${CP4BA_VERSION} ${NAME_SPACE}  ${CP4BA_MULTIPLE_DEPLOYED}

CP4BA_COMPONENT=${4}
if [[ -z "${CP4BA_COMPONENT}" ]]; then
        read -e -p "Please enter database CP4BA component (odm/baw/filenet/adp/none):  " -i ""  CP4BA_COMPONENT
fi
ENV_NAME=${5}
if [[ -z "${ENV_NAME}" ]]; then
      ENV_NAME="dev1" 
fi
DB_TYPE=${6}
if [[ -z "${DB_TYPE}" ]]; then
      DB_TYPE="db2" 
fi
CP4BA_COMPONENT=$(echo "${CP4BA_COMPONENT}" | tr '[:upper:]' '[:lower:]' )
case ${CP4BA_COMPONENT} in
  odm)
          echo "###############################################################"
          echo "Dropping Decisions Databases"
          echo "###############################################################"
          ${DIR}/../database/odm/dropDBs.sh ${ENV_NAME} ${DB_TYPE} 
          echo ""
          echo ""
          ;;
  baw)
          echo "###############################################################"
          echo "Dropping Workflow Databases"
          echo "###############################################################"
          ${DIR}/../database/baw/dropDBs.sh ${ENV_NAME} ${DB_TYPE}
          echo ""
          echo ""
          ;;
  filenet)
          echo "###############################################################"
          echo "Dropping Content Databases"
          echo "###############################################################"
          ${DIR}/../database/filenet/dropDBs.sh ${ENV_NAME} ${DB_TYPE}
          echo ""
          echo ""
          ;;
  adp)
          echo "###############################################################"
          echo "Dropping Automation Document Processing Databases"
          echo "###############################################################"
          ${DIR}/../database/adp/dropDBs.sh ${ENV_NAME} ${DB_TYPE}
          echo ""
          echo ""
          ;;
  none)
          echo "No databases will be dropped"
          echo ""
          echo ""
          ;;
  *)
          echo "Invalid Component name  - ${CP4BA_COMPONENT}"
          echo "Supported Options odm/baw/filenet/adp "
          exit 1
          ;;
esac
