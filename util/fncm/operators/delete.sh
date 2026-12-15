#!/bin/bash
############################################################
#Author           : Kyle Dawson
#Author email     : Kyle.Dawson@us.ibm.com
#Original Date    : 2025-04-16
############################################################
DIR="$( cd "$( dirname "$0" )" && pwd )"
fncmCleanup()
{
    CONTAINER_SAMPLES_BASE=/opt/ibm/fncm-case/${FNCM_CASE_VERSION}/ibm-fncm-containers
    if [ ! -d "${CONTAINER_SAMPLES_BASE}" ]; then
        ${DIR}/../case/install.sh ${FNCM_CASE_VERSION}
    fi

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
    case ${PLATFORM} in
        ocp)
           export PLATFORM=1
           ;;
        roks)
            export PLATFORM=2
            ;;
        cncf)
            export PLATFORM=3
            ;;
        *)
            echo "Unknown/Unsupported Version ${FNCM_CASE_VERSION}"
            ;;
    esac  
    find ${CONTAINER_SAMPLES_BASE}/scripts/silent_config/ -type f | grep silent_install_cleandeployment.toml | xargs sed -i'' "s/PLATFORM =.*/PLATFORM = ${PLATFORM}/g"
    find ${CONTAINER_SAMPLES_BASE}/scripts/silent_config/ -type f | grep silent_install_cleandeployment.toml | xargs sed -i'' "s/NAMESPACE =.*/NAMESPACE = \"${NAMESPACE}\"/g"
    case ${FNCM_CASE_VERSION} in
        5.6.0|5.6.1|5.6.2|5.6.3|5.6.4|5.6.5|5.6.6|5.6.7|5.7.0|5.7.1|5.7.2|5.7.3|5.7.4)
            cd ${CONTAINER_SAMPLES_BASE}/scripts
            python3 -m pip install -r requirements.txt  > pip-install.log 2>&1
            python3 cleandeployment.py --silent 
            ;;
        *)
            echo "Unknown/Unsupported Version ${FNCM_CASE_VERSION}"
            ;;
    esac  
}


FNCM_CASE_VERSION=${1}
if [ -z "${FNCM_CASE_VERSION}" ]; then
    read -e -p "What version of FNCM is this for?(5.6.X or 5.7.X) " -i "5.7.4" FNCM_CASE_VERSION
fi
NAMESPACE=${2}
if [ -z "${NAMESPACE}" ]; then
    read -e -p "What namespace do you want to cleanup? " -i "fncm-dev1" NAMESPACE
fi 
PLATFORM=${3}
if [ -z "${PLATFORM}" ]; then
        read -e -p "What platform do you want to cleanup?(ocp, roks or cncf) " -i "ocp" PLATFORM
fi
PLATFORM=$(echo "${PLATFORM}" | tr '[:upper:]' '[:lower:]' )

fncmCleanup /opt/ibm/fncm-case/${FNCM_CASE_VERSION}
