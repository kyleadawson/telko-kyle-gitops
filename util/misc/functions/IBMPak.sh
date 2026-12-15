#!/bin/bash
############################################################
#Author           : Kyle Dawson
#Author email     : Kyle.Dawson@us.ibm.com
#Original Date    : 2025-02-24
############################################################
installibmPak()
{
    echo "Installing IBM Pak -  plus oc mirror"
    echo "###################################################"
    cd /usr/local/bin
    rm -fR oc-ibm_pak
    wget https://github.com/IBM/ibm-pak-plugin/releases/latest/download/oc-ibm_pak-linux-amd64.tar.gz 1>/dev/null 2>/dev/null
    tar xvf oc-ibm_pak-linux-amd64.tar.gz 1>/dev/null 2>/dev/null
    mv oc-ibm_pak-linux-amd64 oc-ibm_pak 1>/dev/null 2>/dev/null
    chmod 755 oc-ibm_pak
    ls -lart /usr/local/bin/oc-ibm_pak
    echo ""
    echo ""

    echo "Installing OC Mirror command"
    echo "###################################################"
    wget  https://mirror.openshift.com/pub/openshift-v4/x86_64/clients/ocp/stable-4.18/oc-mirror.tar.gz 1>/dev/null 2>/dev/null
    tar xvf oc-mirror.tar.gz 1>/dev/null 2>/dev/null 
    chmod 755 oc-mirror
    ls -lart /usr/local/bin/oc-mirror
    echo ""
    echo ""
}    