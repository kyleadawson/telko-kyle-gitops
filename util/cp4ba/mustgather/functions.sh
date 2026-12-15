#!/bin/bash
############################################################
#Author           : Kyle Dawson
#Author email     : Kyle.Dawson@us.ibm.com
#Original Date    : 2025-10-13
############################################################
#https://www.ibm.com/support/pages/mustgather-collecting-data-diagnose-issues-ibm-cloud-pak-business-automation
CP4BA_MUST_GATHER_COMPONENTS="systeminfo;operators;application;content;document_processing;foundation;decision;decision_ads;workflow_runtime;workflow_authoring;wfps;wfps_authoring;cpe;css;graphql;cmis;taskmgr;extshare;ban;ier;iccsap;None"
CP4BA_MUST_GATHER_IMAGE=icr.io/cpopen/cp4ba/icp4a-must-gather
CP4BA_MUST_GATHER_FTPS_SERVER_NAME="sftp.ecurep.ibm.com"
CP4BA_MUST_GATHER_FTPS_SERVR_BASE_DIR="toibm/other/"
CPFS_MUST_GATHER_IMAGE=icr.io/cpopen/cpfs/must-gather:latest
CPFS_MUST_GATHER_MODULES=overview,failure,cloudpak

cpfsMustGather()
{
    printHeaderMessage "Collecting CPFS Mustgather - Component (LOG - ${LOG_DIR}/cpfs-mustgather-component.log )"
    CLOUDPAK_NAMESPACES=ibm-licensing,ibm-cert-manager,${CP4BA_TICKET_NAMESPACE}
    echo "${ICON_WAITING} This next command can take ${RED_TEXT}10 min or longer${RESET_TEXT}.  Please be patient and wait for the next part to finish. To monitor progress, you can tail the log above."
    echo "oc adm must-gather --image=$CPFS_MUST_GATHER_IMAGE -- gather -m $CPFS_MUST_GATHER_MODULES -n $CLOUDPAK_NAMESPACES"
    if [ ${MUSTGATHER_DRY_RUN} == "false" ]; then
        start=$(date +%s)
        oc adm must-gather --image=$CPFS_MUST_GATHER_IMAGE -- gather -m $CPFS_MUST_GATHER_MODULES -n $CLOUDPAK_NAMESPACES > ${LOG_DIR}/cpfs-mustgather-component.log
        now=$(date +%s)
        printf "${ICON_TIMER} ${BLUE_TEXT} TIMER ${RESET_TEXT}%d minutes have elapsed\n" $(( (now - start) / 60))
        mv ${CP4BA_TMP_TICKET_DIRECTORY}/must-gather.local*/*-must-gather*/*.gz ${CP4BA_TMP_TICKET_DIRECTORY}
        rm -fR ${CP4BA_TMP_TICKET_DIRECTORY}/must-gather.local*
        find . -type f -name "cloudpak-must-gather-*.tar.gz" -print0 | while IFS= read -r -d $'\0' file; do
            mv "$file" "cpfs-$(basename "$file")"
        done
    fi 
}

cpfsAuthandCRInfo()
{
    printHeaderMessage "Collecting CPFS Auth and Common Services CR info"    
    oc get authentication.operator.ibm.com example-authentication example-authentication -n ${CP4BA_TICKET_NAMESPACE} --output=yaml > ${CP4BA_TMP_TICKET_DIRECTORY}/example-authentication.yaml
    oc get commonservice common-service -n ${CP4BA_TICKET_NAMESPACE} --output=yaml > common-service.yaml
    oc get commonservice im-common-service -n ${CP4BA_TICKET_NAMESPACE} --output=yaml > im-common-service.yaml
}


