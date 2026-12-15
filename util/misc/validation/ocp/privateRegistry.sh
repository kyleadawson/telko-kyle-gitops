 #!/bin/bash
############################################################
#Author           : Kyle Dawson
#Author email     : Kyle.Dawson@us.ibm.com
#Original Date    : 2025-09-18
############################################################
DIR="$( cd "$( dirname "$0" )" && pwd )"
SEARCH_LIMIT=100
SEARCH_LIMIT_FILTER="[[:alnum:]]"
source ${DIR}/../../../common.sh

#Define search strings
IBM_CP4BA=icp4a
IBM_LICENSING=ibm-licensing
IBM_CS_INSTALL=ibm-cs-install
IBM_CS_FLINK=ibm-opencontent-flink
IBM_ELASTICSEARCH=opencontent-elasticsearch
CP_AUTOMATION_CATALOG=ibm-cp-automation-catalog
IBM_EVENTS=ibm-events
IBM_CERT_MANAGER=ibm-cert-manager
IBM_IAM=ibm-iam
IBM_ZEN=ibm-zen
IBM_BTS=ibm-bts
IBM_ODM=ibm-odm
IBM_FNCM=ibm-fncm
IBM_BA_INSIGHTS=icp4a-insights-engine
IBM_WORKFLOW=icp4a-workflow
IBM_WORKFLOW_PS=icp4a-workflow-ps
IBM_PFS=icp4a-pfs
IBM_ODLM=odlm
#ibm-cloud-native-postgresql

getPassword()
{
    echo -n "Please enter Private Registry Password ( mypassword ):  ${BLUE_TEXT}"
    while IFS= read -r -s -n1 pass; do
    if [[ -z $pass ]]; then
        echo
        break
    else
        echo -n '*'
        PRIVATE_REGISTRY_PASSWORD+=$pass
    fi
    done
    echo -n ${RESET_TEXT}
}

    echo ${RESET_TEXT}
