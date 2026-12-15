#!/bin/bash
############################################################
#Author           : Kyle Dawson
#Author email     : Kyle.Dawson@us.ibm.com
#Original Date    : 2025-05-31
############################################################
#https://argocd-operator.readthedocs.io/en/latest/install/openshift/

#Setup Install 
############################################################
DIR="$( cd "$( dirname "$0" )" && pwd )"
############################################################
############################################################
installArgcCDcli()
{       
        echo "Installing argocd cli tool"
        echo "##########################################"
        # VERSION=$(curl -L -s https://raw.githubusercontent.com/argoproj/argo-cd/stable/VERSION)
        # curl -sSL -o argocd-linux-amd64 https://github.com/argoproj/argo-cd/releases/download/v$VERSION/argocd-linux-amd64
        curl -sSL -o argocd-linux-amd64 https://github.com/argoproj/argo-cd/releases/latest/download/argocd-linux-amd64
        install -m 555 argocd-linux-amd64 /usr/local/bin/argocd
        rm -fR argocd-linux-amd64
        echo "Installed : /usr/local/bin/argocd"
        echo ""
}

############################################################
#Install ArgoCD
############################################################
installARGOCD()
{
    echo "Installing ArgoCD"
    echo "##########################################"
    #Install ArgoCD Operators
    #https://argocd-operator.readthedocs.io/en/latest/install/openshift/
    oc apply -f ${DIR}/templates/argocd/operator.yaml
    sleep 60
    #Create Project
    oc new-project tel-argocd
    oc apply -f ${DIR}/templates/argocd/argocd-basic.yaml
    oc apply -f ${DIR}/templates/argocd/argocd-route.yaml

    echo ""
    echo ""
    sleep 30
    echo "##############################################################################"
    echo "###################     Console access Info      #############################"
    ADMIN_PASSWORD=$(oc get secrets tel-argocd-cluster -o jsonpath='{.data.*}' | base64 -d)
    CONSOLE_URL=$(oc get route tel-argocd-server --no-headers | awk '{print $2}')
    echo "User Name:       admin"
    echo "Password :       ${ADMIN_PASSWORD}"
    echo "URL      :       https://${CONSOLE_URL}"
    echo "##############################################################################"
}

