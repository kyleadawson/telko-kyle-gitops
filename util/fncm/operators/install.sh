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
  local NAMESPACE_DESCRIPTION="fncm"
  local PROJECT_NAME="telko"
  local TELKO_VERSION="v1.7"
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
    CONTAINER_SAMPLES_BASE=/opt/ibm/fncm-case/${FNCM_CASE_VERSION}/ibm-fncm-containers
    if [ ! -d "${CONTAINER_SAMPLES_BASE}" ]; then
        ${DIR}/../case/install.sh ${FNCM_CASE_VERSION}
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
    export GLOBAL_CATALOG="false"
    export ENTITLEMENT_KEY=${IBM_ENTITLEMENT_KEY}
    case ${PLATFORM} in
        ocp|OCP)
           export PLATFORM=1
           ;;
        roks|ROKS)
            export PLATFORM=2
            ;;
        cncf|CNCF)
            export PLATFORM=3
            ;;
        *)
            echo "Unknown/Unsupported Platform:  ${PLATFORM}"
            ;;
    esac  

    find ${CONTAINER_SAMPLES_BASE}/scripts/silent_config/ -type f | grep silent_install_deployoperator.toml| xargs sed -i'' "s/GLOBAL_CATALOG =.*/GLOBAL_CATALOG = ${GLOBAL_CATALOG} /g"
    find ${CONTAINER_SAMPLES_BASE}/scripts/silent_config/ -type f | grep silent_install_deployoperator.toml| xargs sed -i'' "s/ENTITLEMENT_KEY = .*/ENTITLEMENT_KEY = \"${IBM_ENTITLEMENT_KEY}\"/g"
    find ${CONTAINER_SAMPLES_BASE}/scripts/silent_config/ -type f | grep silent_install_deployoperator.toml| xargs sed -i'' "s/PLATFORM =.*/PLATFORM = ${PLATFORM} /g"
    find ${CONTAINER_SAMPLES_BASE}/scripts/silent_config/ -type f | grep silent_install_deployoperator.toml| xargs sed -i'' "s/NAMESPACE =.*/NAMESPACE = \"${NAMESPACE}\"/g"
    find ${CONTAINER_SAMPLES_BASE}/scripts/silent_config/ -type f | grep silent_install_deployoperator.toml| xargs sed -i'' "s/LICENSE_ACCEPT =.*/LICENSE_ACCEPT = true/g"

    case ${FNCM_CASE_VERSION} in
        5.6.0|5.6.1|5.6.2|5.6.3|5.6.4|5.6.5|5.6.6|5.6.7|5.7.0|5.7.1|5.7.2|5.7.3|5.7.4|5.7.5)
            case ${FNCM_CASE_VERSION} in
                 5.6.0|5.6.1|5.6.2|5.6.3|5.6.4)
                    DEPLOYER_ARGS="" 
                    ;;
            esac
            cd ${CONTAINER_SAMPLES_BASE}/scripts
            python3 -m pip install -r requirements.txt  > pip-install.log 2>&1           
            python3 deployoperator.py --silent ${DEPLOYER_ARGS}
            ;;
        *)
            echo "Unknown/Unsupported Version ${FNCM_CASE_VERSION}"
            ;;
    esac  
}
applyIFix()
{
    if [ -f "${DIR}/../ifix/${FNCM_CASE_VERSION}/apply.sh" ] ; then
        echo "Apply temp ifix for this release"
        echo "#######################################################"
        ${DIR}/../ifix/${FNCM_CASE_VERSION}/apply.sh ${NAMESPACE}
        echo ""
    fi
}


FNCM_CASE_VERSION=${1}
if [ -z "${FNCM_CASE_VERSION}" ]; then
    read -e -p "What version of FNCM is this for?(5.6.X or 5.7.X) " -i "5.7.5" FNCM_CASE_VERSION
fi
NAMESPACE=${2}
if [ -z "${NAMESPACE}" ]; then
    read -e -p "What namespace do you want to deploy to? " -i "fncm-dev1" NAMESPACE
fi
export NAMESPACE=${NAMESPACE}    
PLATFORM=${3}
if [ -z "${PLATFORM}" ]; then
        read -e -p "What platform do you want to deploy to?(ocp, roks or cncf) " -i "ocp" PLATFORM
fi
export PLATFORM=${PLATFORM}  
fncmInstallOperators
applyIFix
applyNameSpaceLabels


