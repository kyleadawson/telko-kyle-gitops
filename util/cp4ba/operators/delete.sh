#!/bin/bash
############################################################
#Author           : Kyle Dawson
#Author email     : Kyle.Dawson@us.ibm.com
#Original Date    : 2025-06-06
############################################################
DIR="$( cd "$( dirname "$0" )" && pwd )"

CP4BA_VERSION=${1}
if [ -z "${CP4BA_VERSION}" ]; then
    read -e -p "What version of cp4ba is this for?(24.0.X, 24.1.X or 25.0.X) " -i "26.0.1" CP4BA_VERSION
fi
NAME_SPACE=${2}
if [ -z "${NAME_SPACE}" ]; then
    read -e -p "What namespace do you want to delete " -i "cp4ba-dev1" NAME_SPACE
fi
CP4BA_MULTIPLE_DEPLOYED=${3}

#Check if Case tools has been installed
################################################
CP4BA_CERT_KUBERNETES_HOME=/opt/ibm/cp4ba-case/${CP4BA_VERSION}/cert-kubernetes/scripts
if [ ! -d "${CP4BA_CERT_KUBERNETES_HOME}" ]; then
        ${DIR}/../case/install.sh ${CP4BA_VERSION}
fi

#If CR deployed, delete
################################################
CR_NOT_FOUND=$(oc get ICP4ACluster icp4adeploy01 -n ${NAME_SPACE} 2>&1 | grep -c "not found")
if [ "${CR_NOT_FOUND}" -ge 1 ]; then
        echo "###############################################################"
        echo "Deployment not found (icp4adeploy01), will continue without sleeping"
        echo "###############################################################"
else
        oc delete ICP4ACluster icp4adeploy01  -n ${NAME_SPACE} 
        echo "###############################################################"
        echo "Sleeping for 2 min to wait for operators to cleanup all resources"
        echo "###############################################################"
        sleep 120
fi
echo ""
echo ""
#Run Case Cleanup process
################################################
case ${CP4BA_MULTIPLE_DEPLOYED} in
  Yes|yes|YES)
        cp ${CP4BA_CERT_KUBERNETES_HOME}/cp4a-clean-up.sh ${CP4BA_CERT_KUBERNETES_HOME}/cp4a-clean-up.sh.orig
        find ${CP4BA_CERT_KUBERNETES_HOME}/cp4a-clean-up.sh -type f | xargs sed -i'' 's/read -.*rp "" ans/ans=Yes/g'
        ${CP4BA_CERT_KUBERNETES_HOME}/cp4a-clean-up.sh -n ${NAME_SPACE} -s
        mv ${CP4BA_CERT_KUBERNETES_HOME}/cp4a-clean-up.sh.orig ${CP4BA_CERT_KUBERNETES_HOME}/cp4a-clean-up.sh
        ;;
  No|no|NO)
        cp ${CP4BA_CERT_KUBERNETES_HOME}/cp4a-clean-up.sh ${CP4BA_CERT_KUBERNETES_HOME}/cp4a-clean-up.sh.orig
        find ${CP4BA_CERT_KUBERNETES_HOME}/cp4a-clean-up.sh -type f | xargs sed -i'' 's/read -.*rp "" ans/ans=No/g'
        ${CP4BA_CERT_KUBERNETES_HOME}/cp4a-clean-up.sh -n ${NAME_SPACE} -s
        mv ${CP4BA_CERT_KUBERNETES_HOME}/cp4a-clean-up.sh.orig ${CP4BA_CERT_KUBERNETES_HOME}/cp4a-clean-up.sh
        ;;
    *)
        ${CP4BA_CERT_KUBERNETES_HOME}/cp4a-clean-up.sh -n ${NAME_SPACE} -s
        ;;
esac