#!/bin/bash
############################################################
#Author           : Kyle Dawson
#Author email     : Kyle.Dawson@us.ibm.com
#Original Date    : 2025-04-08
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
    echo "Downloading ibm-fncm-containers"
    git config --global advice.detachedHead false
    case ${FNCM_CASE_VERSION} in
        5.6.0)
            FNCM_BRANCH=v5.6.0.0
            ;;    
        5.6.1)
            FNCM_BRANCH=v5.6.0.1-1
            ;;    
        5.6.2)
            FNCM_BRANCH=v5.6.0.1-2
            ;;
        5.6.3)
            FNCM_BRANCH=v5.6.0.1
            ;;
        5.6.4)
            FNCM_BRANCH=v5.6.0.2
            ;;
        5.6.5)
            FNCM_BRANCH=v5.6.0.3
            ;;
        5.6.6)
            FNCM_BRANCH=v5.6.0.4
            ;;
        5.6.7)
            FNCM_BRANCH=v5.6.0.5
            ;;
        5.7.0)
            FNCM_BRANCH=v5.7.0
            ;;
        5.7.1)
            FNCM_BRANCH=v5.7.0.1
            ;;
        5.7.2)
            FNCM_BRANCH=v5.7.0.2
            ;;
        5.7.3)
            FNCM_BRANCH=v5.7.0.3
            ;;
        5.7.4)
            FNCM_BRANCH=v5.7.0.4
            ;;
        5.7.5)
            FNCM_BRANCH=v5.7.0.5
            ;;
        *)
            echo "Unknown Version ${FNCM_CASE_VERSION}"
            exit 99
            ;;
    esac
    if [ ! -z "${FNCM_CASE_VERSION}" ] && [ ! -z "${FNCM_BRANCH}" ]; then
        echo "git clone -b ${FNCM_BRANCH} https://github.com/ibm-ecm/ibm-fncm-containers.git"
        git -c advice.detachedHead=false clone -b ${FNCM_BRANCH} https://github.com/ibm-ecm/ibm-fncm-containers.git 
        echo "wget https://github.com/IBM/cloud-pak/raw/refs/heads/master/repo/case/ibm-cp-fncm-case/${FNCM_CASE_VERSION}/ibm-cp-fncm-case-${FNCM_CASE_VERSION}.tgz"
        wget https://github.com/IBM/cloud-pak/raw/refs/heads/master/repo/case/ibm-cp-fncm-case/${FNCM_CASE_VERSION}/ibm-cp-fncm-case-${FNCM_CASE_VERSION}.tgz 2> /dev/null
        tar xf ibm-cp-fncm-case-${FNCM_CASE_VERSION}.tgz
        rm -fR ibm-cp-fncm-case-${FNCM_CASE_VERSION}.tgz
        echo "Case packages installed - ${TOOLS_PATH}"
        echo ""
        echo ""
    fi
    rm -fR ibm-fncm-containers/.git
}

FNCM_CASE_VERSION=${1}
if [ -z "${FNCM_CASE_VERSION}" ]; then
    echo "Supported case versions: 5.6.X and 5.7.X"
    read -e -p "What case version of ibm-fncm-containers is this for? " -i "5.7.5" FNCM_CASE_VERSION

fi
fncmInstallCaseTools /opt/ibm/fncm-case/${FNCM_CASE_VERSION}
