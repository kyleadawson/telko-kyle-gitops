#!/bin/bash
############################################################
#Author           : Kyle Dawson
#Author email     : Kyle.Dawson@us.ibm.com
#Original Date    : 2025-0-13
############################################################
DIR="$( cd "$( dirname "$0" )" && pwd )"

BAI_CASE_VERSION=${1}
if [ -z "${BAI_CASE_VERSION}" ]; then
    read -e -p "What version of bai is this for?(24.0.0, 24.0.1, or 25.0.0) " -i "25.0.0" BAI_CASE_VERSION
fi
BAI_AUTO_NAMESPACE=${2}
if [ -z "${BAI_AUTO_NAMESPACE}" ]; then
    read -e -p "What namespace do you want to deploy to? " -i "bai-dev1" BAI_AUTO_NAMESPACE
fi
BAI_AIR_GAP=${3}
if [ -z "${BAI_AIR_GAP}" ]; then
        read -e -p "Airgap Mode (Yes/No):  " -i "No"  BAI_AIR_GAP
fi
applyNameSpaceLabels()
{
  local NAMESPACE_NAME=${BAI_AUTO_NAMESPACE}
  local NAMESPACE_DESCRIPTION="bai"
  local PROJECT_NAME="telko"
  local BAI_KUSTOMIZE_VERSION="1.3"
  local CURRENT_DATE_TIME=`date +"%Y-%m-%d"`
  oc annotate namespace ${NAMESPACE_NAME} openshift.io/display-name="${NAMESPACE_DESCRIPTION}" --overwrite > /dev/null 2>&1
  oc annotate namespace ${NAMESPACE_NAME} openshift.io/requester="${PROJECT_NAME}" --overwrite > /dev/null 2>&1
  oc annotate namespace ${NAMESPACE_NAME} openshift.io/description="This project was built with ${PROJECT_NAME} ${BAI_KUSTOMIZE_VERSION}" --overwrite > /dev/null 2>&1
  oc label namespace ${NAMESPACE_NAME} openshift.ibm/builtBy=${PROJECT_NAME} --overwrite > /dev/null 2>&1
  oc label namespace ${NAMESPACE_NAME} ${PROJECT_NAME}.ibm/deployDate=${CURRENT_DATE_TIME} --overwrite > /dev/null 2>&1
  oc label namespace ${NAMESPACE_NAME} ${PROJECT_NAME}.ibm/buildVersion=${BAI_KUSTOMIZE_VERSION} --overwrite > /dev/null 2>&1
}

baiInstallOperators()
{
    CASE_TOOL_BASE=/opt/ibm/bai-case/${BAI_CASE_VERSION}/cert-kubernetes-bai/scripts/cpfs/installer_scripts/cp3pt0-deployment
    CERT_KUBERNETES_BASE=/opt/ibm/bai-case/${BAI_CASE_VERSION}/cert-kubernetes-bai
    if [ ! -d "${CASE_TOOL_BASE}" ]; then
        ${DIR}/../case/install.sh ${BAI_CASE_VERSION}
    fi
    export PATH=${PATH}:${CASE_TOOL_BASE}/../../yq/amd64/yq 
    export BAI_AUTO_PLATFORM="OCP"
    export BAI_AUTO_DEPLOYMENT_TYPE="production"
    export BAI_AUTO_NAMESPACE=${BAI_AUTO_NAMESPACE}
   
    # export BAI_AUTO_ALL_NAMESPACES=
    # export BAI_AUTO_CLUSTER_USER=
    if [[ -z "${IBM_ENTITLEMENT_KEY}" ]]; then
        prompt="Enter IBM Entitlement Key:${BLUE_TEXT}"
        while IFS= read -p "$prompt" -r -s -n 1 char
        do
            if [[ $char == $'\0' ]]
            then
                break
            fi
            prompt='*'
            IBM_ENTITLEMENT_KEY+="$char"
        done
        echo "export IBM_ENTITLEMENT_KEY=${IBM_ENTITLEMENT_KEY}" >> ~/.profile
        echo ""
    fi
    export BAI_AUTO_ENTITLEMENT_KEY=${IBM_ENTITLEMENT_KEY}
    export BAI_AUTO_SEPARATE_OPERATOR="No"
    export BAI_AUTO_PRIVATE_CATALOG="Yes"

    #Online/Airgap Mode
    ############
    #bug in 24.0.0
    export BAI_AUTO_AIGRAP_MODE=${BAI_AIR_GAP}
    
    export BAI_AUTO_AIRGAP_MODE=${BAI_AIR_GAP}
    case ${BAI_AUTO_AIRGAP_MODE} in
         Yes|YES|yes|y)
                read -e -p "Local Registry Host Name :  " BAI_AUTO_LOCAL_REGISTRY
                export BAI_AUTO_LOCAL_REGISTRY=${BAI_AUTO_LOCAL_REGISTRY}
                read -e -p "Local Registry User Name :  " BAI_AUTO_LOCAL_REGISTRY_USER
                export BAI_AUTO_LOCAL_REGISTRY_USER=${BAI_AUTO_LOCAL_REGISTRY_USER}                
                read -e -p "Local Registry Password :  "   BAI_AUTO_LOCAL_REGISTRY_PASSWORD
                export BAI_AUTO_LOCAL_REGISTRY_PASSWORD=${BAI_AUTO_LOCAL_REGISTRY_PASSWORD}
                export BAI_AUTO_PUSH_IMAGE_LOCAL_REGISTRY="Yes"
                echo "Running in Airgap Mode"
                ;;
         *)
         echo "Running in Online Mode"
         ;;
    esac
    case ${BAI_CASE_VERSION} in
        24.0.0|24.0.1|25.0.0)
            FOUND_PODMAN_COMMAND=`which podman | grep -c "podman"`
            if [ ${FOUND_PODMAN_COMMAND} == 0 ] ;then
                echo "Missing podman command, installing now."
                yum -y install podman > installingPodman.log
            fi
            ${CERT_KUBERNETES_BASE}/scripts/bai-clusteradmin-setup.sh 
            ;;
        *)
            echo "Unknown/Unsupported Version ${BAI_CASE_VERSION}"
            exit 1
            ;;
    esac  
}

baiInstallOperators /opt/ibm/bai-case/${BAI_CASE_VERSION}
applyNameSpaceLabels 
