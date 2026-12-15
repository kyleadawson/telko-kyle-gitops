#!/bin/bash
############################################################
#Author           : Kyle Dawson
#Author email     : Kyle.Dawson@us.ibm.com
#Original Date    : 2025-07-01
############################################################
DIR="$( cd "$( dirname "$0" )" && pwd )"
deployTELKOPipelines()
{
            oc delete clusterrolebinding pipeline-clusteradmin-crb-${NAMESPACE} 2>/dev/null 1>/dev/null
            oc create clusterrolebinding pipeline-clusteradmin-crb-${NAMESPACE} --clusterrole=cluster-admin --serviceaccount=${NAMESPACE}:pipeline
            #If you need to use special pull secret to pull pod from private registry
            # oc secrets link pipeline ${IMAGE_PULL_SECRET} -n ${NAMESPACE} --for=pull
            mkdir -p ${DIR}/working
            cp -fR ${DIR}/templates/* ${DIR}/working
            find ${DIR}/working -type f | xargs sed -i'' "s|@NAMESPACE@|${NAMESPACE}|g"
            find ${DIR}/working -type f | xargs sed -i'' "s|name: pipeline-clusteradmin-crb*|name: pipeline-clusteradmin-crb-${NAMESPACE}|g"
            FOUND_PROJECT=$(oc projects | grep -c "    ${NAMESPACE}$")
            if [ ${FOUND_PROJECT} != 1 ]; then
                oc create namespace ${NAMESPACE}
            fi
            case ${OPERATOR_TYPE} in
                cp4ba)
                    oc apply -f ${DIR}/working/cp4ba-delete-operator.yaml
                    oc apply -f ${DIR}/working/cp4ba-deploy-operator.yaml
                    oc apply -f ${DIR}/working/cp4ba-upgrade-operator.yaml
                    oc apply -f ${DIR}/working/cp4ba-redeploy-operator.yaml
                    ;;
                fncm)
                    oc apply -f ${DIR}/working/fncm-delete-operator.yaml
                    oc apply -f ${DIR}/working/fncm-deploy-operator.yaml
                    oc apply -f ${DIR}/working/fncm-redeploy-operator.yaml
                    ;;
                bai)
                    oc apply -f ${DIR}/working/bai-delete-operator.yaml
                    oc apply -f ${DIR}/working/bai-deploy-operator.yaml
                    oc apply -f ${DIR}/working/bai-redeploy-operator.yaml
                    ;;
            esac
}


NAMESPACE=${1}
if [ -z "${NAMESPACE}" ]; then
    read -e -p "What namespace to you want the pipelines to be deployed to? " -i "telko-pipelines" NAMESPACE
fi
OPERATOR_TYPE=${2}
if [ -z "${OPERATOR_TYPE}" ]; then
    read -e -p "What Operator Type do you want the pipelines to be deployed (cp4ba/fncm/bai)? " -i "cp4ba" OPERATOR_TYPE
fi
# IMAGE_PULL_SECRET=${3}
# if [ -z "${IMAGE_PULL_SECRET}" ]; then
#     read -e -p "What is name of secret that contains image pull secret? " -i "telko-pod-pullsecret" IMAGE_PULL_SECRET
# fi
deployTELKOPipelines
