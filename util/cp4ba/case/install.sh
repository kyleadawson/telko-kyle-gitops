#!/bin/bash
############################################################
#Author           : Kyle Dawson
#Author email     : Kyle.Dawson@us.ibm.com
#Original Date    : 2024-12-03
############################################################
OPENSHIFT_SITE_DOWNLOAD=https://mirror.openshift.com
SUPPORTED_OC_VERSION=4.18
installOCTools()
{
    OCP_RELEASE=${1}
    FOUND_OC_COMMAND=`oc version 2> /dev/null | grep -c "Client Version: ${OCP_RELEASE}"`
    if [ "${FOUND_OC_COMMAND}" == "0"  ] ;then
            yum -y install wget 1> /dev/null 2> /dev/null
            echo "Get OpenShift Tools"
            echo "Missing correct version of oc command line tools - downloading now "
            source /etc/os-release
            case ${VERSION_ID} in
                8.*)
                    TAR_FILE=openshift-client-linux-amd64-rhel8.tar.gz
                    ;;
                *)
                    TAR_FILE=openshift-client-linux.tar.gz
                    ;;
            esac
            wget ${OPENSHIFT_SITE_DOWNLOAD}/pub/openshift-v4/clients/ocp/stable-${OCP_RELEASE}/${TAR_FILE} 1> /dev/null 2> /dev/null
            tar xvf ${TAR_FILE} 1> /dev/null 2> /dev/null
            rm -fR ${TAR_FILE} 1> /dev/null 2> /dev/null
            chmod 755 oc
            chmod 755 kubectl
            mv oc kubectl /usr/local/bin
            echo "PASSED  Installed correct version of oc tools - ${OCP_RELEASE}"
    else
            echo "PASSED Correct version of oc tools found, will not download - ${OCP_RELEASE}"
    fi
}

