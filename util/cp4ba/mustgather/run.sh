#!/bin/bash
############################################################
#Author           : Kyle Dawson
#Author email     : Kyle.Dawson@us.ibm.com
#Original Date    : 2025-10-13
############################################################
#https://www.ibm.com/support/pages/mustgather-collecting-data-diagnose-issues-ibm-cloud-pak-business-automation
DIR="$( cd "$( dirname "$0" )" && pwd )"
source ${DIR}/functions.sh
source ${DIR}/../../common.sh

CP4BA_TICKET_NUMBER="$1"
CP4BA_TICKET_NAMESPACE="$2"
CP4BA_MUST_GATHER_COMPONENT="$3"

printHeaderMessage "Telko CP4BA Mustgather - General Info"
echo "Following common steps from IBM Site"
echo "1) Collect Deployment Config"
echo "2) Run CPFS MustGather  - ${BLUE_TEXT}http://www.ibm.com/support/pages/node/6398264${RESET_TEXT}"
echo "3) Run CP4BA MustGather - ${BLUE_TEXT}https://www.ibm.com/support/pages/node/7002379${RESET_TEXT}"
echo "4) Collect logs from any failed pods"
echo "5) Collect all operator logs"
echo "6) Tar all files up in nice neat package to send to IBM"
echo "7) Optionally upload files to IBM via SFTP with your Transfer ID/Password"
echo "8) Display other environment information needed to put in the ticket"

cp4baMustGatherUserInfo
cp4baDeploymentConfig
cpfsMustGather
cpfsAuthandCRInfo
cp4baMustGather
cp4baFailedPodLogs
getBasicInfo
cp4baUploadMustGathertoIBM

printHeaderMessage "Collecting Info" 
echo "ALl your data is stored here            :      ${CP4BA_TMP_TICKET_DIRECTORY}"
echo "Complete IBM Must Gather Package        :      toIBM-${CP4BA_TICKET_NUMBER}-${RANDOM_NUMBER}.tar.gz"
echo "OCP Client Version Info                 :      ${OC_CLIENT_VERSION}"
echo "Kustomize Version Info                  :      ${KUSTOMIZE_VERSION}"
echo "OCP Server Version Info                 :      ${OC_SERVER_VERSION}"
echo "Kubernetes Version Info                 :      ${KUBERNETES_VERSION}"
echo "CP4BA Version Info                      :      ${CP4BA_DEPLOYMENT_VERSION}"

