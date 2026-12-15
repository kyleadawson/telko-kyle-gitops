#!/bin/bash
############################################################
#Author           : Kyle Dawson
#Author email     : Kyle.Dawson@us.ibm.com
#Original Date    : 2025-06-06
############################################################
#https://argocd-operator.readthedocs.io/en/latest/install/openshift/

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
#Install OpenShift Gitops
############################################################
installOpenShiftGitops()
{
    echo "Installing OpenShift Gitops"
    NAMESPACE="openshift-gitops"
    NAMESPACE_OPERATOR="${NAMESPACE}-operator"
    #https://docs.redhat.com/en/documentation/red_hat_openshift_gitops/1.10/html/installing_gitops/installing-openshift-gitops
    oc create ns ${NAMESPACE_OPERATOR}
    oc label namespace ${NAMESPACE_OPERATOR} openshift.io/cluster-monitoring=true
    oc apply -f ${DIR}/templates/gitops-operator-group.yaml
    oc apply -f ${DIR}/templates/openshift-gitops-sub.yaml
    oc apply -f ${DIR}/templates/ClusterRoleBinding.yaml
    echo ""
    echo ""
    RUNNING_PODS=$(oc get pods -n ${NAMESPACE} | grep -c Running)

    while [ "${RUNNING_PODS}" != "8"  ]
    do
        echo "Waiting for all pods to be running"
        sleep 5
        RUNNING_PODS=$(oc get pods -n ${NAMESPACE} | grep -c Running)
    done


    FOUND_SECRET=$(oc get secrets openshift-gitops-cluster -n ${NAMESPACE} --no-headers  | grep -c openshift-gitops-cluster)
    while [ "${FOUND_SECRET}" != "1"  ]
    do
        echo "Waiting for openshift-gitops-cluster secret"
        sleep 5
        FOUND_SECRET=$(oc get secrets openshift-gitops-cluster -n ${NAMESPACE} --no-headers  | grep -c openshift-gitops-cluster)
    done

    FOUND_SERVER=$(oc get route openshift-gitops-server --no-headers -n ${NAMESPACE} | grep -c openshift-gitops-server)

    while [ "${FOUND_SERVER}" != "1"  ]
    do
        echo "Waiting for openshift-gitops-server pod"
        sleep 5
        FOUND_SERVER=$(oc get route openshift-gitops-server --no-headers -n ${NAMESPACE} | grep -c openshift-gitops-server)
    done
    echo "##############################################################################"
    echo "###################     Console access Info      #############################"
    ADMIN_PASSWORD=$(oc get secrets openshift-gitops-cluster -n ${NAMESPACE} -o jsonpath='{.data.*}' | base64 -d)
    CONSOLE_URL=$(oc get route openshift-gitops-server --no-headers  -n ${NAMESPACE}| awk '{print $2}')
    echo "User Name:       admin"
    echo "Password :       ${ADMIN_PASSWORD}"
    echo "URL      :       https://${CONSOLE_URL}"
    echo "##############################################################################"
}


############################################################
#Main logic flow
############################################################
preReq
installOpenShiftGitops