standardCollectionPodman()
{
    local IMAGE_PATH_NAME=${1}
    # echo "podman search --tls-verify=false --list-tags ${PRIVATE_REGISTRY_HOST}/${PRIVATE_REGISTRY_ORG}${IMAGE_PATH_NAME}-operator --limit 1"
    IMAGE_SEARCH_RESULT=$(podman search --tls-verify=false --list-tags ${PRIVATE_REGISTRY_HOST}/${PRIVATE_REGISTRY_ORG}${IMAGE_PATH_NAME}-operator --limit 1 2>/dev/null |  grep -c ${IMAGE_PATH_NAME})
    if [[ "${IMAGE_SEARCH_RESULT}" == "1" ]]; then
        echo "${GREEN_TEXT}${ICON_CHECK_MARK} Success${RESET_TEXT} - ${PRIVATE_REGISTRY_ORG}${IMAGE_PATH_NAME}-operator"
        if [[ "${LIST_EACH_TAG}" == "true"  ]]; then
            podman search --tls-verify=false --list-tags ${PRIVATE_REGISTRY_HOST}/${PRIVATE_REGISTRY_ORG}${IMAGE_PATH_NAME}-operator --limit ${SEARCH_LIMIT} | grep -v NAME | grep ${SEARCH_LIMIT_FILTER}
            echo ""
        fi
    else
        echo "${RED_TEXT}${ICON_RED_X} Failed${RESET_TEXT}  - ${PRIVATE_REGISTRY_ORG}${IMAGE_PATH_NAME}-operator"  
    fi
    IMAGE_SEARCH_RESULT=$(podman search --tls-verify=false --list-tags ${PRIVATE_REGISTRY_HOST}/${PRIVATE_REGISTRY_ORG}${IMAGE_PATH_NAME}-operator-catalog --limit 1 2>/dev/null |  grep -c ${IMAGE_PATH_NAME})
    if [[ "${IMAGE_SEARCH_RESULT}" == "1" ]]; then
        echo "${GREEN_TEXT}${ICON_CHECK_MARK} Success${RESET_TEXT} - ${PRIVATE_REGISTRY_ORG}${IMAGE_PATH_NAME}-operator-catalog"
        if [[ "${LIST_EACH_TAG}" == "true"  ]]; then
            podman search --tls-verify=false --list-tags ${PRIVATE_REGISTRY_HOST}/${PRIVATE_REGISTRY_ORG}${IMAGE_PATH_NAME}-operator-catalog --limit ${SEARCH_LIMIT} | grep -v NAME | grep ${SEARCH_LIMIT_FILTER}
            echo ""
        fi
    else
        echo "${RED_TEXT}${ICON_RED_X} Failed${RESET_TEXT}  - ${PRIVATE_REGISTRY_ORG}${IMAGE_PATH_NAME}-operator-catalog"  
    fi
    IMAGE_SEARCH_RESULT=$(podman search --tls-verify=false --list-tags ${PRIVATE_REGISTRY_HOST}/${PRIVATE_REGISTRY_ORG}${IMAGE_PATH_NAME}-operator-bundle --limit 1 2>/dev/null |  grep -c ${IMAGE_PATH_NAME})
    if [[ "${IMAGE_SEARCH_RESULT}" == "1" ]]; then
        echo "${GREEN_TEXT}${ICON_CHECK_MARK} Success${RESET_TEXT} - ${PRIVATE_REGISTRY_ORG}${IMAGE_PATH_NAME}-operator-bundle"
        if [[ "${LIST_EACH_TAG}" == "true"  ]]; then
            podman search --tls-verify=false --list-tags ${PRIVATE_REGISTRY_HOST}/${PRIVATE_REGISTRY_ORG}${IMAGE_PATH_NAME}-operator-bundle --limit ${SEARCH_LIMIT} | grep -v NAME | grep ${SEARCH_LIMIT_FILTER}
            echo ""
        fi
    else
        echo "${RED_TEXT}${ICON_RED_X} Failed${RESET_TEXT}  - ${PRIVATE_REGISTRY_ORG}${IMAGE_PATH_NAME}-operator-bundle"  
    fi
    
}
singleEntryPodman()
{
    local IMAGE_PATH_NAME=${1}
    if [[ ! -z "${2}" ]]; then
        local NEW_AS_OF_VERSION="${RED_TEXT}(Only part of ${2} and above)${RESET_TEXT}"
    fi
    #echo "podman search --tls-verify=false --list-tags ${PRIVATE_REGISTRY_HOST}/${PRIVATE_REGISTRY_ORG}${IMAGE_PATH_NAME} --limit 1"
    IMAGE_SEARCH_RESULT=$(podman search --tls-verify=false --list-tags ${PRIVATE_REGISTRY_HOST}/${PRIVATE_REGISTRY_ORG}${IMAGE_PATH_NAME} --limit 1 2>/dev/null |  grep -c ${IMAGE_PATH_NAME})
    if [[ "${IMAGE_SEARCH_RESULT}" == "1" ]]; then
        echo "${GREEN_TEXT}${ICON_CHECK_MARK} Success${RESET_TEXT} - ${PRIVATE_REGISTRY_ORG}${IMAGE_PATH_NAME}"
        if [[ "${LIST_EACH_TAG}" == "true"   ]]; then
            podman search --tls-verify=false --list-tags ${PRIVATE_REGISTRY_HOST}/${PRIVATE_REGISTRY_ORG}${IMAGE_PATH_NAME} --limit ${SEARCH_LIMIT} | grep -v NAME | grep ${SEARCH_LIMIT_FILTER}
            echo ""
        fi
    else
        echo "${RED_TEXT}${ICON_RED_X} Failed${RESET_TEXT}  - ${PRIVATE_REGISTRY_ORG}${IMAGE_PATH_NAME} ${NEW_AS_OF_VERSION}"  
    fi
}

       
# PRIVATE_REGISTRY_TOKEN=O1XB49FOZTVFRLPN7PYNVRAOK1SBTAFBY1KB5DW77JGLYEVQ4J11YFLGC6RZJNSVN0LRNQ84DRNI795N8Q0ONHN8BU9R8N8KFQZMD5UXDHHEM5KFFZZ9S7CM
# CATALOG_LIST=$(curl -k -u ${PRIVATE_REGISTRY_USER}:${PRIVATE_REGISTRY_PASSWORD} "${PRIVATE_REGISTRY_HOST}/v2/_catalog" 2>/dev/null)
# CATALOG_LIST=$(curl -k -X GET -H "Authorization: Bearer ${PRIVATE_REGISTRY_TOKEN}" "${PRIVATE_REGISTRY_HOST}/v2/_catalog" 2>/dev/null)