cp4baMustGatherGetList()
{
        echo "${ICON_WAITING_USER_INPUT}Please select from the follow list of which CP4BA componet(s) to ${RED_TEXT}filter${REST_TEXT} with mustgather:"
        echo "${YELLOW_TEXT}User the arrow key to scroll and the space bar to select each filter, then the the enter key when your done${RESET_TEXT}"
        multiselect componentResult ${CP4BA_MUST_GATHER_COMPONENTS} "true"
        if [ ${componentResult[0]} ]; then
            OPTIONS="systeminfo,"
        fi 
        if [ ${componentResult[1]} ]; then
            OPTIONS="${OPTIONS}operators,"
        fi 
        if [ ${componentResult[2]} ]; then
            OPTIONS="${OPTIONS}application,"
        fi 
        if [ ${componentResult[3]} ]; then
            OPTIONS="${OPTIONS}content,"
        fi
        if [ ${componentResult[4]} ]; then
            OPTIONS="${OPTIONS}document_processing,"
        fi
        if [ ${componentResult[5]} ]; then
            OPTIONS="${OPTIONS}foundation,"
        fi
        if [ ${componentResult[6]} ]; then
            OPTIONS="${OPTIONS}decision,"
        fi
        if [ ${componentResult[7]} ]; then
            OPTIONS="${OPTIONS}decision_ads,"
        fi
        if [ ${componentResult[8]} ]; then
            OPTIONS="${OPTIONS}workflow_runtime,"
        fi
        if [ ${componentResult[9]} ]; then
            OPTIONS="${OPTIONS}workflow_authoring,"
        fi
        if [ ${componentResult[10]} ]; then
            OPTIONS="${OPTIONS}wfps,"
        fi
        if [ ${componentResult[11]} ]; then
            OPTIONS="${OPTIONS}wfps_authoring,"
        fi
        if [ ${componentResult[12]} ]; then
            OPTIONS="${OPTIONS}cpe,"
        fi
        if [ ${componentResult[13]} ]; then
            OPTIONS="${OPTIONS}css,"
        fi
        if [ ${componentResult[14]} ]; then
            OPTIONS="${OPTIONS}graphql,"
        fi
        if [ ${componentResult[15]} ]; then
            OPTIONS="${OPTIONS}cmis,"
        fi
        if [ ${componentResult[16]} ]; then
            OPTIONS="${OPTIONS}taskmgr,"
        fi
        if [ ${componentResult[17]} ]; then
            OPTIONS="${OPTIONS}extshare,"
        fi
        if [ ${componentResult[18]} ]; then
            OPTIONS="${OPTIONS}ban,"
        fi
        if [ ${componentResult[19]} ]; then
            OPTIONS="${OPTIONS}ier,"
        fi
        if [ ${componentResult[20]} ]; then
            OPTIONS="${OPTIONS}iccsap,"
        fi
        if [ ${componentResult[21]} ]; then
            OPTIONS="None"
        fi        
        
        CP4BA_MUST_GATHER_COMPONENT=$(echo ${OPTIONS} | sed "s|,$||g")
        if [ -z ${CP4BA_MUST_GATHER_COMPONENT} ]; then
            CP4BA_MUST_GATHER_COMPONENT="None"
        fi 
        echo "${ICON_INFO}Selected Components = ${CP4BA_MUST_GATHER_COMPONENT} "
        
}

cp4baUploadMustGathertoIBM()
{
    tar -czvf ${CP4BA_TMP_TICKET_DIRECTORY}/toIBM-${CP4BA_TICKET_NUMBER}-${RANDOM_NUMBER}.tar.gz -C ${CP4BA_TMP_TICKET_DIRECTORY} . &> /dev/null
    read -p "${ICON_WAITING_USER_INPUT}Would you like to upload data to IBM?(Y|N)     :  ${RESET_TEXT}" UPLOAD_TO_IBM
    case ${UPLOAD_TO_IBM} in
        Y|y|Yes|YES|yes)
            echo ""
            echo "Transfer ID/Password can be created here: ${BLUE_TEXT} https://www.secure.ecurep.ibm.com/transferids/#${RESET_TEXT}"
            echo ""
            read -p "${ICON_WAITING_USER_INPUT}Please enter IBM transfer ID:  ${RESET_TEXT}" IBM_TRANSFER_ID
            #https://www.ibm.com/support/pages/enhanced-customer-data-repository-ecurep-send-data-ftp
            printHeaderMessage "Telko CP4BA Mustgather - Upload output to ${CP4BA_MUST_GATHER_FTPS_SERVER_NAME} "
            local RANDOM_NUMBER=$(shuf -i1-1000 -n1)
            sftp ${IBM_TRANSFER_ID}@${CP4BA_MUST_GATHER_FTPS_SERVER_NAME}:${CP4BA_MUST_GATHER_FTPS_SERVR_BASE_DIR} <<EOF
