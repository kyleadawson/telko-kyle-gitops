#Author email     : Kyle.Dawson@us.ibm.com
#Original Date    : 2026-01-07
############################################################
DIR="$( cd "$( dirname "$0" )" && pwd )"
source ${DIR}/../../common.sh
############################################################
#Prereq
############################################################
preReq()
{
    FOUND_OC=`oc version | grep -c "Client Version"`
    if [ ${FOUND_OC} -ne "1" ]; then
        echo "Missing oc, installing now"
       ${DIR}/tools.sh  --ocp-cli
    fi
}

deletePolicies()
{
    printHeaderMessage "Delete Image Policy Sets" 
    MIRROR_REGISTRY_CP=delete
    ORGANIZATION_CP=me
    MIRROR_REGISTRY_CPOPEN=delete
    ORGANIZATION_CPOPEN=me
    prepareFiles
    oc delete -f ${DIR}/templates//working/imageDigestMirrorSet.yaml
    oc delete -f ${DIR}/templates/working/imageTagMirrorSet.yaml

}
prepareFiles()
{
    rm -fR ${DIR}/templates/working
    mkdir ${DIR}/templates/working
    cp ${DIR}/templates/imageDigestMirrorSet.yaml ${DIR}/templates/working
    cp ${DIR}/templates/imageTagMirrorSet.yaml ${DIR}/templates/working
    find ${DIR}/templates/working -type f | xargs sed -i'' "s|@MIRROR_REGISTRY_CP@|${MIRROR_REGISTRY_CP}|g"
    find ${DIR}/templates/working -type f | xargs sed -i'' "s|@ORGANIZATION_CP@|${ORGANIZATION_CP}|g"
    find ${DIR}/templates/working -type f | xargs sed -i'' "s|@MIRROR_REGISTRY_CPOPEN@|${MIRROR_REGISTRY_CPOPEN}|g"
    find ${DIR}/templates/working -type f | xargs sed -i'' "s|@ORGANIZATION_CPOPEN@|${ORGANIZATION_CPOPEN}|g"
}


applyImageDigestMirrorSet()
{
    printHeaderMessage "Apply Image Digest MirrorSet Policy" 
    echo "Running command ---->  oc apply -f ${DIR}/templates/working/imageDigestMirrorSet.yaml"
    oc apply -f ${DIR}/templates/working/imageDigestMirrorSet.yaml
    echo ""
}

applyImageTagMirrorSet()
{
    printHeaderMessage "Apply Image Tag MirrorSet Policy"
    echo "Running command ---->  oc apply -f ${DIR}/templates/working/imageTagMirrorSet.yaml"
    oc apply -f ${DIR}/templates/working/imageTagMirrorSet.yaml
    echo ""
}
applyInsureRegistryPatch()
{

    case ${PRIVATE_REGISTRY_INSECURE_CP} in
        y|yes|Y|Yes|YES)
            echo "Apply Insure Registry Patch cp - ${MIRROR_REGISTRY_CP}"
            oc patch image.config.openshift.io/cluster \
            --type merge \
            -p '{"spec":{"registrySources":{"insecureRegistries":["'"${MIRROR_REGISTRY_CP}"'"]}}}'
            ;;
    esac
    case ${PRIVATE_REGISTRY_INSECURE_CPOPEN} in
        y|yes|Y|Yes|YES)
            echo "Apply Insure Registry Patch cpopen - ${MIRROR_REGISTRY_CPOPEN}"
             oc patch image.config.openshift.io/cluster \
             --type merge \
             -p '{"spec":{"registrySources":{"insecureRegistries":["'"${MIRROR_REGISTRY_CPOPEN}"'"]}}}'
            ;;
    esac
}

