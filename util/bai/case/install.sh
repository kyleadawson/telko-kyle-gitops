#!/bin/bash
############################################################
#Author           : Kyle Dawson
#Author email     : Kyle.Dawson@us.ibm.com
#Original Date    : 2025-08-13
############################################################
baiInstallCaseTools()
{
    # CASE_REPO_PATH https://www.ibm.com/support/pages/node/7123944
    if [ ! -z ${1} ]; then
        local TOOLS_PATH=${1}
    else
        echo "Invalid Tools Path = ${TOOLS_PATH}"
    fi
    rm -fR ${TOOLS_PATH}
    mkdir -p ${TOOLS_PATH}
    cd ${TOOLS_PATH}

    echo "Downloading cert-kubernets-bai"
    case ${BAI_CASE_VERSION} in
        24.0.0)
            echo "git clone -b 24.0.0 https://github.com/icp4a/cert-kubernetes-bai.git"
            git clone -b 24.0.0  https://github.com/icp4a/cert-kubernetes-bai.git 
            echo ""
            echo "Installed to :  /opt/ibm/bai-case/${BAI_CASE_VERSION}"           
            ;;
        24.0.1)
            echo "git clone -b 24.0.0-IF001 https://github.com/icp4a/cert-kubernetes-bai.git" 
            git clone -b 24.0.0-IF001 https://github.com/icp4a/cert-kubernetes-bai.git
            echo ""
            echo "Installed to :  /opt/ibm/bai-case/${BAI_CASE_VERSION}"   
            ;;
        25.0.0)
            echo "git clone -b 25.0.0 https://github.com/icp4a/cert-kubernetes-bai.git" 
            git clone -b 25.0.0 https://github.com/icp4a/cert-kubernetes-bai.git
            echo ""
            echo "Installed to :  /opt/ibm/bai-case/${BAI_CASE_VERSION}"   
            ;;
        *)
            echo "Unknown Version ${BAI_CASE_VERSION}"
            ;;
    esac  
}

BAI_CASE_VERSION=${1}
if [ -z "${BAI_CASE_VERSION}" ]; then
    echo "Supported case versions: 24.0.0, 24.0.1 adn 25.0.0"
    read -e -p "What version of bai is this for? " -i "25.0.0" BAI_CASE_VERSION
fi
baiInstallCaseTools /opt/ibm/bai-case/${BAI_CASE_VERSION}
