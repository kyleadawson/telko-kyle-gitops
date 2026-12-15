#Author email     : Kyle.Dawson@us.ibm.com
#Original Date    : 2025-02-26
############################################################
DIR="$( cd "$( dirname "$0" )" && pwd )"
source ${DIR}/../../common.sh
PRIVATE_REGISTRY_PORT=443
MIRROR_CUSTOM_FLAGS="--verbose 0 --continue-on-error"
ODM_CASE_FILTER="ibmcp4baProd,ibmcp4baODMImages,ibmcp4baBASImages,ibmcp4baAAEImages,ibmEdbStandard"
FILENET_CASE_FILTER="ibmcp4baProd,ibmcp4baFNCMImages,ibmcp4baBANImages,ibmcp4baAAEImages,ibmEdbStandard"
BAI_CASE_FILTER="ibmcp4baProd,ibmcp4baBAIImages,ibmEdbStandard"
BAW_CASE_FILTER="ibmcp4baProd,ibmcp4baBAWImages,ibmcp4baFNCMImages,ibmcp4baBANImages,ibmcp4baBASImages,ibmcp4baAAEImages,ibmEdbStandard,ibmcp4baUMSImages"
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
    FOUND_IBM_PAK=`oc ibm-pak --version | grep -c v1`
    if [ ${FOUND_IBM_PAK} -ne "1" ]; then
        echo "Missing ibm-pak, installing now"
       ${DIR}/tools.sh --ibmpak
    fi
    FOUND_IPODMAN=`podman version | grep -c "Client:"`
    if [ ${FOUND_IPODMAN} -ne "1" ]; then
        echo "Missing podman, installing now"
       yum -y install podman
    fi
   #Cleanup all cache from previous runs
   cd ${IBMPAK_HOME}
   rm -fR ${IBMPAK_HOME}/.ibm-pak  2>/dev/null
   rm -fR ${IBMPAK_HOME}/oc-mirror-workspace  2>/dev/null
   rm -fR ${IBMPAK_HOME}/.oc-mirror.log  2>/dev/null
   rm -fr ${CASE_TOOL_BASE}/${CP4BA_CASE_VERSION}/.ibm-pak
   rm -fR /tmp/oc-ibm-pak-case-temp*  2>/dev/null
   rm -fR /tmp/opm-serve-cache-*  2>/dev/null
   rm -fR /tmp/schemaDir*  2>/dev/null
   rm -fR /tmp/target-catalog-*  2>/dev/null
   rm -fR /tmp/extractedCASELauncher*  2>/dev/null
   rm -fR /tmp/index*  2>/dev/null
    
}
getMirrorOptions()
{
    printHeaderMessage "OC Mirror filter options"
    echo "What mirror filter to you want to use?" 
    PS3="${ICON_WAITING_USER_INPUT}"
    select componet in odm fncm baw bai all
    do
        case ${componet} in
        all)
            CASE_FILTER=""
            break
            ;;
        odm)
            CASE_FILTER="--filter ${ODM_CASE_FILTER}"
            break
            ;;
        fncm)
            CASE_FILTER="--filter ${FILENET_CASE_FILTER}"
            break
            ;;
        baw)
            CASE_FILTER="--filter ${BAW_CASE_FILTER}"
            break
            ;;
        bai)
            CASE_FILTER="--filter ${BAI_CASE_FILTER}"
            break
            ;;
        *)
            echo "${RED_TEXT}${ICON_FAIL}${RESET_TEXT} Invalid entry. Please enter 1-5"
            ;;
        esac
    done
}

