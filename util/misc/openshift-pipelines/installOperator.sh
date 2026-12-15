#!/bin/bash
############################################################
#Author           : Kyle Dawson
#Author email     : Kyle.Dawson@us.ibm.com
#Original Date    : 2025-07-02
############################################################
#https://docs.redhat.com/en/documentation/red_hat_openshift_pipelines/1.14/html/installing_and_configuring/installing-pipelines#op-installing-pipelines-operator-using-the-cli_installing-pipelines


#Setup Install 
############################################################
DIR="$( cd "$( dirname "$0" )" && pwd )"

############################################################
#Prereq
############################################################
preReq()
{   
    echo "No Prereq"
}

############################################################
#Install OpenShift Pipelines
############################################################
installOpenShiftPipelines()
{
    echo "Installing OpenShift Pipelines"
    find ${DIR}/templates/subscription.yaml -type f | xargs sed -i'' "s|      namespace:.*|      namespace:${NAMESPACE}|g"    
    FOUND_PROJECT=$(oc projects | grep -c "    ${NAMESPACE}$")
    if [ ${FOUND_PROJECT} != 1 ]; then
        oc create ns ${NAMESPACE}
    fi
    oc apply -f ${DIR}/templates/subscription.yaml
    echo ""
    echo ""
}

############################################################
#Main logic flow
############################################################
preReq
NAMESPACE=${1}
if [ -z "${NAMESPACE}" ]; then
     NAMESPACE="openshift-pipelines"
fi
installOpenShiftPipelines


