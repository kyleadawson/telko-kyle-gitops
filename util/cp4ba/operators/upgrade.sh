#!/bin/bash
############################################################
#Author           : Kyle Dawson
#Author email     : Kyle.Dawson@us.ibm.com
#Original Date    : 2025-05-07
############################################################
DIR="$( cd "$( dirname "$0" )" && pwd )"

CP4BA_CASE_VERSION=${1}
if [ -z "${CP4BA_CASE_VERSION}" ]; then
    read -e -p "What version of cp4ba is this for?(24.0.X, 24.1.X , 25.0.X or 26.0.X) " -i "26.0.1" CP4BA_CASE_VERSION
fi
CP4BA_AUTO_NAMESPACE=${2}
if [ -z "${CP4BA_AUTO_NAMESPACE}" ]; then
    read -e -p "What namespace do you want to upgrade? " -i "cp4ba-dev1" CP4BA_AUTO_NAMESPACE
fi
CP4BA_UPGRADE_MODE=${3}
if [ -z "${CP4BA_UPGRADE_MODE}" ]; then
    read -e -p "What upgrade mode to you want to run ( upgradeOperator | upgradeDeploymentStatus  )? " -i "upgradeOperator" CP4BA_UPGRADE_MODE
fi
cp4baUpgradeOperators()
{
    CASE_TOOL_BASE=/opt/ibm/cp4ba-case/${CP4BA_CASE_VERSION}/cert-kubernetes/scripts/cpfs/installer_scripts/cp3pt0-deployment
    CERT_KUBERNETES_BASE=/opt/ibm/cp4ba-case/${CP4BA_CASE_VERSION}/cert-kubernetes
    if [ ! -d "${CASE_TOOL_BASE}" ]; then
        ${DIR}/../case/install.sh ${CP4BA_CASE_VERSION}
    fi
    export PATH=${PATH}:${CASE_TOOL_BASE}/../../yq/amd64/yq 
    case ${CP4BA_CASE_VERSION} in
        24.0.0|24.0.1|24.0.2|24.0.3|24.0.4|24.0.5|24.0.6|24.1.0|24.1.1|24.1.2|25.0.0|25.0.1|25.0.2|25.0.3|25.0.4|25.0.5|25.0.6|26.0.0|26.0.1)
            FOUND_PODMAN_COMMAND=`which podman | grep -c "podman"`
            if [ ${FOUND_PODMAN_COMMAND} == 0 ] ;then
                echo "Missing podman command, installing now."
                yum -y install podman > installingPodman.log
            fi
                case ${CP4BA_UPGRADE_MODE} in
                   upgradeOperator)
                        echo "Running in upgradeOperator mode"
                        ${CERT_KUBERNETES_BASE}/scripts/cp4a-deployment.sh -m upgradeOperator -n ${CP4BA_AUTO_NAMESPACE}
                         case ${CP4BA_CASE_VERSION} in
                            24.1.0|24.1.1|24.1.2)
                                oc patch ICP4ACluster icp4adeploy01 --type=merge -p '{"metadata":{"labels":{"release":"24.0.1"}}}' -n ${CP4BA_AUTO_NAMESPACE}
                                oc patch ICP4ACluster icp4adeploy01 --type=merge -p '{"spec":{"appVersion":"24.0.1"}}' -n ${CP4BA_AUTO_NAMESPACE}
                                ;;
                            |25.0.0)
                                oc patch ICP4ACluster icp4adeploy01 --type=merge -p '{"metadata":{"labels":{"release":"25.0.0"}}}' -n ${CP4BA_AUTO_NAMESPACE}
                                oc patch ICP4ACluster icp4adeploy01 --type=merge -p '{"spec":{"appVersion":"25.0.0"}}' -n ${CP4BA_AUTO_NAMESPACE}
                                ;;
                            *)
                                echo "Manual CR update Mode - ${CP4BA_CASE_VERSION}"
                                echo "###############################################"
                                echo "Please update appVersion/release info in your CR manually if required"
                                ;;
                        esac
                        ;;
                   upgradeDeploymentStatus)
                        echo "Running in upgradeDeploymentStatus mode"
                        ${CERT_KUBERNETES_BASE}/scripts/cp4a-deployment.sh -m upgradeDeploymentStatus -n ${CP4BA_AUTO_NAMESPACE}
                        ;;
                   upgradeDeployment)
                        echo "Running in upgradeDeployment mode"
                        ${CERT_KUBERNETES_BASE}/scripts/cp4a-deployment.sh -m upgradeDeployment -n ${CP4BA_AUTO_NAMESPACE}
                        ;;                    
                    *)
                        echo "Unsupported Mode - ${CP4BA_UPGRADE_MODE}"
                        echo "###############################################"
                        echo "Supported modes = ( upgradeOperator | upgradeDeployment | upgradeDeploymentStatus)"
                        ;;
                esac          
            ;;
        *)
            echo "Unknown/Unsupported Version ${CP4BA_CASE_VERSION}"
            exit 1
            ;;
    esac  
}

cp4baUpgradeOperators /opt/ibm/cp4ba-case/${CP4BA_CASE_VERSION}