runAirGapScript()
{
    AIRGAP_MIRROR_PROPS=${CASE_HOME}/cert-kubernetes/scripts/airgap/scripts/configfile/cp4a_airgap_mirroring.property 
    find ${AIRGAP_MIRROR_PROPS} -type f | xargs sed -i'' "s|ENTITLEMENT_KEY.*|ENTITLEMENT_KEY=\"${ENTITLEMENT_KEY}\"|g"
    find ${AIRGAP_MIRROR_PROPS} -type f | xargs sed -i'' "s|PRIVATE_REGISTRY_HOST.*|PRIVATE_REGISTRY_HOST=\"${TARGET_REGISTRY}\"|g"
    find ${AIRGAP_MIRROR_PROPS} -type f | xargs sed -i'' "s|PRIVATE_REGISTRY_PORT.*|PRIVATE_REGISTRY_PORT=\"${PRIVATE_REGISTRY_PORT}\"|g"
    find ${AIRGAP_MIRROR_PROPS} -type f | xargs sed -i'' "s|PRIVATE_REGISTRY_USERNAME.*|PRIVATE_REGISTRY_USERNAME=\"${PRIVATE_REGISTRY_USER}\"|g"
    find ${AIRGAP_MIRROR_PROPS} -type f | xargs sed -i'' "s|PRIVATE_REGISTRY_PASSWORD.*|PRIVATE_REGISTRY_PASSWORD=\"${PRIVATE_REGISTRY_PASSWORD}\"|g"
    find ${AIRGAP_MIRROR_PROPS} -type f | xargs sed -i'' "s|PRIVATE_REGISTRY_IMAGE_STORAGE_PATH.*|PRIVATE_REGISTRY_IMAGE_STORAGE_PATH=\"${ORGANIZATION}\"|g"
    podman logout ${TARGET_REGISTRY}
    podman login --tls-verify=false ${TARGET_REGISTRY} -u ${PRIVATE_REGISTRY_USER} -p ${PRIVATE_REGISTRY_PASSWORD} 

    #Allow for mirror custom flags
    AIRGAP_EXECUTE_MIRROR_SCRIPT=${CASE_HOME}/cert-kubernetes/scripts/airgap/scripts/helperscripts/execute_mirror_commands.sh
    AIRGAP_MIRROR_IMAGES_SCRIPT=${CASE_HOME}/cert-kubernetes/scripts/airgap/scripts/cp4a-airgap-mirroring-images.sh
    cp ${AIRGAP_EXECUTE_MIRROR_SCRIPT} ${AIRGAP_EXECUTE_MIRROR_SCRIPT}-orig
    find ${AIRGAP_EXECUTE_MIRROR_SCRIPT} -type f | xargs sed -i'' "s|--max-per-registry=6 >|--max-per-registry=6 ${MIRROR_CUSTOM_FLAGS} >|g"
    find ${AIRGAP_EXECUTE_MIRROR_SCRIPT} -type f | xargs sed -i'' "s|--max-per-registry=6\"|--max-per-registry=6 ${MIRROR_CUSTOM_FLAGS} \"|g"
    find ${AIRGAP_EXECUTE_MIRROR_SCRIPT} -type f | xargs sed -i'' "s|--max-per-registry=6$|--max-per-registry=6 ${MIRROR_CUSTOM_FLAGS}|g"

    printHeaderMessage "IBM CP4BA Airgap Script"
    echo "${ICON_ROCKETSHIP} Running the following command: ${CASE_HOME}/cert-kubernetes/scripts/airgap/scripts/cp4a-airgap-mirroring-images.sh -c ${AIRGAP_MIRROR_PROPS}"
    ${AIRGAP_MIRROR_IMAGES_SCRIPT} -c ${AIRGAP_MIRROR_PROPS}

    #Restore IBM scripts that allowed for mirror custom flags
    rm -fR ${AIRGAP_EXECUTE_MIRROR_SCRIPT}
    mv ${AIRGAP_EXECUTE_MIRROR_SCRIPT}-orig ${AIRGAP_EXECUTE_MIRROR_SCRIPT}
}

