############################################################
#Author           : Kyle Dawson
#Author email     : Kyle.Dawson@us.ibm.com
#Original Date    : 2025-10-08
############################################################
DIR="$( cd "$( dirname "$0" )" && pwd )"
source ${DIR}/functions.sh

NAMESPACE=${1}
if [ -z "${NAMESPACE}" ]; then
    read -e -p "What namespace do you want to apply mapping? " NAMESPACE
fi

GROUP_MAPPING_FILE=${2}
if [ -z "${GROUP_MAPPING_FILE}" ]; then
    read -e -p "Group Mapping input File: " GROUP_MAPPING_FILE
fi

BAW_ADMIN_USER=${3}
if [ -z "${BAW_ADMIN_USER}" ]; then
    read -e -p "BAW Admin user: " BAW_ADMIN_USER
fi

BAW_ADMIN_PASSWORD=${4}
if [ -z "${BAW_ADMIN_PASSWORD}" ]; then
    read -e -p "BAW Admin password: " BAW_ADMIN_PASSWORD
fi

preReq
source ${GROUP_MAPPING_FILE}
for (( i=1; i <= 50; i++ ))
do
  BAW_ROLE_NAMES="BAW_${i}_ROLE_NAMES"
  BAW_LDAP_GROUP_MEMBER="BAW_${i}_LDAP_GROUP_MEMBER"
  if [[ -n ${!BAW_LDAP_GROUP_MEMBER} ]]; then
    cp4baAddGroupToBAWGroup ${!BAW_LDAP_GROUP_MEMBER} ${!BAW_ROLE_NAMES}  ${BAW_ADMIN_USER} ${BAW_ADMIN_PASSWORD}
  fi 
done
echo ""
