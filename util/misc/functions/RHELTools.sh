#!/bin/bash
############################################################
#Author           : Kyle Dawson
#Author email     : Kyle.Dawson@us.ibm.com
#Original Date    : 2025-02-25
############################################################
#nmon (Nigel’s performance Monitor) 
installRHELtools()
{
    echo "Installing RHEL Tools"
    echo "###################################################"
    yum install -y https://dl.fedoraproject.org/pub/epel/epel-release-latest-9.noarch.rpm
    yum install -y nmon
    echo ""
    echo ""
}
