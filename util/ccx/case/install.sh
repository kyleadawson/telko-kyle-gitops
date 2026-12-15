#!/bin/bash
############################################################
#Author           : Kyle Dawson
#Author email     : Kyle.Dawson@us.ibm.com
#Original Date    : 2026-10-23
############################################################
fncmInstallCaseTools()
{    
    if [ ! -z ${1} ]; then
        local TOOLS_PATH=${1}
    else
        echo "Invalid Tools Path = ${TOOLS_PATH}"
    fi
    rm -fR ${TOOLS_PATH}
    mkdir -p ${TOOLS_PATH}
    cd ${TOOLS_PATH}
    #Precheck cli tools
    ###########################
    FOUND_WGET=$(which wget | grep -c wget)
    if [ "${FOUND_WGET}" == "0" ]; then
        yum -y install wget
    fi
    echo "Downloading ibm-content-cortex-containers"

    git config --global advice.detachedHead false
    case ${CCX_CASE_VERSION} in
        26.0.1)
            CCX_CASE_TAG=v26.0.1
            ;;    
        26.0.2)
            CCX_CASE_TAG=v26.0.2
            ;;  
        26.0.3)
            CCX_CASE_TAG=v26.0.3
            ;;  
        26.1.0)
            CCX_CASE_TAG=v26.1.0
            ;;       
        *)
            echo "Unknown Version ${CCX_CASE_VERSION}"
            exit 99
            ;;
    esac
    if [ ! -z "${CCX_CASE_TAG}" ]; then
        echo "git clone -b ${CCX_CASE_TAG} https://github.com/ibm-ecm/ibm-content-cortex-containers.git"
        git -c advice.detachedHead=false clone -b ${CCX_CASE_TAG} https://github.com/ibm-ecm/ibm-content-cortex-containers.git
        rm -fR ibm-content-cortex-containers/.git
        mv ibm-content-cortex-containers/* ${TOOLS_PATH}
        rm -fR ibm-content-cortex-containers
        echo ""
        echo ""
        echo "Successfully installed ibm-content-cortex-containers to ${TOOLS_PATH}"
    fi

}
CCX_CASE_VERSION=${1}
if [ -z "${CCX_CASE_VERSION}" ]; then
    echo "Supported case versions: 26.0.X or 26.1.X"
    read -e -p "What case version of ibm-content-cortex-containers is this for? " -i "26.1.0" CCX_CASE_VERSION

fi
fncmInstallCaseTools /opt/ibm/ccx-case/${CCX_CASE_VERSION}
