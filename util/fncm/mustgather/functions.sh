############################################################
#Author           : Kyle Dawson
#Author email     : Kyle.Dawson@us.ibm.com
#Original Date    : 2025-12-22
############################################################
#https://www.ibm.com/support/pages/using-mustgather-script-collect-deployment-information-and-logs-filenet-content-manager-or-ibm-content-foundation-container-installation
FNCM_MUST_GATHER_FTPS_SERVER_NAME="sftp.ecurep.ibm.com"
FNCM_MUST_GATHER_FTPS_SERVR_BASE_DIR="toibm/other/"
CASE_HOME=/opt/ibm/fncm-case
FNCM_MUST_GATHER_COMPONENTS="cpe;css;cmis;tm;graphql;ban;es;ier;iccsap"
CSS=false
CMIS=false
TM=false
CPE=false
GRAPHQL=false
BAN=false
ES=false
IER=false
ICCSAP=false

fncmCaseInstall()
{
    CONTAINER_SAMPLES_BASE=${CASE_HOME}/${FNCM_OPERATOR_VERSION}/ibm-fncm-containers
    if [ ! -d "${CONTAINER_SAMPLES_BASE}" ]; then
        ${DIR}/../case/install.sh ${FNCM_OPERATOR_VERSION}
    fi
}

fncmValidateNamespace()
{
    RESULT=$(oc get ns ${FNCM_TICKET_NAMESPACE} --no-headers | grep -c Active)
    if [ ${RESULT} != 1 ]; then
        echo "${ICON_RED_X}${RED_TEXT}Invalid namespace - ${FNCM_TICKET_NAMESPACE}${RESET_TEXT}"
        exit 9
    fi
}


fncmMustGatherGetList()
{
        echo "${ICON_WAITING_USER_INPUT}Please select from the follow list of which FNCM componet(s) to ${RED_TEXT}filter${REST_TEXT} with mustgather:"
        echo "${YELLOW_TEXT}User the arrow key to scroll and the space bar to select each filter, then the the enter key when your done${RESET_TEXT}"
        multiselect componentResult ${FNCM_MUST_GATHER_COMPONENTS} "true"
        if [ ${componentResult[0]} ]; then
            OPTIONS="css,"
            CSS=true
        fi 
        if [ ${componentResult[1]} ]; then
            OPTIONS="${OPTIONS}cmis,"
            CMIS=true
        fi 
        if [ ${componentResult[2]} ]; then
            OPTIONS="${OPTIONS}tm,"
            TM=true
        fi
        if [ ${componentResult[2]} ]; then
            OPTIONS="${OPTIONS}cpe,"
            CPE=true
        fi 
        if [ ${componentResult[3]} ]; then
            OPTIONS="${OPTIONS}graphql,"
            GRAPHQL=true
        fi
        if [ ${componentResult[4]} ]; then
            OPTIONS="${OPTIONS}ban,"
            BAN=true
        fi
        if [ ${componentResult[5]} ]; then
            OPTIONS="${OPTIONS}es,"
            ES=true
        fi
        if [ ${componentResult[6]} ]; then
            OPTIONS="${OPTIONS}ier,"
            IER=true
        fi
        if [ ${componentResult[7]} ]; then
            OPTIONS="${OPTIONS}iccsap,"
            ICCSAP=true
        fi
        if [ ${componentResult[21]} ]; then
            OPTIONS="None"
        fi        
        FNCM_MUST_GATHER_COMPONENT=$(echo ${OPTIONS} | sed "s|,$||g")
        if [ -z ${FNCM_MUST_GATHER_COMPONENT} ]; then
            FNCM_MUST_GATHER_COMPONENT="None"
        fi 
        echo "${ICON_INFO}Selected Components = ${FNCM_MUST_GATHER_COMPONENT} "
        
}