validateOperators()
{
    echo ""
    echo "${BLUE_TEXT}Validate Core CP4BA Operators"
    echo "###########################################${RESET_TEXT} "

    echo ""
    echo "${ORANGE_TEXT}${IBM_LICENSING}"
    echo "######################${RESET_TEXT}"
    singleEntryPodman "cpopen/${IBM_LICENSING}-catalog"
    singleEntryPodman "cpopen/${IBM_LICENSING}-operator"
    singleEntryPodman "cpopen/${IBM_LICENSING}-operator-bundle"

    echo ""
    echo "${ORANGE_TEXT}${IBM_CERT_MANAGER}"
    echo "######################"
    standardCollectionPodman "cpopen/${IBM_CERT_MANAGER}"

    echo ""
    echo "${ORANGE_TEXT}${IBM_CS_INSTALL}"
    echo "######################${RESET_TEXT}"
    singleEntryPodman "cpopen/${IBM_CS_INSTALL}-catalog"

    echo ""
    echo "${ORANGE_TEXT}${IBM_FNCM}"
    echo "######################"
    singleEntryPodman "cpopen/${IBM_FNCM}-catalog"
    singleEntryPodman "cpopen/${IBM_FNCM}-operator-bundle"

    echo ""
    echo "${ORANGE_TEXT}${IBM_CP4BA}"
    echo "######################"
    singleEntryPodman "cpopen/${IBM_CP4BA}-operator"
    singleEntryPodman "cpopen/${IBM_CP4BA}-operator-bundle"

    echo ""
    echo "${ORANGE_TEXT}${IBM_WORKFLOW_PS}"
    echo "######################"
    singleEntryPodman "cpopen/${IBM_WORKFLOW_PS}-operator"

    echo ""
    echo "${ORANGE_TEXT}${IBM_IAM}"
    echo "######################"
    standardCollectionPodman "cpopen/${IBM_IAM}"

    echo ""
    echo "${ORANGE_TEXT}${IBM_BA_INSIGHTS}"
    echo "######################"
    singleEntryPodman "cpopen/${IBM_BA_INSIGHTS}-operator"
    singleEntryPodman "cpopen/${IBM_BA_INSIGHTS}-operator-bundle"

    echo ""
    echo "${ORANGE_TEXT}${IBM_PFS}"
    echo "######################"
    singleEntryPodman "cpopen/${IBM_PFS}-operator"
    singleEntryPodman "cpopen/${IBM_PFS}-operator-bundle"

    echo ""
    echo "${ORANGE_TEXT}${IBM_WORKFLOW}"
    echo "######################"
    singleEntryPodman "cpopen/${IBM_WORKFLOW}-operator"
    singleEntryPodman "cpopen/${IBM_WORKFLOW}-operator-bundle"

    echo ""
    echo "${ORANGE_TEXT}${IBM_ZEN}"
    echo "######################"
    standardCollectionPodman "cpopen/${IBM_ZEN}"

    echo ""
    echo "${ORANGE_TEXT}${IBM_ODLM}"
    echo "######################"
    singleEntryPodman "cpopen/${IBM_ODLM}"

    # echo ""
    # echo "${ORANGE_TEXT}3) ${IBM_CS_FLINK}"
    # echo "######################${RESET_TEXT}"
    # standardCollectionPodman "cpopen/${IBM_CS_FLINK}"

    # echo ""
    # echo "${ORANGE_TEXT}4) ${IBM_ELASTICSEARCH}"
    # echo "######################${RESET_TEXT}"
    # standardCollectionPodman "cpopen/${IBM_ELASTICSEARCH}"

    # echo ""
    # echo "${ORANGE_TEXT}5) ${CP_AUTOMATION_CATALOG}"
    # echo "######################${RESET_TEXT}"
    # singleEntryPodman "cpopen/${CP_AUTOMATION_CATALOG}"

    # echo ""
    # echo "${ORANGE_TEXT}6) ${IBM_EVENTS}"
    # echo "######################"
    # standardCollectionPodman "cpopen/${IBM_EVENTS}"


    echo ""
    echo "${ORANGE_TEXT}${IBM_BTS}"
    echo "######################"
    standardCollectionPodman "cpopen/${IBM_BTS}"

    echo ""
    echo "${ORANGE_TEXT}${IBM_ODM}"
    echo "######################"
    singleEntryPodman "cpopen/${IBM_ODM}-operator"
    singleEntryPodman "cpopen/${IBM_ODM}-operator-bundle"
    echo ""
    echo ""
    echo ""
    echo ""
}
validateCommonImages()
{
    echo ""
    echo "${BLUE_TEXT}Validate Common Images"
    echo "###########################################${RESET_TEXT} "
    singleEntryPodman "cp/cp4a/common/dba-keytool-initcontainer"
    singleEntryPodman "cp/cp4a/aae/dba-dbcompatibility-initcontainer"
    singleEntryPodman "cp/cp4a/ums/dba-keytool-initcontainer"
    singleEntryPodman "cp/cp4a/aae/dba-umsregistration-initjob"
    singleEntryPodman "cp/cp4a/aae/dba-etcd"
    singleEntryPodman "cp/cp4a/bas/bastudio"
    singleEntryPodman "cp/cp4a/aae/solution-server-helmjob-db"
    singleEntryPodman "cp/cp4a/aae/solution-server"
    singleEntryPodman "cp/cp4a/bai/insights-engine-application-setup"
}

