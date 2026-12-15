############################################################
#Author           : Kyle Dawson
#Author email     : Kyle.Dawson@us.ibm.com
#Original Date    : 2025-12-24
############################################################
#https://www.ibm.com/support/pages/using-mustgather-script-collect-deployment-information-and-logs-filenet-content-manager-or-ibm-content-foundation-container-installation
DIR="$( cd "$( dirname "$0" )" && pwd )"
source ${DIR}/functions.sh
source ${DIR}/../../common.sh

FNCM_TICKET_NUMBER="$1"
FNCM_TICKET_NAMESPACE="$2"

printHeaderMessage "Telko FNCM Mustgather - General Info"
echo "Following common steps from IBM Site"
echo "1) Run FNCM MustGather"
echo "2) Upload output to IBM via IBM FTP Site(Optional)"


fncmMustGatherUserInfo
fncmValidateNamespace
fncmCaseInstall
fncmMustGatherSilentInfo
fncmMustGatherExecute
# fncmUploadMustGathertoIBM

printHeaderMessage "Collecting Info" 
echo "ALl your data is stored here            :      ${FNCM_TMP_TICKET_DIRECTORY}"
echo "Complete IBM Must Gather Package        :      toIBM-${FNCM_TICKET_NUMBER}-${RANDOM_NUMBER}.tar.gz"
echo "OCP Client Version Info                 :      ${OC_CLIENT_VERSION}"
echo "Kustomize Version Info                  :      ${KUSTOMIZE_VERSION}"
echo "OCP Server Version Info                 :      ${OC_SERVER_VERSION}"
echo "FNCM Base Version Info                  :      ${FNCM_DEPLOYMENT_BASE_VERSION}"
echo "FNCM Operator Version Info              :      ${FNCM_OPERATOR_VERSION}"