fncmMustGatherUserInfo()
{
    printHeaderMessage "Collecting FNCM Mustgather - User Info"
    if [ -z "${FNCM_TICKET_NAMESPACE}" ]; then
        read -p "${ICON_WAITING_USER_INPUT}Please enter fncm namespace for ticket    :  ${RESET_TEXT}" FNCM_TICKET_NAMESPACE
    fi 
    VALID_NAMESPACE=$(oc project ${FNCM_TICKET_NAMESPACE} 2>/dev/null | grep -c "Already on project\|Now using project")
    while [ "${VALID_NAMESPACE}" != "1" ]
    do
        echo "${RED_TEXT}${ICON_FAIL}${RESET_TEXT} Invalid Namespace try again - ${FNCM_TICKET_NAMESPACE}."
        read -p "${ICON_WAITING_USER_INPUT}Please enter cp4ba namespace for ticket    :  ${RESET_TEXT}" FNCM_TICKET_NAMESPACE
        VALID_NAMESPACE=$(oc project ${FNCM_TICKET_NAMESPACE} 2>/dev/null | grep -c "Already on project\|Now using project")

    done
    if [[ "${FNCM_TICKET_NUMBER}" != TS[0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9] ]] || [ -z "${FNCM_TICKET_NUMBER}" ]; then
        while [[ "${FNCM_TICKET_NUMBER}" != TS[0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9] ]] || [ -z "${FNCM_TICKET_NUMBER}" ]
        do
            read -p "${ICON_WAITING_USER_INPUT}Please enter your IBM ticket number (example TS123456789)          :  ${RESET_TEXT}" FNCM_TICKET_NUMBER
        done
    fi
    FNCM_DEPLOYMENT_NAME=$(oc get FNCMCluster -n ${FNCM_TICKET_NAMESPACE} --no-headers |  awk '{print $1}')
    FNCM_DEPLOYMENT_BASE_VERSION=$(oc get FNCMCluster ${FNCM_DEPLOYMENT_NAME} -n  ${FNCM_TICKET_NAMESPACE} -o jsonpath='{.metadata.labels.release}' 2> /dev/null )
    FNCM_OPERATOR_VERSION=$(oc get csv -n ${FNCM_TICKET_NAMESPACE} | grep "IBM FileNet Content Manager" |  awk '{print $6}')
    case ${FNCM_OPERATOR_VERSION} in
       57.0.0)
            FNCM_OPERATOR_VERSION="5.7.0"
            ;;
       57.0.1)
            FNCM_OPERATOR_VERSION="5.7.1"
            ;;
       57.0.2)
            FNCM_OPERATOR_VERSION="5.7.2"
            ;;
        *)
            echo "Unknown Operator version/Unsupported via Telko: ${FNCM_OPERATOR_VERSION}"
            exit 9
            ;;
    esac
   
    RANDOM_NUMBER=$(shuf -i1-1000 -n1)
    FNCM_TMP_TICKET_DIRECTORY=${TEMP_DIR}/mustgather-${FNCM_TICKET_NUMBER}-${RANDOM_NUMBER}
    mkdir -p ${FNCM_TMP_TICKET_DIRECTORY}
    cd ${FNCM_TMP_TICKET_DIRECTORY}
    fncmMustGatherGetList

}
fncmMustGatherSilentInfo()
{
    MUSTGATHER_PROPS=${CONTAINER_SAMPLES_BASE}/scripts/silent_config/silent_install_mustgather.toml
    find ${MUSTGATHER_PROPS} -type f | xargs sed -i'' "s|NAMESPACE.*|NAMESPACE=\"${FNCM_TICKET_NAMESPACE}\"|g"
    find ${MUSTGATHER_PROPS} -type f | xargs sed -i'' "s|CSS =.*|CSS = ${CSS}|g"
    find ${MUSTGATHER_PROPS} -type f | xargs sed -i'' "s|CMIS =.*|CMIS = ${CMIS}|g"
    find ${MUSTGATHER_PROPS} -type f | xargs sed -i'' "s|TM =.*|TM = ${TM}|g"
    find ${MUSTGATHER_PROPS} -type f | xargs sed -i'' "s|CPE =.*|CPE = ${CPE}|g"
    find ${MUSTGATHER_PROPS} -type f | xargs sed -i'' "s|GRAPHQL =.*|GRAPHQL = ${GRAPHQL}|g"
    find ${MUSTGATHER_PROPS} -type f | xargs sed -i'' "s|BAN =.*|BAN = ${BAN}|g"
    find ${MUSTGATHER_PROPS} -type f | xargs sed -i'' "s|ES =.*|ES = ${ES}|g"
    find ${MUSTGATHER_PROPS} -type f | xargs sed -i'' "s|IER =.*|IER = ${IER}|g"
    find ${MUSTGATHER_PROPS} -type f | xargs sed -i'' "s|ICCSAP =.*|ICCSAP = ${ICCSAP}|g"  

}

fncmMustGatherExecute()
{   
    printHeaderMessage "Running FNCM Mustgather"
    cd ${CONTAINER_SAMPLES_BASE}/scripts
    echo "Running command: python3  ${CONTAINER_SAMPLES_BASE}/scripts/mustgather.py --silent"
    python3 mustgather.py --silent
    mv MustGather_*.tar.gz ${FNCM_TMP_TICKET_DIRECTORY}
}

fncmUploadMustGathertoIBM()
{
    tar -czvf ${FNCM_TMP_TICKET_DIRECTORY}/toIBM-${FNCM_TICKET_NUMBER}-${RANDOM_NUMBER}.tar.gz -C ${FNCM_TMP_TICKET_DIRECTORY} . &> /dev/null
    read -p "${ICON_WAITING_USER_INPUT}Would you like to upload data to IBM?(Y|N)     :  ${RESET_TEXT}" UPLOAD_TO_IBM
    case ${UPLOAD_TO_IBM} in
        Y|y|Yes|YES|yes)
            echo ""
            echo "Transfer ID/Password can be created here: ${BLUE_TEXT} https://www.secure.ecurep.ibm.com/transferids/#${RESET_TEXT}"
            echo ""
            read -p "${ICON_WAITING_USER_INPUT}Please enter IBM transfer ID:  ${RESET_TEXT}" IBM_TRANSFER_ID
            #https://www.ibm.com/support/pages/enhanced-customer-data-repository-ecurep-send-data-ftp
            printHeaderMessage "Telko FNCM Mustgather - Upload output to ${FNCM_MUST_GATHER_FTPS_SERVER_NAME} "
            local RANDOM_NUMBER=$(shuf -i1-1000 -n1)
            sftp ${IBM_TRANSFER_ID}@${FNCM_MUST_GATHER_FTPS_SERVER_NAME}:${FNCM_MUST_GATHER_FTPS_SERVR_BASE_DIR} <<EOF
bin
put ${FNCM_TMP_TICKET_DIRECTORY}/toIBM-${FNCM_TICKET_NUMBER}-${RANDOM_NUMBER}.tar.gz 
quit
EOF
            ;;
    esac
    
}
