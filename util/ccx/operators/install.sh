#!/bin/bash
############################################################
#Author           : Kyle Dawson
#Author email     : Kyle.Dawson@us.ibm.com
#Original Date    : 2025-04-16
############################################################
DIR="$( cd "$( dirname "$0" )" && pwd )"
DEPLOYER_ARGS="--no-validate"
applyNameSpaceLabels()
{
  local NAMESPACE_DESCRIPTION="ccx"
  local PROJECT_NAME="telko"
  local TELKO_VERSION="v1.8"
  local CURRENT_DATE_TIME=`date +"%Y-%m-%d"`
  oc annotate namespace ${NAMESPACE} openshift.io/display-name="${NAMESPACE_DESCRIPTION}" --overwrite > /dev/null 2>&1
  oc annotate namespace ${NAMESPACE} openshift.io/requester="${PROJECT_NAME}" --overwrite > /dev/null 2>&1
  oc annotate namespace ${NAMESPACE} openshift.io/description="This project was built with ${PROJECT_NAME} ${FNCM_KUSTOMIZE_VERSION}" --overwrite > /dev/null 2>&1
  oc label namespace ${NAMESPACE} openshift.ibm/builtBy=${PROJECT_NAME} --overwrite > /dev/null 2>&1
  oc label namespace ${NAMESPACE} ${PROJECT_NAME}.ibm/deployDate=${CURRENT_DATE_TIME} --overwrite > /dev/null 2>&1
  oc label namespace ${NAMESPACE} ${PROJECT_NAME}.ibm/buildVersion=${TELKO_VERSION} --overwrite > /dev/null 2>&1
}
fncmInstallOperators()
{
    CONTAINER_SAMPLES_BASE=/opt/ibm/ccx-case/${CCX_CASE_VERSION}
    if [ ! -d "${CONTAINER_SAMPLES_BASE}" ]; then
        ${DIR}/../case/install.sh ${CCX_CASE_VERSION}
    fi
    cd ${CONTAINER_SAMPLES_BASE}
    #Precheck cli tools
    ###########################
    FOUND_PIP=$(which pip | grep -c pip)
    if [ "${FOUND_PIP}" == "0" ]; then
        yum -y install pip
    fi

    FOUND_PODMAN=$(which podman | grep -c podman)
    if [ "${FOUND_PODMAN}" == "0" ]; then
        yum -y install podman
    fi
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
    export LICENSE_TYPE="Essentials"
    export ENTITLEMENT_KEY=${IBM_ENTITLEMENT_KEY}

    find ${CONTAINER_SAMPLES_BASE}/scripts/silent_config/ -type f | grep silent_install_deployoperator.toml| xargs sed -i'' "s/LICENSE_TYPE =.*/LICENSE_TYPE = \"${LICENSE_TYPE}\"/g"
    find ${CONTAINER_SAMPLES_BASE}/scripts/silent_config/ -type f | grep silent_install_deployoperator.toml| xargs sed -i'' "s/ENTITLEMENT_KEY = .*/ENTITLEMENT_KEY = \"${IBM_ENTITLEMENT_KEY}\"/g"
    find ${CONTAINER_SAMPLES_BASE}/scripts/silent_config/ -type f | grep silent_install_deployoperator.toml| xargs sed -i'' "s/NAMESPACE =.*/NAMESPACE = \"${NAMESPACE}\"/g"
    find ${CONTAINER_SAMPLES_BASE}/scripts/silent_config/ -type f | grep silent_install_deployoperator.toml| xargs sed -i'' "s/LICENSE_ACCEPT =.*/LICENSE_ACCEPT = true/g"

    case ${CCX_CASE_VERSION} in
        26.0.1|26.0.2|26.0.3|26.1.0)
            cd ${CONTAINER_SAMPLES_BASE}/scripts
            python3 -m pip install -r requirements.txt  > pip-install.log 2>&1           
            python3 deploy_operator.py --silent
            ;;
        *)
            echo "Unknown/Unsupported Version ${CCX_CASE_VERSION}"
            ;;
    esac  
}

CCX_CASE_VERSION=${1}
if [ -z "${CCX_CASE_VERSION}" ]; then
    read -e -p "What version of CCX is this for?(26.1.0) " -i "26.1.0" CCX_CASE_VERSION
fi
NAMESPACE=${2}
if [ -z "${NAMESPACE}" ]; then
    read -e -p "What namespace do you want to deploy to? " -i "ccx-dev1" NAMESPACE
fi
export NAMESPACE=${NAMESPACE}    
fncmInstallOperators
applyNameSpaceLabels


