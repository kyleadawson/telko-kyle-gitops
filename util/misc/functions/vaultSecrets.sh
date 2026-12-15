#!/bin/bash
############################################################
#Author           : Kyle Dawson
#Author email     : Kyle.Dawson@us.ibm.com
#Original Date    : 2025-06-10
############################################################
#https://developer.hashicorp.com/vault/install
#https://developer.hashicorp.com/vault/docs/deploy/kubernetes/vso/examples

############################################################
#Install Vault CLI
############################################################
installVaultCLI()
{
    echo "Installing Vault CLI"
    echo "##########################################################"
    yum install -y yum-utils
    yum-config-manager --add-repo https://rpm.releases.hashicorp.com/RHEL/hashicorp.repo
    yum -y install vault
    echo ""
    echo ""    

}

############################################################
#Install Vault Secreats Operator
############################################################
installVaultOperator()
{
    echo "Installing Vault Secrets Operator"
    echo "##########################################################"
    NAMESPACE="vault-secrets"
    NAMESPACE_OPERATOR="${NAMESPACE}-operator"
    #https://www.redhat.com/en/blog/vault-secrets-operator-now-certified-on-red-hat-openshift
    oc create ns ${NAMESPACE_OPERATOR}
    oc apply -f ${DIR}/functions/templates/hashicorp-vault-secrets/vault-secrets-operator-sub.yaml
    echo ""
    echo ""

}

