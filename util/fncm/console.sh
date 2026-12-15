#!/bin/bash
############################################################
#Author           : Kyle Dawson
#Author email     : Kyle.Dawson@us.ibm.com
#Original Date    : 2025-12-26
############################################################
DIR="$( cd "$( dirname "$0" )" && pwd )"
source ${DIR}/../common.sh
FNCM_DEPLOYMENT_NAME="fncmdeploy01"
NAMESPACE=${1}
if [[ -z "${NAMESPACE}" ]]; then   
    getTelkoNamespace
fi
FNCM_COMPONENT=${2}
if [[ -z "${FNCM_COMPONENT}" ]]; then
         read -e -p "Please enter component (All/cpe/navigator/ban/graphql/taskmanager/tm/iccsap):  " -i "All"  FNCM_COMPONENT
fi
clear
FNCM_COMPONENT=$(echo ${FNCM_COMPONENT} | tr '[:upper:]' '[:lower:]')
case ${FNCM_COMPONENT} in
  all|cpe)
      printHeaderMessage "CPE (Content Platform Engine) URLS"
      oc get cm ${FNCM_DEPLOYMENT_NAME}-fncm-access-info -n ${NAMESPACE} -o jsonpath='{.data.cpe-access-info}' | sed 's/: /\n/g'
      echo ""
      echo ""
      printHeaderMessage "CPE (Content Platform Engine - Stateless) URLS"
      oc get cm ${FNCM_DEPLOYMENT_NAME}-fncm-access-info -n ${NAMESPACE} -o jsonpath='{.data.cpe-stateless-access-info}' | sed 's/: /\n/g'
      echo ""
      echo ""
      ;;&
  all|graphql)
      printHeaderMessage "GraphQL URLS"
      oc get cm ${FNCM_DEPLOYMENT_NAME}-fncm-access-info -n ${NAMESPACE} -o jsonpath='{.data.graphql-access-info}' | sed 's/: /\n/g'
      echo ""
      echo ""
      ;;&
  all|iccsap)
      printHeaderMessage "ICCSAP URLS"
      oc get cm ${FNCM_DEPLOYMENT_NAME}-fncm-access-info -n ${NAMESPACE} -o jsonpath='{.data.ICCSAP-access-info}' | sed 's/: /\n/g'
      echo ""
      echo ""
      ;;&
  all|cmis)
      printHeaderMessage "CMIS URLS"
      oc get cm ${FNCM_DEPLOYMENT_NAME}-fncm-access-info -n ${NAMESPACE} -o jsonpath='{.data.cmis-access-info}' | sed 's/: /\n/g'
      echo ""
      echo ""
      ;;&
  all|ier)
      printHeaderMessage "IER URLS"
      oc get cm ${FNCM_DEPLOYMENT_NAME}-fncm-access-info -n ${NAMESPACE} -o jsonpath='{.data.ier-access-info}' | sed 's/: /\n/g'
      echo ""
      echo ""
      ;;&
  all|navigator|ban)
      printHeaderMessage "Navigator URLS"
      oc get cm ${FNCM_DEPLOYMENT_NAME}-fncm-access-info -n ${NAMESPACE} -o jsonpath='{.data.navigator-access-info}' | sed 's/: /\n/g'
      echo ""
      echo ""
      ;;&
  all|taskmanager|tm)
      printHeaderMessage "TaskManager URLS"
      oc get cm ${FNCM_DEPLOYMENT_NAME}-fncm-access-info -n ${NAMESPACE} -o jsonpath='{.data.taskmanager-access-info}' | sed 's/: /\n/g'
      echo ""
      echo ""
      ;;&
esac