updatePullSecret()
{
    printHeaderMessage "Update Pull Secret"
    echo "Get current pull secret"
    rm -fR pull-secret-prev.json
    oc get secret pull-secret -n openshift-config -o jsonpath='{.data.\.dockerconfigjson}' | base64 -d > pull-secret.json
    cp -fR pull-secret.json pull-secret-prev.json
    oc delete secret pull-secret-prev -n openshift-config 
    oc create secret generic pull-secret-prev -n openshift-config \
        --from-file=.dockerconfigjson=pull-secret-prev.json \
        --type=kubernetes.io/dockerconfigjson

    echo "Add Pull secret creds for cp"
    oc registry login --registry=${MIRROR_REGISTRY_CP}/${ORGANIZATION_CP}/cp \
    --auth-basic=${PRIVATE_REGISTRY_USER_CP}:${PRIVATE_REGISTRY_PASSWORD_CP} \
    --to=pull-secret.json
    echo "Add Pull secret creds for cpopen"
    oc registry login --registry=${MIRROR_REGISTRY_CPOPEN}/${ORGANIZATION_CPOPEN}/cpopen \
    --auth-basic=${PRIVATE_REGISTRY_USER_CPOPEN}:${PRIVATE_REGISTRY_PASSWORD_CPOPEN} \
    --to=pull-secret.json
    echo ""
    echo "Running command ---->  oc set data secret/pull-secret -n openshift-config --from-file=.dockerconfigjson=pull-secret.json"
    oc set data secret/pull-secret -n openshift-config --from-file=.dockerconfigjson=pull-secret.json
}

getUserInput()
{
    MIRROR_REGISTRY_CP=${1}
    if [ -z "${MIRROR_REGISTRY_CP}" ]; then
        printHeaderMessage "For source cp.icr.io/cp"
        read -e -p "👉 What is target registry host name : " -i "tel-quay-repo-cp4ba.dev.fyre.ibm.com" MIRROR_REGISTRY_CP
    fi

    ORGANIZATION_CP=${2}
    if [ -z "${ORGANIZATION_CP}" ]; then
        read -e -p "👉 What is target registry org name : " -i "ibm-tel" ORGANIZATION_CP
    fi

    PRIVATE_REGISTRY_USER_CP=${3}
    if [ -z "${PRIVATE_REGISTRY_USER_CP}" ]; then
    read -e -p "👉 Enter your private registry user name : " PRIVATE_REGISTRY_USER_CP
    fi

    PRIVATE_REGISTRY_PASSWORD_CP=${4}
    if [ -z "${PRIVATE_REGISTRY_PASSWORD_CP}" ]; then
    read -e -p "👉 Enter your private registry password : " PRIVATE_REGISTRY_PASSWORD_CP
    fi
    PRIVATE_REGISTRY_INSECURE_CP=${5}
    if [ -z "${PRIVATE_REGISTRY_INSECURE_CP}" ]; then
    read -e -p "👉 Is private registry insure (yes|no) : " PRIVATE_REGISTRY_INSECURE_CP
    fi

    MIRROR_REGISTRY_CPOPEN=${6}
    if [ -z "${MIRROR_REGISTRY_CPOPEN}" ]; then
        printHeaderMessage "For source cp.icr.io/cpopen"
        read -e -p "👉 What is target registry host name : " -i "tel-quay-repo-cp4ba.dev.fyre.ibm.com" MIRROR_REGISTRY_CPOPEN
    fi

    ORGANIZATION_CPOPEN=${7}
    if [ -z "${ORGANIZATION_CPOPEN}" ]; then
        read -e -p "👉 What is target registry org name : " -i "ibm-tel" ORGANIZATION_CPOPEN
    fi

    PRIVATE_REGISTRY_USER_CPOPEN=${8}
    if [ -z "${PRIVATE_REGISTRY_USER_CPOPEN}" ]; then
    read -e -p "👉 Enter your private registry user name : " PRIVATE_REGISTRY_USER_CPOPEN
    fi

    PRIVATE_REGISTRY_PASSWORD_CPOPEN=${9}
    if [ -z "${PRIVATE_REGISTRY_PASSWORD_CPOPEN}" ]; then
    read -e -p "👉 Enter your private registry password : " PRIVATE_REGISTRY_PASSWORD_CPOPEN
    fi

    PRIVATE_REGISTRY_INSECURE_CPOPEN=${10}
    if [ -z "${PRIVATE_REGISTRY_INSECURE_CPOPEN}" ]; then
    read -e -p "👉 Is private registry insure (yes|no) : " PRIVATE_REGISTRY_INSECURE_CPOPEN
    fi
    echo ""
    echo ""
}

preReq

case ${1} in
         --delete)
            deletePolicies
            exit 0  
            ;;
esac
getUserInput
prepareFiles
printHeaderMessage "CP4BA Image Mirror Policy"
applyImageDigestMirrorSet
applyImageTagMirrorSet
applyInsureRegistryPatch
updatePullSecret