validateODMImages()
{
    echo ""
    echo "${BLUE_TEXT}Validate ODM Images"
    
    echo "###########################################${RESET_TEXT} "
    singleEntryPodman "cp/cp4a/odm/dba-keytool-initcontainer"
    singleEntryPodman "cp/cp4a/odm/dbserver"
    singleEntryPodman "cp/cp4a/odm/odm-decisioncenter"
    singleEntryPodman "cp/cp4a/odm/odm-decisionrunner"
    singleEntryPodman "cp/cp4a/odm/odm-decisionserverconsole"
    singleEntryPodman "cp/cp4a/odm/odm-decisionserverruntime"

}
validateFNCMImages()
{
    echo ""
    echo "${BLUE_TEXT}Validate FNCM Images"
    echo "###########################################${RESET_TEXT} "
    singleEntryPodman "cp/cp4a/fncm/cmis"
    singleEntryPodman "cp/cp4a/fncm/cpe"
    singleEntryPodman "cp/cp4a/fncm/cpe-audit-log" "25.0.0"
    singleEntryPodman "cp/cp4a/fncm/cpe-sso"
    singleEntryPodman "cp/cp4a/fncm/css"
    singleEntryPodman "cp/cp4a/fncm/extshare"
    singleEntryPodman "cp/cp4a/fncm/graphql"
    singleEntryPodman "cp/cp4a/fncm/taskmgr"
    singleEntryPodman "cp/cp4a/ban/navigator"
    singleEntryPodman "cp/cp4a/ban/navigator-sso"
    singleEntryPodman "cp/cp4a/ier/ier"
    singleEntryPodman "cp/cp4a/iccsap/iccsap"

}

validateBAWImages()
{
    echo ""
    echo "${BLUE_TEXT}Validate BAW Images"
    echo "###########################################${RESET_TEXT} "
    singleEntryPodman "cp/cp4a/baw/bui-task-prioritization"
    singleEntryPodman "cp/cp4a/baw/dba-dbcompatibility-initcontainer"
    singleEntryPodman "cp/cp4a/baw/dba-keytool-initcontainer"
    singleEntryPodman "cp/cp4a/baw/dba-keytool-jobcontainer"
    singleEntryPodman "cp/cp4a/baw/dba-umsregistration-initjob"
    singleEntryPodman "cp/cp4a/baw/iaws-ibm-workplace"
    singleEntryPodman "cp/cp4a/baw/iaws-ps-content-integration"
    singleEntryPodman "cp/cp4a/baw/jms"
    singleEntryPodman "cp/cp4a/baw/pfs-bpd-database-init-prod"
    singleEntryPodman "cp/cp4a/baw/pfs-elasticsearch-prod"
    singleEntryPodman "cp/cp4a/baw/pfs-init-prod"
    singleEntryPodman "cp/cp4a/baw/pfs-nginx-prod"
    singleEntryPodman "cp/cp4a/baw/pfs-opensearch-prod"
    singleEntryPodman "cp/cp4a/baw/pfs-prod"
    singleEntryPodman "cp/cp4a/baw/toolkit-installer"
    singleEntryPodman "cp/cp4a/baw/workflow-server"
    singleEntryPodman "cp/cp4a/baw/workflow-server-case-initialization"
    singleEntryPodman "cp/cp4a/baw/workflow-server-dbhandling"
    singleEntryPodman "cp/cp4a/baw/workforce-insights"
}