runOCMirrorProcess()
{
    printHeaderMessage "1) Setup ibm-pak tool"
    echo "${ICON_ROCKETSHIP} Running the following command: oc ibm-pak config "
    oc ibm-pak config 

    echo "${ICON_ROCKETSHIP} Running the following command: oc ibm-pak config repo 'IBM Cloud-Pak OCI registry' -r oci:cp.icr.io/cpopen --enable" 
    oc ibm-pak config repo 'IBM Cloud-Pak OCI registry' -r oci:cp.icr.io/cpopen --enable
    
    echo "${ICON_ROCKETSHIP} Running the following command: oc ibm-pak config mirror-tools --enabled oc-mirror"
    oc ibm-pak config mirror-tools --enabled oc-mirror

    echo "${ICON_ROCKETSHIP} Running the following command: oc ibm-pak get -c file://${CASE_HOME}/cert-kubernetes/scripts/airgap/cp4ba-case-to-be-mirrored-${CASE_VERSION}${CASE_IFIX}.txt "
    oc ibm-pak get -c file://${CASE_HOME}/cert-kubernetes/scripts/airgap/cp4ba-case-to-be-mirrored-${CASE_VERSION}${CASE_IFIX}.txt 
   
    printHeaderMessage "2) IBM Public Registry Login"
    echo "${ICON_ROCKETSHIP} Running the following command: \
    podman login cp.icr.io -u cp -p ${ENTITLEMENT_KEY}"
    podman login cp.icr.io -u cp -p ${ENTITLEMENT_KEY}

    printHeaderMessage "3) Private Registry Login"
    podman logout ${TARGET_REGISTRY}
    echo "${ICON_ROCKETSHIP} Running the following command: \
    podman login --tls-verify=false ${TARGET_REGISTRY} -u ${PRIVATE_REGISTRY_USER} -p ${PRIVATE_REGISTRY_PASSWORD}"
    podman login --tls-verify=false ${TARGET_REGISTRY} -u ${PRIVATE_REGISTRY_USER} -p ${PRIVATE_REGISTRY_PASSWORD} 
    echo ""

    printHeaderMessage "4) Get ibm-pak for case" 
    echo "${ICON_ROCKETSHIP} Running the following command: \
    oc ibm-pak get $CASE_NAME --version ${CASE_VERSION}"
    oc ibm-pak get $CASE_NAME --version ${CASE_VERSION}

    printHeaderMessage "5) Generate mirror-manifest"
    echo "${ICON_ROCKETSHIP} Running the following command: \
    oc ibm-pak generate mirror-manifests $CASE_NAME $TARGET_REGISTRY \
    --version ${CASE_VERSION} ${CASE_FILTER}"

    oc ibm-pak generate mirror-manifests $CASE_NAME $TARGET_REGISTRY \
    --version ${CASE_VERSION} ${CASE_FILTER}

    echo ""
    printHeaderMessage "6) Begin mirror process"
    cp -fR ${DIR}/templates/${CP4BA_CASE_VERSION}-image-set-config.yaml ${IBMPAK_HOME}/.ibm-pak/data/publish/latest/image-set-config.yaml
    echo "${ICON_ROCKETSHIP} Running the following command in the background: \
    nohup oc mirror --config ${IBMPAK_HOME}/.ibm-pak/data/publish/latest/image-set-config.yaml  \
    docker://${TARGET_REGISTRY}/${ORGANIZATION} \
    --dest-skip-tls \
    --max-per-registry=6 ${MIRROR_CUSTOM_FLAGS} > ${IBMPAK_HOME}/.ibm-pak/logs/mirror-${CASE_VERSION}.log 2>&1 &"
    
    mkdir -p  ${IBMPAK_HOME}/.ibm-pak/logs
    nohup oc mirror --config ${IBMPAK_HOME}/.ibm-pak/data/publish/latest/image-set-config.yaml  \
    docker://${TARGET_REGISTRY}/${ORGANIZATION} \
    --dest-skip-tls \
    --max-per-registry=6 ${MIRROR_CUSTOM_FLAGS} > ${IBMPAK_HOME}/.ibm-pak/logs/mirror-${CASE_VERSION}.log 2>&1 &
    echo "###################################################"
    echo "To monitor job, you can run ---->    tail -100f ${IBMPAK_HOME}/.ibm-pak/logs/mirror-${CASE_VERSION}.log"
    echo ""
    echo "**** It may take a few mins for the log to start moving, be patient!"
    echo ""
    echo ""

}
printHeaderMessage "Gather User Info"
CP4BA_CASE_VERSION=${1}
if [ -z "${CP4BA_CASE_VERSION}" ]; then
    echo "Select CP4BA version:"
    PS3="${ICON_WAITING_USER_INPUT}"
    select CP4BA_CASE_VERSION in 24.0.0 24.0.1 24.0.2 24.0.3 24.0.4 24.0.5 24.0.6 24.0.7 24.0.8 24.1.0 24.1.1 24.1.4 24.1.5 25.0.0 25.0.1 25.0.2 25.0.3
    do
        case ${CP4BA_CASE_VERSION} in
        24.0.0|24.0.1|24.0.2|24.0.3|24.0.4|24.0.5|24.0.6|24.0.7|24.0.8|24.1.0|24.1.1|24.1.4|24.1.5|25.0.0|25.0.1|25.0.2|25.0.3)          
            break
            ;;
        *)
            echo "${RED_TEXT}${ICON_FAIL}${RESET_TEXT} Invalid entry. Please enter 1-16"
            ;;
        esac
    done
