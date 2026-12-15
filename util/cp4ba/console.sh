#!/bin/bash
############################################################
#Author           : Kyle Dawson
#Author email     : Kyle.Dawson@us.ibm.com
#Original Date    : 2025-05-01
############################################################
DIR="$( cd "$( dirname "$0" )" && pwd )"
source ${DIR}/../common.sh
NAMESPACE=${1}
if [[ -z "${NAMESPACE}" ]]; then   
    getTelkoNamespace
fi
CP4BA_DEPLOYMENT_NAME="icp4adeploy01"
CP4BA_COMPONENT=${2}
if [[ -z "${CP4BA_COMPONENT}" ]]; then
         read -e -p "Please enter component (All/ODM/BAW/FileNet/BAI):  " -i "All"  CP4BA_COMPONENT
fi
CP4BA_COMPONENT=$(echo "${CP4BA_COMPONENT}" | tr '[:upper:]' '[:lower:]' )
clear
case ${CP4BA_COMPONENT} in
  all|odm)
      printHeaderMessage "ODM (Decisions) URLS"
      oc get cm ${CP4BA_DEPLOYMENT_NAME}-cp4ba-access-info -n ${NAMESPACE} -o jsonpath='{.data.odm-access-info}' | sed 's/: /\n/g'
      echo ""
      echo ""
      ;;&
  all|baw)
      printHeaderMessage "BAW (Workflow) URLS"
      echo "#########     Runtime     ##################"
      oc get cm ${CP4BA_DEPLOYMENT_NAME}-cp4ba-access-info -n ${NAMESPACE} -o jsonpath='{.data.workflow-server-access-info}' | sed 's/: /\n/g'   
      echo "#########     Authoring   ##################"
      oc get cm ${CP4BA_DEPLOYMENT_NAME}-cp4ba-access-info -n ${NAMESPACE} -o jsonpath='{.data.bastudio-access-info'} | sed 's/(Note.*//g' | sed 's/: /\n/g' | sed 's/Business/\nBusiness/g'| sed 's/Above URL.*//g'
      echo ""
      echo ""
      ;;&
  all|filenet)
      printHeaderMessage "FileNet (Content) URLS"
      echo "#########     CPE     ###############"
      oc get cm ${CP4BA_DEPLOYMENT_NAME}-cp4ba-access-info -n ${NAMESPACE} -o jsonpath='{.data.cpe-access-info}' | sed 's/: /\n/g' | sed 's/Content /\nContent /g' | sed 's/FileNet /\nFileNet/g'
      echo ""
      echo ""
      echo "#########  Navigator  ###############"
      oc get cm ${CP4BA_DEPLOYMENT_NAME}-cp4ba-access-info -n ${NAMESPACE} -o jsonpath='{.data.navigator-access-info}' | sed 's/: /\n/g' | sed 's/(Note.*//g' | sed 's/Above URL.*//g' | sed 's/Business/\nBusiness/g'
      echo ""
      echo ""
      echo "#########   Graphql   ###############"
      oc get cm ${CP4BA_DEPLOYMENT_NAME}-cp4ba-access-info -n ${NAMESPACE} -o jsonpath='{.data.graphql-access-info}' | sed 's/: /\n/g'
      echo ""
      echo ""
      echo "#########   CMIS      ###############"
      oc get cm ${CP4BA_DEPLOYMENT_NAME}-cp4ba-access-info -n ${NAMESPACE} -o jsonpath='{.data.cmis-access-info}' | sed 's/: /\n/g' | sed 's/Content /\nContent /g'
      echo ""
      echo ""      
      ;;&
 all|bai)
      printHeaderMessage "BAI (Business Automation Insights) URLS"
      oc get cm ${CP4BA_DEPLOYMENT_NAME}-cp4ba-access-info -n ${NAMESPACE} -o jsonpath='{.data.bai-access-info}' | grep -v "Kafka Sasl Mechanism" | grep -v "Kafka Security Protocol" | grep -v "OpenSearch connection secret" | grep -v "Kafka Bootstrap_Servers" | sed 's/: /\n/g' |  sed 's/BAI Desktop/\nBAI Desktop/g' |  sed 's/OpenSearch URL/\nOpenSearch URL/g'
      echo ""
      echo ""
      ;;&
esac
