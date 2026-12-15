#!/bin/bash
############################################################
#Author           : Kyle Dawson
#Author email     : Kyle.Dawson@us.ibm.com
#Original Date    : 2025-03-25
############################################################
#https://jfrog.com/help/r/jfrog-installation-setup-documentation/install-artifactory-single-node-with-linux-archive
#https://jfrog.com/download-jfrog-platform/
#https://jfrog.com/help/r/get-started-with-the-jfrog-platform/jfrog-artifactory

#Setup Install 
############################################################
DIR="$( cd "$( dirname "$0" )" && pwd )"
RELEASE="7.104.7"
JFROG_HOME="/opt/jfrog/"
mkdir -p ${JFROG_HOME}
cd ${JFROG_HOME}

DIR="$( cd "$( dirname "$0" )" && pwd )"
if [ "$EUID" -ne 0 ] ; then
    echo "Please run as root!!!!!!"
    echo "Exiting Script!!!!!!!"
    exit 99
fi
IS_RH=`cat /etc/os-release | grep ID | grep -c rhel`
if [ ${IS_RH} != 1 ];then
    echo "Script is only supported on RHEL!!!!!!"
    echo "Exiting Script!!!!!!!"
    exit 99
fi



############################################################
#Install Artifactory as Service
############################################################
installService()
{
    $JFROG_HOME/artifactory/app/bin/installService.sh artifactory artifactory
    systemctl stop artifactory.service
    systemctl start artifactory.service
}

############################################################
#Prereq
############################################################
preReq()
{
    FOUND_JAVA=`which java | grep -c java`
    if [ ${FOUND_JAVA} -ne "1" ]; then
        echo "Missing Java, installing now"
        yum -y install java
    fi
}

############################################################
#Install Artifactory
############################################################
installArtifactory()
{
    echo "Installing Artifactory Repo now"
    curl -g -L -O -J https://releases.jfrog.io/artifactory/artifactory-pro/org/artifactory/pro/jfrog-artifactory-pro/${RELEASE}/jfrog-artifactory-pro-${RELEASE}-linux.tar.gz
    echo "untar packagre ....." 
    echo "tar -xvf jfrog-artifactory-pro-${RELEASE}-linux.tar.gz"
    tar -xvf jfrog-artifactory-pro-${RELEASE}-linux.tar.gz &>/dev/null
    rm -fR jfrog-artifactory-pro-${RELEASE}-linux.tar.gz
    mv artifactory-pro-${RELEASE} artifactory
    cp ${DIR}/templates/artifactory/system.yaml ${JFROG_HOME}/artifactory/var/etc/system.yaml

    #Setup Database
    ############################################################
    su - postgres -c "psql -f ${DIR}/templates/artifactory/postgres.sql"

    #install Service for Artifactory
    ############################################################
    installService
}

############################################################
#Install Postgresql
############################################################
installPostgresql()
{
    echo "Installing PostGresql now !!!!!!!!!!!!"
    # Install the repository RPM:
    dnf install -y https://download.postgresql.org/pub/repos/yum/reporpms/EL-9-x86_64/pgdg-redhat-repo-latest.noarch.rpm

    # Disable the built-in PostgreSQL module:
    dnf -qy module disable postgresql

    # Install PostgreSQL:
    dnf install -y postgresql17-server

    # Optionally initialize the database and enable automatic start:
    /usr/pgsql-17/bin/postgresql-17-setup initdb
    systemctl enable postgresql-17
    systemctl restart postgresql-17
}


case ${1} in
    --uninstall)
        ############################################################
        #Remove everything 
        ############################################################
        echo "Uninstalling now!!!"
        
        ##########################################################
        echo "remove postgtres"
        ###########################################################
        systemctl stop postgresql-17
        dnf remove -y postgresql17-server
        rm -fR /var/lib/pgsql/17
        systemctl disable postgresql-17
        
        ##########################################################
        echo "Remove Artifactory"
        ###########################################################
        systemctl stop artifactory.service
        systemctl disable artifactory.service
        rm -fR ${JFROG_HOME} 2>/dev/null
        exit 0
    ;;
esac


############################################################
#Main logic flow
############################################################
preReq
installPostgresql
installArtifactory