cp4baInstallCaseTools()
{
    # CASE_REPO_PATH=https://github.com/IBM/cloud-pak/tree/refs/heads/master/repo/case/ibm-cp-automation
    #Mapping Info - https://www.ibm.com/support/pages/node/6576423

    if [ ! -z ${1} ]; then
        local TOOLS_PATH=${1}
    else
        echo "Invalid Tools Path = ${TOOLS_PATH}"
    fi
    rm -fR ${TOOLS_PATH}
    mkdir -p ${TOOLS_PATH}
    cd ${TOOLS_PATH}

    echo "Downloading cert-kubernets"
    case ${CP4BA_CASE_VERSION} in
        24.0.0)
            CERT_BRANCH=24.0.0
            CASE_VERSION=4.6.0       
            ;;
        24.0.1)
            CERT_BRANCH=24.0.0-IF001
            CASE_VERSION=4.6.4  
            ;;
        24.0.2)
            CERT_BRANCH=24.0.0-IF002
            CASE_VERSION=4.6.5  
            ;;            
        24.0.3)
            CERT_BRANCH=24.0.0-IF003
            CASE_VERSION=4.6.6     
            ;;
        24.0.4)
            CERT_BRANCH=24.0.0-IF004
            CASE_VERSION=4.6.9  
            ;;
        24.0.5)
            CERT_BRANCH=24.0.0-IF005
            CASE_VERSION=4.6.11  
            ;;
        24.0.6)
            CERT_BRANCH=24.0.0-IF006
            CASE_VERSION=4.6.16  
            ;;
        24.0.7)
            CERT_BRANCH=24.0.0-IF007
            CASE_VERSION=4.6.18  
            ;;
        24.0.8)
            CERT_BRANCH=24.0.0-IF008
            CASE_VERSION=4.6.20  
            ;;
        24.1.0)
            CERT_BRANCH=24.0.1
            CASE_VERSION=4.9.0 
            ;;
        24.1.1)
            CERT_BRANCH=24.0.1-IF001
            CASE_VERSION=4.10.0  
            ;;
        24.1.2)
            CERT_BRANCH=24.0.1-IF002
            CASE_VERSION=4.11.0 
            ;;
        24.1.4)
            CERT_BRANCH=24.0.1-IF004
            CASE_VERSION=4.12.0 
            ;;
        24.1.5)
            CERT_BRANCH=24.0.1-IF005 
            CASE_VERSION=4.14.0   
            ;;
        25.0.0)
            CERT_BRANCH=25.0.0
            CASE_VERSION=4.12.0  
            ;;
        25.0.1)
            CERT_BRANCH=25.0.0-IF001
            CASE_VERSION=4.14.0    
            ;;                
        25.0.2)
            CERT_BRANCH=25.0.0-IF002
            CASE_VERSION=4.15.0  
            ;;
        25.0.3)
            CERT_BRANCH=25.0.0-IF003
            CASE_VERSION=4.16.0  
            ;;
        25.0.4)
            CERT_BRANCH=25.0.0-IF004
            CASE_VERSION=4.16.0  
            ;;
        25.0.5)
            CERT_BRANCH=25.0.0-IF005
            CASE_VERSION=4.18.1 
            ;;
        # 24.1.0)
        #     CERT_BRANCH=24.0.1
        #     CASE_VERSION=4.9.0
        #     ;  
        # 25.1.1)
        #     CERT_BRANCH=25.0.1-IF001
        #     CASE_VERSION=4.18.0  
        #     ;;
        # 26.0.0)
        #     CERT_BRANCH=26.0.0
        #     CASE_VERSION=4.18.1  
        #     ;;
        26.0.1)
            CERT_BRANCH=26.0.0-IF001
            CASE_VERSION=4.19.2  
            ;;    
        26.0.2)
            CERT_BRANCH=26.0.0-IF002
            CASE_VERSION=4.19.2  
            ;;    
        26.0.3)
            CERT_BRANCH=26.0.0-IF003
            CASE_VERSION=4.19.2  
            ;;
        26.0.4)
            CERT_BRANCH=26.0.0-IF004
            CASE_VERSION=4.19.4 
            ;;    
            *)
            echo "Unknown Version ${CP4BA_CASE_VERSION}"
            ;;
    esac
    if [ ! -z "${CASE_VERSION}" ] && [ ! -z "${CERT_BRANCH}" ]; then
        echo "git clone -b ${CERT_BRANCH} https://github.com/icp4a/cert-kubernetes.git"
        git clone -b ${CERT_BRANCH}  https://github.com/icp4a/cert-kubernetes.git 
        echo ""  
        echo "wget https://github.com/IBM/cloud-pak/raw/master/repo/case/ibm-cp-common-services/${CASE_VERSION}/ibm-cp-common-services-${CASE_VERSION}.tgz"  
        wget https://github.com/IBM/cloud-pak/raw/master/repo/case/ibm-cp-common-services/${CASE_VERSION}/ibm-cp-common-services-${CASE_VERSION}.tgz  &> wget-ibm-cp-common-services.log
        tar -xvzf ibm-cp-common-services-$CASE_VERSION.tgz &>> extract-ibm-cp-common-services-$CASE_VERSION.tgz.log
        rm -fR ibm-cp-common-services-$CASE_VERSION.tgz
        chmod -fR 755 /opt/ibm/cp4ba-case/${CP4BA_CASE_VERSION}
        echo ""
        installOCTools "${SUPPORTED_OC_VERSION}"
        echo ""
        echo "Installed to :  /opt/ibm/cp4ba-case/${CP4BA_CASE_VERSION}"
    fi   
}

CP4BA_CASE_VERSION=${1}
if [ -z "${CP4BA_CASE_VERSION}" ]; then
    echo "Supported case versions: 24.0.X, 24.1.X, 25.0.X or 26.0.X"
    read -e -p "What version of cp4ba is this for? " -i "26.0.2" CP4BA_CASE_VERSION

fi


if [ -z "${CP4BA_CASE_VERSION}" ]; then
    echo "Supported case versions: 25.0.X, 25.0.x-IF00X, 26.0.X or 26.0.x-IF00X"
    read -e -p "What version of cp4ba is this for? " -i "26.0.x-IF002" CP4BA_CASE_VERSION

fi
cp4baInstallCaseTools /opt/ibm/cp4ba-case/${CP4BA_CASE_VERSION}
