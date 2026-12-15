#!/bin/bash
############################################################
#Author           : Kyle Dawson
#Author email     : Kyle.Dawson@us.ibm.com
#Original Date    : 2023-09-22
############################################################
#  This will create all passwords entry with single master password
#   Requirements:
#           all passwords for system is the same
############################################################
source ~/.profile  1>/dev/null
RED_TEXT=`tput setaf 1`
GREEN_TEXT=`tput setaf 2`
ORANGE_TEXT=`tput setaf 5`
BLUE_TEXT=`tput setaf 6`
YELLOW_TEXT=`tput setaf 3`
RESET_TEXT=`tput sgr0`

read -e -i "cp4ba-dev1" -p "Please enter the namespace for secrets: " NAME_SPACE
echo "Deleting existing Secrets(If they exist):"
oc delete secret bas-admin-secret -n ${NAME_SPACE}


read -e -i "dev1" -p "Please enter the environment name for secrets: "  ENV_NAME

mkdir -p ~/secrets/cp4ba/${ENV_NAME}
cd ~/secrets/cp4ba/${ENV_NAME}
if [[ -z "${DB_PASSWORD}" ]]; then
    prompt="Enter DB Password:${BLUE_TEXT}"
    while IFS= read -p "$prompt" -r -s -n 1 char
    do
        if [[ $char == $'\0' ]]
        then
            break
        fi
        prompt='*'
        DB_PASSWORD+="$char"
    done
    echo "export DB_PASSWORD=${DB_PASSWORD}" >> ~/.profile
fi
echo ${RESET_TEXT}

echo ${RESET_TEXT}
echo "bas-admin-secret"
echo -n 'db2inst1' > dbUsername
echo -n "${DB_PASSWORD}" > dbPassword

if [[ -z "${IBM_ENTITLEMENT_KEY}" ]]; then
    prompt="Enter IBM Entitlement Key:${BLUE_TEXT}"
    while IFS= read -p "$prompt" -r -s -n 1 char
    do
        if [[ $char == $'\0' ]]
        then
            break
        fi
        prompt='*'
        IBM_ENTITLEMENT_KEY+="$char"
    done
    echo "export IBM_ENTITLEMENT_KEY=${IBM_ENTITLEMENT_KEY} >> ~/.profile"
fi
echo ${RESET_TEXT}
echo "ibm-entitlement-key"
echo -n '{"auths":{"cp.icr.io":{"username":"cp","password":"'${IBM_ENTITLEMENT_KEY}'","email":"kyle.dawson@us.ibm.com"}}}' > entitlement.config.json


echo "Copy secrets to kustomize instanc01 for ${ENV_NAME}"
mkdir -p /opt/ibm/telko/overlays/cp4ba/${ENV_NAME}/secrets/instance01/
cp -fR ~/secrets/cp4ba/${ENV_NAME}/* /opt/ibm/telko/overlays/cp4ba/${ENV_NAME}/secrets/instance01/

