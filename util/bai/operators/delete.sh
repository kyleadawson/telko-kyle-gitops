#!/bin/bash
############################################################
#Author           : Kyle Dawson
#Author email     : Kyle.Dawson@us.ibm.com
#Original Date    : 2025-08-14
############################################################
DIR="$( cd "$( dirname "$0" )" && pwd )"

BAI_VERSION=${1}
if [ -z "${BAI_VERSION}" ]; then
    read -e -p "What version of bai is this for?( 24.0.0, 24.0.0 or 25.0.0) " -i "25.0.0" BAI_VERSION
fi
NAME_SPACE=${2}
if [ -z "${NAME_SPACE}" ]; then
    read -e -p "What namespace do you want to deploy to? " -i "bai-dev1" NAME_SPACE
fi
BAI_MULTIPLE_DEPLOYED=${3}

#Check if Case tools has been installed
################################################
CERT_KUBERNETES_HOME=/opt/ibm/bai-case/${BAI_VERSION}/cert-kubernetes-bai/scripts
if [ ! -d "${CERT_KUBERNETES_HOME}" ]; then
        ${DIR}/../case/install.sh ${BAI_VERSION}
fi

#If CR deployed, delete
################################################
CR_NOT_FOUND=$(oc get InsightsEngine baideployment01 -n ${NAME_SPACE} 2>&1 | grep -c "not found")
if [ "${CR_NOT_FOUND}" -ge 1 ]; then
        echo "###############################################################"
        echo "Deployment not found (baideployment01), will continue without sleeping"
        echo "###############################################################"
else
        oc delete InsightsEngine baideployment01  -n ${NAME_SPACE} 
        echo "###############################################################"
        echo "Sleeping for 2 min to wait for operators to cleanup all resources"
        echo "###############################################################"
        sleep 120
fi
echo ""
echo ""

#Run Case Cleanup process
################################################
cp ${CERT_KUBERNETES_HOME}/bai-clean-up.sh ${CERT_KUBERNETES_HOME}/bai-clean-up.sh.orig
#prevent Prompt
####################
find ${CERT_KUBERNETES_HOME}/bai-clean-up.sh -type f | xargs sed -i'' 's/^select_platform/#select_platform/g'
###Hard Code kubectl command not oc to support all deployment types
export CLI_CMD=kubectl
case ${BAI_MULTIPLE_DEPLOYED} in
  Yes|yes|YES)
        find ${CERT_KUBERNETES_HOME}/bai-clean-up.sh -type f | xargs sed -i'' 's/read -rp "" ans/ans=Yes/g'
        ${CERT_KUBERNETES_HOME}/bai-clean-up.sh -n ${NAME_SPACE} -s
        ;;
  No|no|NO)
        find ${CERT_KUBERNETES_HOME}/bai-clean-up.sh -type f | xargs sed -i'' 's/read -rp "" ans/ans=No/g'
        ${CERT_KUBERNETES_HOME}/bai-clean-up.sh -n ${NAME_SPACE} -s
        ;;
    *)
        ${CERT_KUBERNETES_HOME}/bai-clean-up.sh -n ${NAME_SPACE} -s
        ;;
esac
mv ${CERT_KUBERNETES_HOME}/bai-clean-up.sh.orig ${CERT_KUBERNETES_HOME}/bai-clean-up.sh
