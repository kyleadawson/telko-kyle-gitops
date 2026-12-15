#!/bin/bash
############################################################
#Author           : Carlos Rueda
#Author email     : carlos.rueda.carrasco@ibm.com
#Original Date    : 2025-10-01
############################################################
#   This will setup air gap CP4BA deployment to communicate with local private registry
#   Creates pull secret with user/password/server info
#   Creates DaemonSet
#   Creates process to define mirror registry info
#
#Red Hat® OpenShift® Service on AWS (ROSA) with hosted control planes (HCP) does not support updates 
#to the global image pull secret on the hosted cluster. If you plan to install IBM Software Hub on ROSA 
#with HCP, you must create an image pull secret on the hosted cluster. The credentials that you add to 
#the image pull secret depend on where you want to pull images from.

# Links used to build script
#https://www.ibm.com/docs/en/software-hub/5.2.x?topic=secret-creating-image-pull-rosa-hcp
#https://gist.github.com/paulczar/d4b98097dd3c8044b20bb59020398242
############################################################

DIR="$( cd "$( dirname "$0" )" && pwd )"
source ${DIR}/../../../../common.sh

#Defaults
########################################################
REGISTRY_SOURCE_1="icr.io/cpopen"
REGISTRY_SOURCE_2="cp.icr.io/cp"
HCP_PULL_SECRET_NAME=pull-secret-hcp
HCP_PULL_SECRET_PROJECT=openshift-config
OC_COMMAND=apply

ocReloadCRIO()
{  
    printHeaderMessage "oc Reload CRIO"
    WORKER_NODES=$(oc get nodes --selector='!node-role.kubernetes.io/master' --no-headers | awk '{print $1}')
    for WORKER in ${WORKER_NODES}
    do
        oc debug node/${WORKER} -- chroot /host systemctl reload crio
    done
}

validationCRIO()
{  
    printHeaderMessage "Validation CRIO"
    WORKER_NODES=$(oc get nodes --selector='!node-role.kubernetes.io/master' --no-headers | awk '{print $1}')
    echo "Validation: config.json"
    echo "#####################################"

    for WORKER in ${WORKER_NODES}
    do
        oc debug node/${WORKER} -- chroot /host cat /var/lib/kubelet/config.json | grep ${PRIVATE_REGISTRY_LOCATION_2}
    done

    echo "Validation: 99-mirrors.conf"
    echo "#####################################"

    for WORKER in ${WORKER_NODES}
    do
        oc debug node/${WORKER} -- chroot /host cat /etc/containers/registries.conf.d/99-mirrors.conf
    done
}