bin
put ${CP4BA_TMP_TICKET_DIRECTORY}/toIBM-${CP4BA_TICKET_NUMBER}-${RANDOM_NUMBER}.tar.gz 
quit
EOF
            ;;
    esac
    
}


cp4baMustGatherUserInfo()
{
    printHeaderMessage "Collecting CP4BA Mustgather - User Info"
    if [ -z "${CP4BA_TICKET_NAMESPACE}" ]; then
        read -p "${ICON_WAITING_USER_INPUT}Please enter cp4ba namespace for ticket    :  ${RESET_TEXT}" CP4BA_TICKET_NAMESPACE
    fi 
    VALID_NAMESPACE=$(oc project ${CP4BA_TICKET_NAMESPACE} 2>/dev/null | grep -c "Already on project\|Now using project")
    while [ "${VALID_NAMESPACE}" != "1" ]
    do
        echo "${RED_TEXT}${ICON_FAIL}${RESET_TEXT} Invalid Namespace try again - ${CP4BA_TICKET_NAMESPACE}."
        read -p "${ICON_WAITING_USER_INPUT}Please enter cp4ba namespace for ticket    :  ${RESET_TEXT}" CP4BA_TICKET_NAMESPACE
        VALID_NAMESPACE=$(oc project ${CP4BA_TICKET_NAMESPACE} 2>/dev/null | grep -c "Already on project\|Now using project")

    done
    if [[ "${CP4BA_TICKET_NUMBER}" != TS[0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9] ]] || [ -z "${CP4BA_TICKET_NUMBER}" ]; then
        while [[ "${CP4BA_TICKET_NUMBER}" != TS[0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9] ]] || [ -z "${CP4BA_TICKET_NUMBER}" ]
        do
            read -p "${ICON_WAITING_USER_INPUT}Please enter your IBM ticket number (example TS123456789)          :  ${RESET_TEXT}" CP4BA_TICKET_NUMBER
        done
    fi
    CP4BA_DEPLOYMENT_VERSION=$(oc get icp4acluster ${CP4BA_DEPLOYMENT_NAME} -n  ${CP4BA_TICKET_NAMESPACE} -o jsonpath='{.metadata.labels.release}' 2> /dev/null )
    CP4BA_OPERATOR_VERSION=$(oc get csv -n ${CP4BA_TICKET_NAMESPACE} | grep " IBM Cloud Pak for Business Automation (CP4BA) multi-pattern" | awk '{print $10}')
    case ${CP4BA_OPERATOR_VERSION} in
        24.0.0)
            CP4BA_DEPLOYMENT_VERSION=24.0.0
            ;;
        24.0.1)
            CP4BA_DEPLOYMENT_VERSION=24.0.0-IF001
            ;;
        24.0.2)
            CP4BA_DEPLOYMENT_VERSION=24.0.0-IF002
            ;;
        24.0.3)
            CP4BA_DEPLOYMENT_VERSION=24.0.0-IF003
            ;;
        24.0.4)
            CP4BA_DEPLOYMENT_VERSION=24.0.0-IF004
            ;;
        24.0.5)
            CP4BA_DEPLOYMENT_VERSION=24.0.0-IF005
            ;;
        24.0.6)
            CP4BA_DEPLOYMENT_VERSION=24.0.0-IF006
            ;;
        24.1.0)
            CP4BA_DEPLOYMENT_VERSION=24.0.1
            ;;
        24.1.1)
            CP4BA_DEPLOYMENT_VERSION=24.0.1-IF001
            ;;
        24.1.2)
            CP4BA_DEPLOYMENT_VERSION=24.0.1-IF002
            ;;
        24.1.3)
            CP4BA_DEPLOYMENT_VERSION=24.0.1-IF003
            ;;
        24.1.4)
            CP4BA_DEPLOYMENT_VERSION=24.0.1-IF004
            ;;
        24.1.5)
            CP4BA_DEPLOYMENT_VERSION=24.0.1-IF005
            ;;
        24.1.6)
            CP4BA_DEPLOYMENT_VERSION=24.0.1-IF006
            ;;
        25.0.0)
            CP4BA_DEPLOYMENT_VERSION=25.0.0
            ;;
        25.0.1)
            CP4BA_DEPLOYMENT_VERSION=25.0.0-IF001
            ;;
        *)
            echo "${RED_TEXT}${ICON_FAIL}${RESET_TEXT} Invalid version - ${CP4BA_OPERATOR_VERSION}"
            ;;
    esac
    RANDOM_NUMBER=$(shuf -i1-1000 -n1)
    CP4BA_TMP_TICKET_DIRECTORY=${TEMP_DIR}/mustgather-${CP4BA_TICKET_NUMBER}-${RANDOM_NUMBER}
    mkdir -p ${CP4BA_TMP_TICKET_DIRECTORY}
    cd ${CP4BA_TMP_TICKET_DIRECTORY}

    CP4BA_VERSION_CURRENT=`oc get ICP4ACluster icp4adeploy -n ${CP4BA_TICKET_NAMESPACE} -o jsonpath='{.metadata.labels.release}' 2>/dev/null`
    case ${CP4BA_MUST_GATHER_COMPONENT} in
        systeminfo|operators|application|content|document_processing|foundation|decision|decision_ads|workflow_runtime|workflow_authoring|wfps|wfps_authoring|cpe|css|graphql|cmis|taskmgr|extshare|ban|ier|iccsap|None)
            VALID_SELECTION="true"
            ;;
        *)
            cp4baMustGatherGetList
            ;;
    esac

}
cp4baDeploymentConfig()
{
    printHeaderMessage "Collecting CP4BA Deployment Config"
    echo "oc get icp4acluster -o yaml > ${CP4BA_TMP_TICKET_DIRECTORY}/CP4BAconfig.yaml"
    oc get icp4acluster -o yaml > ${CP4BA_TMP_TICKET_DIRECTORY}/CP4BAconfig.yaml
}