fi
case ${CP4BA_CASE_VERSION} in
        24.0.0)
            CASE_VERSION=24.0.0
            CASE_IFIX=
            ;;
        24.0.1)
            CASE_VERSION=24.0.0
            CASE_IFIX=-IF001
            ;;
        24.0.2)
            CASE_VERSION=24.0.0
            CASE_IFIX=-IF002
            ;;
        24.0.3)
            CASE_VERSION=24.0.0
            CASE_IFIX=-IF003
            ;;
        24.0.4)
            CASE_VERSION=24.0.0
            CASE_IFIX=-IF004
            ;;
        24.0.5)
            CASE_VERSION=24.0.0
            CASE_IFIX=-IF005
            ;;
        24.0.6)
            CASE_VERSION=24.0.0
            CASE_IFIX=-IF006
            ;;
        24.0.7)
            CASE_VERSION=24.0.0
            CASE_IFIX=-IF007
            ;;
        24.0.8)
            CASE_VERSION=24.0.0
            CASE_IFIX=-IF008
            ;;
        24.1.0)
            CASE_VERSION=24.0.1
            CASE_IFIX=
            ;;
        24.1.1)
            CASE_VERSION=24.0.1
            CASE_IFIX=-IF001
            ;;
        # 24.1.2)
        #     CASE_VERSION=24.0.1
        #     #Bug issue - version should be this
        #     #https://github.com/icp4a/cert-kubernetes/blob/24.0.1-IF002/scripts/airgap/cp4ba-case-to-be-mirrored-24.0.1-IF003.txt
        #     CASE_IFIX=-IF003
        #     ;;
        24.1.4)
            CASE_VERSION=24.0.1
            CASE_IFIX=-IF004
            ;;
        24.1.5)
            CASE_VERSION=24.0.1
            CASE_IFIX=-IF005
            ;;
        25.0.0)
            CASE_VERSION=25.0.0
            CASE_IFIX=
            ;;
        25.0.1)
            CASE_VERSION=25.0.0
            CASE_IFIX=-IF001
            ;;
        25.0.2)
            CASE_VERSION=25.0.0
            CASE_IFIX=-IF002
            ;;
        25.0.3)
            CASE_VERSION=25.0.0
            CASE_IFIX=-IF003
            ;;
        # 25.1.0)
        #     CASE_VERSION=25.1.0
        #     CASE_IFIX=
        #     ;;
        *)
            echo "Unknown Version ${CP4BA_CASE_VERSION}"
            exit 99
            ;;
esac 
export CASE_HOME=/opt/ibm/cp4ba-case/${CP4BA_CASE_VERSION}
export CASE_TOOL_BASE=${CASE_HOME}/cert-kubernetes/scripts/airgap/scripts/
export CASE_NAME=ibm-cp-automation
export IBMPAK_HOME=${CASE_HOME}

if [ ! -d "${CASE_HOME}" ]; then
    ${DIR}/../../cp4ba/case/install.sh ${CP4BA_CASE_VERSION}
    chmod -fR 755 ${CASE_HOME}
fi

TARGET_REGISTRY=${2}
if [ -z "${TARGET_REGISTRY}" ]; then
    read -e -p "👉 What is target registry host name : " -i "tel-quay-repo-cp4ba.dev.fyre.ibm.com" TARGET_REGISTRY
fi

ORGANIZATION=${3}
if [ -z "${ORGANIZATION}" ]; then
    read -e -p "👉 What is target registry org name : " -i "ibm-tel" ORGANIZATION
fi

PRIVATE_REGISTRY_USER=${4}
if [ -z "${PRIVATE_REGISTRY_USER}" ]; then
   read -e -p "👉 Enter your Private Registry User Name : " PRIVATE_REGISTRY_USER
fi

PRIVATE_REGISTRY_PASSWORD=${5}
if [ -z "${PRIVATE_REGISTRY_PASSWORD}" ]; then
   read -e -p "👉 Enter your Private Registry Password : " PRIVATE_REGISTRY_PASSWORD
fi

ENTITLEMENT_KEY=${6}
if [ -z "${ENTITLEMENT_KEY}" ]; then
   read -e -p "👉 Enter your IBM Entitlement Key : " ENTITLEMENT_KEY
fi


preReq
rm -fR ${IBMPAK_HOME}/.ibm-pak
echo ""
echo ""
printHeaderMessage "OC Mirror Approach"
PS3="${ICON_WAITING_USER_INPUT}"
select runtype in AirgapScript OCMirror
do

    case ${runtype} in
    AirgapScript)
        case ${CP4BA_CASE_VERSION} in
          24.0.*)
            echo "CP4BA Airgap script does not existing in this version of CP4BA, rerun and pick OCMirror option."
            exit 99
            ;;
          *)
            runAirGapScript
            break
            ;;
        esac
        ;;
    OCMirror)
        getMirrorOptions
        runOCMirrorProcess
        break
        ;;
    *)
        echo "${RED_TEXT}${ICON_FAIL}${RESET_TEXT} Invalid entry. Please enter 1-2"
        ;;
    esac
done