#!/bin/bash
############################################################
#Author           : Kyle Dawson
#Author email     : Kyle.Dawson@us.ibm.com
#Original Date    : 2025-06-06
############################################################
#https://github.com/bitnami-labs/sealed-secrets
#https://github.com/bitnami-labs/sealed-secrets/releases

############################################################
#Install Sealed Secrets
############################################################
installSealedSecrets()
{
    KUBESEAL_VERSION='0.34.0'
    echo "Installing Sealed Secrets"
    echo "###################################################"
    kubectl apply -f https://github.com/bitnami-labs/sealed-secrets/releases/download/v${KUBESEAL_VERSION}/controller.yaml

    echo "Installing Sealed Secrets cli"
    echo "###################################################"
    curl -OL "https://github.com/bitnami-labs/sealed-secrets/releases/download/v${KUBESEAL_VERSION}/kubeseal-${KUBESEAL_VERSION}-linux-amd64.tar.gz"
    tar -xvzf kubeseal-${KUBESEAL_VERSION:?}-linux-amd64.tar.gz kubeseal
    install -m 755 kubeseal /usr/local/bin/kubeseal
    echo ""
    echo ""
}


