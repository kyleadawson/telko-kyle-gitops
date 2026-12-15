#!/bin/bash
############################################################
#Author           : Kyle Dawson
#Author email     : Kyle.Dawson@us.ibm.com
#Original Date    : 2026-10-24
############################################################
DIR="$( cd "$( dirname "$0" )" && pwd )"
fncmCleanup()
{
    CONTAINER_SAMPLES_BASE=/opt/ibm/ccx-case/${CCX_CASE_VERSION}
    if [ ! -d "${CONTAINER_SAMPLES_BASE}" ]; then
        ${DIR}/../case/install.sh ${CCX_CASE_VERSION}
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
           export PLATFORM=OCP
           ;;
        cncf)
            export PLATFORM=CNCF
            ;;
        *)
            echo "Unknown/Unsupported Platform:  ${PLATFORM}"
            ;;
    esac  
    find ${CONTAINER_SAMPLES_BASE}/scripts/silent_config/ -type f | grep silent_install_cleandeployment.toml | xargs sed -i'' "s/PLATFORM =.*/PLATFORM = \"${PLATFORM}\"/g"
    find ${CONTAINER_SAMPLES_BASE}/scripts/silent_config/ -type f | grep silent_install_cleandeployment.toml | xargs sed -i'' "s/NAMESPACE =.*/NAMESPACE = \"${NAMESPACE}\"/g"
    case ${CCX_CASE_VERSION} in
        26.0.1|26.0.2|26.0.3|26.1.0)
            cd ${CONTAINER_SAMPLES_BASE}/scripts
            python3 -m pip install -r requirements.txt  > pip-install.log 2>&1
            python3 clean_deployment.py --silent 
            ;;
        *)
            echo "Unknown/Unsupported Version ${CCX_CASE_VERSION}"
            ;;
    esac  
}


CCX_CASE_VERSION=${1}
if [ -z "${CCX_CASE_VERSION}" ]; then
    read -e -p "What version of CCX is this for?(26.0.1, 26.0.2, 26.0.3 or 26.1.0) " -i "26.1.0" CCX_CASE_VERSION
fi
NAMESPACE=${2}
if [ -z "${NAMESPACE}" ]; then
    read -e -p "What namespace do you want to cleanup? " -i "ccx-dev1" NAMESPACE
fi 
PLATFORM=${3}
if [ -z "${PLATFORM}" ]; then
        read -e -p "What platform do you want to cleanup?(ocp, or cncf) " -i "ocp" PLATFORM
fi
PLATFORM=$(echo "${PLATFORM}" | tr '[:upper:]' '[:lower:]' )

fncmCleanup
