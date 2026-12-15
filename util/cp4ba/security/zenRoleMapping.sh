############################################################
#Author           : Kyle Dawson
#Author email     : Kyle.Dawson@us.ibm.com
#Original Date    : 2025-05-07
############################################################
DIR="$( cd "$( dirname "$0" )" && pwd )"
source ${DIR}/functions.sh
NAMESPACE=${1}
if [[ -z "${NAMESPACE}" ]]; then   
    getTelkoNamespace
fi

GROUP_MAPPING_FILE=${2}
if [ -z "${GROUP_MAPPING_FILE}" ]; then
    read -e -p "Group Mapping input File: " GROUP_MAPPING_FILE
fi
preReq
source ${GROUP_MAPPING_FILE}
for (( i=1; i <= 50; i++ ))
do
  ZEN_GROUP_NAME="ZEN_${i}_GROUP_NAME"
  ZEN_GROUP_DESCRIPTION="ZEN_${i}_GROUP_DESCRIPTION"
  ZEN_GROUP_ROLE="ZEN_${i}_GROUP_ROLE"
  ZEN_GROUP_LDAP_GROUP="ZEN_${i}_GROUP_LDAP_GROUP"
  if [[ -n ${!ZEN_GROUP_NAME} ]]; then
    ibmZenMapLdapToRoles "${NAMESPACE}" "${!ZEN_GROUP_NAME}" "${!ZEN_GROUP_DESCRIPTION}" "${!ZEN_GROUP_ROLE}" "${!ZEN_GROUP_LDAP_GROUP}"
  fi 
done
echo ""