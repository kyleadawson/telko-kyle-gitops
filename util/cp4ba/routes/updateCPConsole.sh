#!/bin/bash
############################################################
#Author           : Kyle Dawson
#Author email     : Kyle.Dawson@us.ibm.com
#Original Date    : 2025-06-09
############################################################
DIR="$( cd "$( dirname "$0" )" && pwd )"
SHOULD_EXIT=0
CP4BA_CASE_VERSION=${1}
if [ -z "${CP4BA_CASE_VERSION}" ]; then
    read -e -p "What version of cp4ba is this for?(24.0.3, 24.1.0, 24.1.1, 24.1.2 etc) " -i "24.1.2" CP4BA_CASE_VERSION
fi
CP_COMMON_SERVIES_HOME=/opt/ibm/cp4ba-case/${CP4BA_CASE_VERSION}/ibm-cp-common-services/

#If Directory missing, install case tool
#####################################################
if [ ! -d "${CP_COMMON_SERVIES_HOME}" ]; then
    echo "${CP_COMMON_SERVIES_HOME} directory does NOT exists!"
    ${DIR}/../case/install.sh ${CP4BA_CASE_VERSION}
fi

CP4BA_AUTO_NAMESPACE=${2}
if [ -z "${CP4BA_AUTO_NAMESPACE}" ]; then
    read -e -p "What namespace do you want to deploy to? " -i "cp4ba-dev1" CP4BA_AUTO_NAMESPACE
fi

#If Namespace missing, exit
#####################################################
FOUND_NAMESPACE=$(oc get projects | grep ${CP4BA_AUTO_NAMESPACE} | grep -c Active)
if [  "${FOUND_NAMESPACE}" -ne 1 ]; then
    echo "Missing Namespace - ${CP4BA_AUTO_NAMESPACE}."
    SHOULD_EXIT=1
fi

CP4BA_HOSTNAME=${3}

#Validate cert files in current directory
#####################################################
if [ ! -f "ca.crt" ]; then
    echo "ca.crt file does NOT exists in current directory"
    SHOULD_EXIT=1
fi
if [ ! -f "tls.crt" ]; then
    echo "tls.crt file does NOT exists in current directory"
    SHOULD_EXIT=1
fi
if [ ! -f "tls.key" ]; then
    echo "tls.key file does NOT exists in current directory"
    SHOULD_EXIT=1
fi

if [ ${SHOULD_EXIT} -ne "0" ]; then
    exit 1
fi

if [ -f "${CP_COMMON_SERVIES_HOME}/inventory/ibmCommonServiceOperatorSetup/installer_scripts/cs-onprem-tenant-config.sh" ]; then
    #Make backup of script 
    #####################################################
    cp -fR ${CP_COMMON_SERVIES_HOME}/inventory/ibmCommonServiceOperatorSetup/installer_scripts/cs-onprem-tenant-config.sh \
        ${CP_COMMON_SERVIES_HOME}/inventory/ibmCommonServiceOperatorSetup/installer_scripts/cs-onprem-tenant-config.sh.orig

    #Update script with new values
    #####################################################
    find ${CP_COMMON_SERVIES_HOME}/inventory/ibmCommonServiceOperatorSetup/installer_scripts/cs-onprem-tenant-config.sh -type f | \
    xargs sed -i'' "s/csNamespace=.*/csNamespace=\"$CP4BA_AUTO_NAMESPACE\"/g"
    find ${CP_COMMON_SERVIES_HOME}/inventory/ibmCommonServiceOperatorSetup/installer_scripts/cs-onprem-tenant-config.sh -type f | \
    xargs sed -i'' "s/map_to_common_service_namespace=.*/map_to_common_service_namespace=\"$CP4BA_AUTO_NAMESPACE\"/g"
    find ${CP_COMMON_SERVIES_HOME}/inventory/ibmCommonServiceOperatorSetup/installer_scripts/cs-onprem-tenant-config.sh -type f | \
    xargs sed -i'' "s/custom_hostname=.*/custom_hostname=\"$CP4BA_HOSTNAME\"/g"


    #Run Process 
    #####################################################
    echo "Running ${CP_COMMON_SERVIES_HOME}/inventory/ibmCommonServiceOperatorSetup/installer_scripts/cs-onprem-tenant-config.sh " 
        ${CP_COMMON_SERVIES_HOME}/inventory/ibmCommonServiceOperatorSetup/installer_scripts/cs-onprem-tenant-config.sh



    #Restore original backup of script 
    #####################################################
    mv -f ${CP_COMMON_SERVIES_HOME}/inventory/ibmCommonServiceOperatorSetup/installer_scripts/cs-onprem-tenant-config.sh.orig \
        ${CP_COMMON_SERVIES_HOME}/inventory/ibmCommonServiceOperatorSetup/installer_scripts/cs-onprem-tenant-config.sh

else
    echo "${CP_COMMON_SERVIES_HOME}/inventory/ibmCommonServiceOperatorSetup/installer_scripts/cs-onprem-tenant-config.sh file does NOT exists."
    exit 1
fi

