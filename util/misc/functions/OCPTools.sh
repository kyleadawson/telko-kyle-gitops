#!/bin/bash
############################################################
#Author           : Kyle Dawson
#Author email     : Kyle.Dawson@us.ibm.com
#Original Date    : 2025-02-25
############################################################
installOCP()
{
    echo "Installing OCP CLI tools"
    echo "###################################################"
    cd /usr/local/bin
    rm -fR oc
    rm -fR kubectl
    read -e -p "What OCP version do you want to install? " -i "4.18" OCP_RELEASE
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
    oc version
    echo ""
    echo ""
}