cp4baMustGather()
{
    printHeaderMessage "Collecting CP4BA Mustgather - Component (LOG - ${LOG_DIR}/cp4ba-mustgather-component.log )"
    echo "${ICON_WAITING} This next command can take ${RED_TEXT}10 min or longer${RESET_TEXT}.  Please be patient and wait for the next part to finish. To monitor progress, you can tail the log above."
    if [ "${CP4BA_MUST_GATHER_COMPONENT}" == "None" ] || [ -z "${CP4BA_MUST_GATHER_COMPONENT}" ]; then
        CP4BA_MUST_GATHER_COMPONENT=""
    else
        CP4BA_MUST_GATHER_COMPONENT="-p ${CP4BA_MUST_GATHER_COMPONENT}"
    fi
    echo "oc adm must-gather --image=${CP4BA_MUST_GATHER_IMAGE}:${CP4BA_DEPLOYMENT_VERSION} -- gather -m cp4ba ${CP4BA_MUST_GATHER_COMPONENT} -n ${CP4BA_TICKET_NAMESPACE}"
    if [ ${MUSTGATHER_DRY_RUN} == "false" ]; then
        start=$(date +%s)
        oc adm must-gather --image=${CP4BA_MUST_GATHER_IMAGE}:${CP4BA_DEPLOYMENT_VERSION} -- gather -m cp4ba ${CP4BA_MUST_GATHER_COMPONENT} -n ${CP4BA_TICKET_NAMESPACE}   > ${LOG_DIR}/cp4ba-mustgather-component.log
        now=$(date +%s)
        printf "${ICON_TIMER} ${BLUE_TEXT} TIMER ${RESET_TEXT}%d minutes have elapsed\n" $(( (now - start) / 60))
        mv ${CP4BA_TMP_TICKET_DIRECTORY}/must-gather.local*/*-must-gather*/*.gz ${CP4BA_TMP_TICKET_DIRECTORY}
        rm -fR ${CP4BA_TMP_TICKET_DIRECTORY}/must-gather.local*
        find . -type f -name "cloudpak-must-gather-*.tar.gz" -print0 | while IFS= read -r -d $'\0' file; do
            mv "$file" "cp4ba-$(basename "$file")"
        done
    fi 
}