cleanupNodes()
{  
    printHeaderMessage "Clean Node: 99-mirrors.conf"
    WORKER_NODES=$(oc get nodes --selector='!node-role.kubernetes.io/master' --no-headers | awk '{print $1}')
    for WORKER in ${WORKER_NODES}
    do
        oc debug node/${WORKER} -- chroot /host rm -fR  /etc/containers/registries.conf.d/99-mirrors.conf
    done
}
applyPullSecret()
{
    printHeaderMessage "Apply Pull Secret"
    if [ ${OC_COMMAND} == "apply" ]; then
        oc delete secret docker-registry ${HCP_PULL_SECRET_NAME}
        oc create secret docker-registry ${HCP_PULL_SECRET_NAME} \
        --namespace=${HCP_PULL_SECRET_PROJECT} \
        --docker-server=${PRIVATE_REGISTRY_LOCATION_1} \
        --docker-username=${PRIVATE_REGISTRY_PULL_USER} \
        --docker-password=${PRIVATE_REGISTRY_PULL_PASSWORD} \
		--output="jsonpath={.data.\.dockerconfigjson}" | base64 \
		--decode > target1-registry-configjson		
		
        oc create secret docker-registry ${HCP_PULL_SECRET_NAME}_TEMP \
        --namespace=${HCP_PULL_SECRET_PROJECT} \
        --docker-server=${PRIVATE_REGISTRY_LOCATION_2} \
        --docker-username=${PRIVATE_REGISTRY_PULL_USER} \
        --docker-password=${PRIVATE_REGISTRY_PULL_PASSWORD} \
        --dry-run=client \
        --output="jsonpath={.data.\.dockerconfigjson}" | base64 \
        --decode >  target2-registry-configjson

        jq -s '.[0] * .[1]' target1-registry-configjson target2-registry-configjson > dockerconfigjson-merged
        oc set data secret/${HCP_PULL_SECRET_NAME} -n ${HCP_PULL_SECRET_PROJECT} --from-file=.dockerconfigjson=dockerconfigjson-merged
        rm -fR  dockerconfigjson-merged target1-registry-configjson target2-registry-configjson
    else
        oc delete secret  ${HCP_PULL_SECRET_NAME} -n ${HCP_PULL_SECRET_PROJECT}
    fi

}
applyROKSDaemonSet()
{
    printHeaderMessage "Apply ROKS Daemon Set"
    oc -n kube-system delete svc svc-roks-icsp 2>/dev/null
    oc -n kube-system delete ds roks-icsp-ds 2>/dev/null
    
    if [ ${OC_COMMAND} == "apply" ]; then
        oc ${OC_COMMAND} -f  templates/sa-roks-sync.yaml
    fi
    sleep 3

    if [ ${OC_COMMAND} == "apply" ]; then
        oc adm policy add-cluster-role-to-user cluster-admin system:serviceaccount:kube-system:sa-roks-sync
    else
        oc adm policy remove-cluster-role-from-user cluster-admin system:serviceaccount:kube-system:sa-roks-sync
    fi
    
    oc ${OC_COMMAND} -f ${DIR}/templates/roks-icsp-ds.yaml
    oc ${OC_COMMAND} -f ${DIR}/templates/sa-roks-sync.yaml

    if [ ${OC_COMMAND} == "apply" ]; then
        if ! oc api-resources | grep -q machineconfigs; then
            oc ${OC_COMMAND} -f ${DIR}/templates/machineconfigs.yaml
        fi
    fi


}
applyRegistryMirror()
{
    printHeaderMessage "ApplyRegistryMirror"
    rm -fR ${DIR}/working
    mkdir -p ${DIR}/working
    cp -fR ${DIR}/templates/* ${DIR}/working
    find ${DIR}/working -type f | xargs sed -i'' "s|@REGISTRY_SOURCE_1@|${REGISTRY_SOURCE_1}|g"
    find ${DIR}/working -type f | xargs sed -i'' "s|@REGISTRY_SOURCE_2@|${REGISTRY_SOURCE_2}|g"
    find ${DIR}/working -type f | xargs sed -i'' "s|@PRIVATE_REGISTRY_LOCATION_1@|${PRIVATE_REGISTRY_LOCATION_1}|g"
    find ${DIR}/working -type f | xargs sed -i'' "s|@PRIVATE_REGISTRY_LOCATION_2@|${PRIVATE_REGISTRY_LOCATION_2}|g"
    
    if [ ${OC_COMMAND} == "apply" ]; then
        oc ${OC_COMMAND} -f ${DIR}/working/custom-registry-mirror.yaml
        oc adm policy add-scc-to-user privileged -z registry-mirror-sa -n custom-registry-mirror
    fi
    oc ${OC_COMMAND} -f ${DIR}/templates/registry-mirror-sa.yaml
    oc ${OC_COMMAND} -f ${DIR}/working/registry-mirror-reader.yaml
    oc ${OC_COMMAND} -f ${DIR}/working/registry-mirror-reader-binding.yaml
    oc ${OC_COMMAND} -f ${DIR}/working/registry-mirror-config.yaml
    oc ${OC_COMMAND} -f ${DIR}/working/registry-mirror-daemonset.yaml
    
    if [ ${OC_COMMAND} == "delete" ]; then
        oc adm policy remove-scc-from-user privileged -z registry-mirror-sa -n custom-registry-mirror
        oc ${OC_COMMAND} -f ${DIR}/working/custom-registry-mirror.yaml
        cleanupNodes
    fi
}
getUserInfo()
{
    printHeaderMessage "Get User Info"
    PRIVATE_REGISTRY_LOCATION_1=${1}
    if [ -z "${PRIVATE_REGISTRY_LOCATION_1}" ]; then
        read -e -p "What is private registry location for icr.io/cpopen? (repo.acme.com/cpopen) : " PRIVATE_REGISTRY_LOCATION_1
    fi

    PRIVATE_REGISTRY_LOCATION_2=${2}
    if [ -z "${PRIVATE_REGISTRY_LOCATION_2}" ]; then
        read -e -p "What is private registry location for cp.icr.io/cp? (repo.acme.com/cp) : " PRIVATE_REGISTRY_LOCATION_2
    fi

    PRIVATE_REGISTRY_PULL_USER=${3}
    if [ -z "${PRIVATE_REGISTRY_PULL_USER}" ]; then
        read -e -p "What is private registry pull user name?" PRIVATE_REGISTRY_PULL_USER
    fi
    PRIVATE_REGISTRY_PULL_PASSWORD=${4}
    if [ -z "${PRIVATE_REGISTRY_PULL_PASSWORD}" ]; then
        read -e -p "What is private registry pull password?" PRIVATE_REGISTRY_PULL_PASSWORD
    fi
    FLAG=${5}
    if [ -z "${FLAG}" ]; then
        case ${FLAG} in
            --delete)
                OC_COMMAND=delete
                ;;
        esac
    fi
}

#Check for delete option as first arg only
########################################################
if [ "${1}" == "--delete" ]; then
    OC_COMMAND=delete
    PRIVATE_REGISTRY_LOCATION_1=delete
    PRIVATE_REGISTRY_LOCATION_2=delete
else
    getUserInfo $@ 
fi
applyPullSecret
applyROKSDaemonSet
applyRegistryMirror
printHeaderMessage "Waiting for 2 min for changes to be applied"
sleep 120
ocReloadCRIO
if [ ${OC_COMMAND} == "apply" ]; then
    validationCRIO
fi