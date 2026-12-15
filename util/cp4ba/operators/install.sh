#!/bin/bash
############################################################
#Author           : Kyle Dawson
#Author email     : Kyle.Dawson@us.ibm.com
#Original Date    : 2024-12-03
############################################################
DIR="$( cd "$( dirname "$0" )" && pwd )"

CP4BA_CASE_VERSION=${1}
if [ -z "${CP4BA_CASE_VERSION}" ]; then
    read -e -p "What version of cp4ba is this for?(24.0.X, 24.1.X, 25.0.X or 26.0.X ) " -i "26.0.2" CP4BA_CASE_VERSION
fi
CP4BA_AUTO_NAMESPACE=${2}
if [ -z "${CP4BA_AUTO_NAMESPACE}" ]; then
    read -e -p "What namespace do you want to deploy to? " -i "cp4ba-dev1" CP4BA_AUTO_NAMESPACE
fi
CP4BA_AIR_GAP=${3}
if [ -z "${CP4BA_AIR_GAP}" ]; then
    read -e -p "Airgap Mode (Yes/No):  " -i "No"  CP4BA_AIR_GAP
fi
CP4BA_DEPLOYMENT_TYPE=${4}
if [ -z "${CP4BA_DEPLOYMENT_TYPE}" ]; then
    read -e -p "Deployment Type (production/starter):  " -i "production"  CP4BA_DEPLOYMENT_TYPE
fi
CP4BA_DEPLOYMENT_TYPE=$(echo "${CP4BA_DEPLOYMENT_TYPE}" | tr '[:upper:]' '[:lower:]' )
CLUSTER_USER=${5}
if [ "${CLUSTER_USER}" == "Default" ]; then
    CLUSTER_USER=""
fi

applyNameSpaceLabels()
{
  local NAMESPACE_NAME=${CP4BA_AUTO_NAMESPACE}
  local NAMESPACE_DESCRIPTION="cp4ba"
  local PROJECT_NAME="telko"
  local TELKO_VERSION="v1.7"
  local CURRENT_DATE_TIME=`date +"%Y-%m-%d"`
  oc annotate namespace ${NAMESPACE_NAME} openshift.io/display-name="${NAMESPACE_DESCRIPTION}" --overwrite > /dev/null 2>&1
  oc annotate namespace ${NAMESPACE_NAME} openshift.io/requester="${PROJECT_NAME}" --overwrite > /dev/null 2>&1
  oc annotate namespace ${NAMESPACE_NAME} openshift.io/description="This project was built with ${PROJECT_NAME} ${TELKO_VERSION}" --overwrite > /dev/null 2>&1
  oc label namespace ${NAMESPACE_NAME} openshift.ibm/builtBy=${PROJECT_NAME} --overwrite > /dev/null 2>&1
  oc label namespace ${NAMESPACE_NAME} ${PROJECT_NAME}.ibm/deployDate=${CURRENT_DATE_TIME} --overwrite > /dev/null 2>&1
  oc label namespace ${NAMESPACE_NAME} ${PROJECT_NAME}.ibm/buildVersion=${TELKO_VERSION} --overwrite > /dev/null 2>&1
}

cp4baInstallOperators()
{
    CASE_TOOL_BASE=/opt/ibm/cp4ba-case/${CP4BA_CASE_VERSION}/cert-kubernetes/scripts/cpfs/installer_scripts/cp3pt0-deployment
    CERT_KUBERNETES_BASE=/opt/ibm/cp4ba-case/${CP4BA_CASE_VERSION}/cert-kubernetes
    if [ ! -d "${CASE_TOOL_BASE}" ]; then
        ${DIR}/../case/install.sh ${CP4BA_CASE_VERSION}
    fi
    export PATH=${PATH}:${CASE_TOOL_BASE}/../../yq/amd64/yq 
    export CP4BA_AUTO_PLATFORM="OCP"
    export CP4BA_AUTO_DEPLOYMENT_TYPE=${CP4BA_DEPLOYMENT_TYPE}
    export CP4BA_AUTO_NAMESPACE=${CP4BA_AUTO_NAMESPACE}
    export CP4BA_AUTO_ACCEPT_LICENSE="Yes"
    # export CP4BA_AUTO_ALL_NAMESPACES=
    export CP4BA_AUTO_CLUSTER_USER=${CLUSTER_USER}
    export CP4BA_AUTO_SEPARATE_OPERATOR="No"
    export CP4BA_AUTO_PRIVATE_CATALOG="Yes"

    #Online/Airgap Mode
    ############
    case ${CP4BA_AIR_GAP} in
         yes|y|YES|Y|Yes)
                #Bug in Case 24.0.0
                export CP4BA_AUTO_AIGRAP_MODE="Yes"
                export CP4BA_AUTO_AIRGAP_MODE="Yes"
                #Need to update install script to suppress airgap question, we will know is Airgap
                cp ${CERT_KUBERNETES_BASE}/scripts/cp4a-clusteradmin-setup.sh ${CERT_KUBERNETES_BASE}/scripts/cp4a-clusteradmin-setup.sh.bkp
                find  ${CERT_KUBERNETES_BASE}/scripts/cp4a-clusteradmin-setup.sh -type f | xargs sed -i'' 's/        display_airgap_prerequisites/        echo "TELKO ----- Suppress Airgap Banner"/g'
                export CP4BA_AUTO_PUSH_IMAGE_LOCAL_REGISTRY="No"
                unset CP4BA_AUTO_ENTITLEMENT_KEY
                echo "Running in Airgap Mode"
                ;;
         *)
                #Bug in Case 24.0.0
                export CP4BA_AUTO_AIGRAP_MODE="No"
                export CP4BA_AUTO_AIRGAP_MODE="No"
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
                export CP4BA_AUTO_ENTITLEMENT_KEY=${IBM_ENTITLEMENT_KEY}
                echo "Running in Online Mode"
                ;;
    esac
    export CP4BA_AUTO_FIPS_CHECK="No"
    case ${CP4BA_CASE_VERSION} in
        24.0.0|24.0.1|24.0.2|24.0.3|24.0.4|24.0.5|24.0.6|24.0.7|24.1.0|24.1.1|24.1.2|24.1.4|24.1.5|25.0.0|25.0.1|25.0.2|25.0.3|25.0.4|25.0.5|26.0.1|26.0.2|26.0.3|26.0.4)
            FOUND_PODMAN_COMMAND=`which podman | grep -c "podman"`
            if [ ${FOUND_PODMAN_COMMAND} == 0 ] ;then
                echo "Missing podman command, installing now."
                yum -y install podman > installingPodman.log
            fi
            ${CERT_KUBERNETES_BASE}/scripts/cp4a-clusteradmin-setup.sh
            mv ${CERT_KUBERNETES_BASE}/scripts/cp4a-clusteradmin-setup.sh.bkp ${CERT_KUBERNETES_BASE}/scripts/cp4a-clusteradmin-setup.sh >/dev/null 2>&1

            ;;
        *)
            echo "Unknown/Unsupported Version ${CP4BA_CASE_VERSION}"
            exit 1
            ;;
    esac  
}

cp4baInstallOperators
applyNameSpaceLabels 