cp4baFailedPodLogs()
{
    printHeaderMessage "Collecting Failed pod logs"
    CP4BA_FAILED_PODS=$(oc get pods -n ${CP4BA_TICKET_NAMESPACE} --field-selector="status.phase!=Succeeded,status.phase!=Running,status.phase!=Pending" -o custom-columns="POD:metadata.name" | grep -v POD)
    mkdir -p ${CP4BA_TMP_TICKET_DIRECTORY}/failed_pod_logs
    for CP4BA_FAILED_POD in ${CP4BA_FAILED_PODS}
    do    
            echo "$CP4BA_FAILED_POD "
            if [ ${MUSTGATHER_DRY_RUN} == "false" ]; then
                oc logs $CP4BA_FAILED_POD -n ${CP4BA_TICKET_NAMESPACE} >  ${CP4BA_TMP_TICKET_DIRECTORY}/failed_pod_logs/$CP4BA_FAILED_POD.log  2> /dev/null
            fi
    done

    if [ ${MUSTGATHER_DRY_RUN} == "false" ]; then
        tar cvfz  ${CP4BA_TMP_TICKET_DIRECTORY}/failed_pod_logs.tar.gz -C ${CP4BA_TMP_TICKET_DIRECTORY}/failed_pod_logs . &> /dev/null
        rm -fR ${CP4BA_TMP_TICKET_DIRECTORY}/failed_pod_logs
    fi
    
}

cp4baOperatorLogs()
{   
    printHeaderMessage "Collecting operator logs"
    mkdir -p ${CP4BA_TMP_TICKET_DIRECTORY}/operator_logs
    CP4BA_OPERATOR_PODS=$(oc get pod -n ${CP4BA_TICKET_NAMESPACE} | grep operator | awk '{print $1}')
    for CP4BA_OPERATOR_POD in ${CP4BA_OPERATOR_PODS}
    do    
            mkdir -p ${CP4BA_TMP_TICKET_DIRECTORY}/operator_logs/${CP4BA_OPERATOR_POD}
            echo "${CP4BA_OPERATOR_POD}"
            #echo "oc cp ${CP4BA_TICKET_NAMESPACE}/${CP4BA_OPERATOR_POD}:/tmp/ansible-operator/runner/  ${CP4BA_TMP_TICKET_DIRECTORY}/operator_logs/${CP4BA_OPERATOR_POD}"
            if [ ${MUSTGATHER_DRY_RUN} == "false" ]; then
                oc cp ${CP4BA_TICKET_NAMESPACE}/${CP4BA_OPERATOR_POD}:/tmp/ansible-operator/runner/  ${CP4BA_TMP_TICKET_DIRECTORY}/operator_logs/${CP4BA_OPERATOR_POD} &> /dev/null
            fi
    done
    if [ ${MUSTGATHER_DRY_RUN} == "false" ]; then
        cd ${CP4BA_TMP_TICKET_DIRECTORY}/
        tar cvfz ${CP4BA_TMP_TICKET_DIRECTORY}/operator_logs.tar.gz -C operator_logs . &> /dev/null 
        rm -fR ${CP4BA_TMP_TICKET_DIRECTORY}/operator_logs
    fi
}

getBasicInfo()
{
    oc get csv -A  >  csv-all.txt
    oc get pods -A >  pods-all.txt
}