validateBAIImages()
{
    echo ""
    echo "${BLUE_TEXT}Validate BAI Images"
    echo "###########################################${RESET_TEXT} "
    singleEntryPodman "cp/cp4a/bai/bai-setup"
    singleEntryPodman "cp/cp4a/bai/insights-engine-management"
    singleEntryPodman "cp/cp4a/bai/insights-engine-management-backend"
    singleEntryPodman "cp/cp4a/bai/bai-bpmn"
    singleEntryPodman "cp/cp4a/bai/bai-bawadv"
    singleEntryPodman "cp/cp4a/bai/bai-icm"
    singleEntryPodman "cp/cp4a/bai/bai-flink"
    singleEntryPodman "cp/cp4a/bai/bai-init"
    singleEntryPodman "cp/cp4a/bai/insights-engine-cockpit"
    singleEntryPodman "cp/cp4a/aae/dba-umsregistration-initjob"
    singleEntryPodman "cp/cp4a/aae/solution-server"
    singleEntryPodman "cp/cp4a/aae/solution-server-helmjob-db"

}

getValidationChoice()
{
    PS3="${ICON_WAITING_USER_INPUT}"
    select componet in operators common odm fncm baw bai all exit
    do
        case ${componet} in
        all)
            validateOperators
            validateCommonImages
            validateODMImages
            validateFNCMImages
            validateBAWImages
            validateBAIImages
            break
            ;;
        operators)
            validateOperators
            break
            ;;
        common)
            validateCommonImages
            break
            ;;
        odm)
            validateODMImages
            break
            ;;
        fncm)
            validateFNCMImages
            break
            ;;
        baw)
            validateBAWImages

            break
            ;;
        bai)
            validateBAIImages
            break
            ;;
        exit)
            exit 1
            ;;
        *)
            echo "${RED_TEXT}${ICON_FAIL}${RESET_TEXT} Invalid entry. Please enter 1-8"
            ;;
        esac
    done
}
validateLogin()
{
    LOGIN_RESULT=$(podman login --tls-verify=false -u ${PRIVATE_REGISTRY_USER} -p ${PRIVATE_REGISTRY_PASSWORD}  ${PRIVATE_REGISTRY_HOST})
     case ${LOGIN_RESULT} in
        "Login Succeeded!")
           echo ${LOGIN_RESULT}
            ;;
        *)
            echo ${LOGIN_RESULT}
            exit 99
            ;;
        esac
}
##Get Input
################################################
PRIVATE_REGISTRY_HOST=${1}
if [[ -z "${PRIVATE_REGISTRY_HOST}" ]]; then
        read -e -p "Please enter Private Registry Host URL ( myregistry.acme.com ):  " PRIVATE_REGISTRY_HOST
fi
PRIVATE_REGISTRY_ORG=${2}
if [[ -z "${PRIVATE_REGISTRY_ORG}" ]]; then
        read -e -p "Please enter Private Registry Org ( myOrg ):  "  PRIVATE_REGISTRY_ORG
fi
if [  "${PRIVATE_REGISTRY_ORG}" == "cp" ]; then
        PRIVATE_REGISTRY_ORG=""
else    
        PRIVATE_REGISTRY_ORG="${PRIVATE_REGISTRY_ORG}/"
fi
PRIVATE_REGISTRY_USER=${3}
if [[ -z "${PRIVATE_REGISTRY_USER}" ]]; then
        read -e -p "Please enter Private Registry User ( myrepouser ):  "  PRIVATE_REGISTRY_USER
fi
PRIVATE_REGISTRY_PASSWORD=${4}
if [[ -z "${PRIVATE_REGISTRY_PASSWORD}" ]]; then
        getPassword
fi
LIST_EACH_TAG=${5}
if [[ -z "${LIST_EACH_TAG}" ]]; then
        read -e -p "Do you want to list each tag for images? (y/n):  " LIST_EACH_TAG
fi
case ${LIST_EACH_TAG} in
    y|Y|yes|Yes|YES)
        LIST_EACH_TAG=true
        ;;
    *)
        LIST_EACH_TAG=false
        ;;
esac 
validateLogin
while [ true ]
do
    echo ""
    echo ""
    echo "Select CP4BA componet to verify:"
    getValidationChoice
done
