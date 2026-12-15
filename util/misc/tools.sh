#!/bin/bash
############################################################
#Author           : Kyle Dawson
#Author email     : Kyle.Dawson@us.ibm.com
#Original Date    : 2025-06-10
############################################################
#Setup Variables
############################################################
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
helpBanner()
{
            echo "Help Menu for install flags"
            echo "teko Tools"
            echo "###########################################################################################"
            echo "--rhel-tools                         This will install RHEL command line tools(nmon)"
            echo "--ocp-cli                            This will install ocp tools"
            echo "--sealedSecrets                      This will install Sealed Secrets(bitnami-labs)"
            echo "--vaultSecrets                       This will install Vault Secrets(Hashicorps)"
            echo "--kustomize                          This will install Vault Kustomize CLI"
            echo "--ibmpak                             This will install IBM Pak Tool"
            echo "--postgreSQL                         This will install PostgreSQL server locally" 
            echo "--argocd-cli                         This will install argocd cli tool " 
            echo "--argocd                             This will install argocd server to connected OCP cluster"   
            echo "--quay                               This will install quay private container registry"   
            echo ""
}
#Source functions
#############################################
source ${DIR}/../common.sh
source ${DIR}/functions/RHELTools.sh
source ${DIR}/functions/OCPTools.sh
source ${DIR}/functions/sealedSecrets.sh
source ${DIR}/functions/vaultSecrets.sh
source ${DIR}/functions/kustomize.sh
source ${DIR}/functions/IBMPak.sh
source ${DIR}/functions/postgresql.sh
source ${DIR}/functions/installArgoCD.sh
source ${DIR}/functions/installQuayRepo.sh

echo ""
echo ""
if [ $# ==  0 ]; then
    helpBanner
    exit 0
fi
for arg in "$@"; do
    case ${arg} in
        --rhel-tools)
            installRHELtools
            ;;&

        --ocp-cli)
            installOCP
            ;;&

        --sealedSecrets)
            installSealedSecrets
            ;;&

        --vaultSecrets)
            installVaultCLI
            installVaultOperator
            ;;&

        --kustomize)
            installKustomize
            ;;&

        --ibmpak)
            installibmPak
            ;;&
            
        --postgreSQL)
            installPostgresql
            ;;&   

        --openldap)
            installOpenLDAP
            ;;& 

        --argocd-cli)
            installArgcCDcli
            ;;&

        --argocd)
            installARGOCD
            ;;&    
        --quay)
            installQuay ${2} ${3}
            ;;&    

        --help|--?|?|-?|help|-help|--Help|-Help)
            helpBanner
            ;;
    esac
done
