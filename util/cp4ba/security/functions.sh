############################################################
#Author           : Kyle Dawson
#Author email     : Kyle.Dawson@us.ibm.com
#Original Date    : 2025-10-08
############################################################
DIR="$( cd "$( dirname "$0" )" && pwd )"
source ${DIR}/../../common.sh

CP4BA_BPM_REST_CONTEXT="/bas/rest/bpm/wle/v1/group"
############################################################
#Prereq
############################################################
preReq()
{
    FOUND_CURL=`which curl | grep -c curl`
    if [ ${FOUND_CURL} -ne "1" ]; then
        echo "Missing curl, installing now"
        yum -y install curl
        FOUND_CURL=`which curl | grep -c curl`
        if [ ${FOUND_CURL} -ne "1" ]; then
            echo "${RED_TEXT}${ICON_FAIL}${RESET_TEXT}Missing curl, unable to install"
            exit 1
        fi
    fi
    if [ ! -f ${GROUP_MAPPING_FILE} ]; then
      echo "${RED_TEXT}${ICON_FAIL}${RESET_TEXT}${GROUP_MAPPING_FILE} file does NOT exists!"
      exit 1
    fi
    VALID_NAMESPACE=$(kubectl get namespace ${NAMESPACE}| grep -c Active)
    if [ ${VALID_NAMESPACE} -le 0 ]; then
      echo "${RED_TEXT}${ICON_FAIL}${RESET_TEXT}Namespace ${NAMESPACE} does NOT exists!"
      exit 1
    fi
}
############################################################
#cp4baAddGroupToBAWGroup
#https://<IngressURL>/bas/rest/bpm/wle/v1/group/tw_admins?action=addMember&group=CP4Administrators&parts=all
#https://www.ibm.com/docs/en/cloud-paks/cp-biz-automation/25.0.0?topic=group-put
############################################################
cp4baAddGroupToBAWGroup()
{
    local CPD_HOST_NAME=$(oc get route -n ${NAMESPACE} cpd -o jsonpath="{.spec.host}" 2>/dev/null)
    local BASE_URL="https://${CPD_HOST_NAME}"    
    local GROUP_MEMBER=${1}
    local ROLE_NAMES=${2}
    local ADMIN_ID=${3}
    local ADMIN_PASSWORD=${4}
    declare -a ROLE_NAMES_ARRAY=()
    if [ "$#" == "4" ]; then
        printHeaderMessage "CP4BA Add new LDAP Group(${GROUP_MEMBER}) to BAW Role(s)" 
        while read -r ROLE_NAME; do
            ROLE_NAMES_ARRAY+=("$ROLE_NAME")
        done < <(echo $ROLE_NAMES | jq '.[]')        
        for ROLE_NAME in "${ROLE_NAMES_ARRAY[@]}"; do
            ROLE_NAME=$(echo $ROLE_NAME | sed s/\"//g)
            local GROUP_UPDATE_RESPONSE=$(curl -u ${ADMIN_ID}:${ADMIN_PASSWORD} -s -k -X PUT --header 'Content-Type: application/json' \
            ${BASE_URL}${CP4BA_BPM_REST_CONTEXT}/${ROLE_NAME}?action=addMember\&group=${GROUP_MEMBER})
            if [[ "${GROUP_UPDATE_RESPONSE}" == *"200"* ]]; then 
                echo "Complete:  Added to ${ROLE_NAME}"
            else
                if [ -z  "${GROUP_UPDATE_RESPONSE}" ]; then 
                    echo "${RED_TEXT}${ICON_FAIL}${RESET_TEXT}Failed to authenticate"
                    echo "${GROUP_UPDATE_RESPONSE}"
                    break
                else
                    echo "${RED_TEXT}${ICON_FAIL}${RESET_TEXT}Failed to add ${GROUP_MEMBER} to ${ROLE_NAME}"
                    echo "Response - ${GROUP_UPDATE_RESPONSE}"
                fi
            fi 
        done
    else 
         echo "Missing correct number of arguments to add group to role"
    fi
}
############################################################
#ibmZenAddRoleToGroup
#https://cloud.ibm.com/apidocs/cloud-pak-data/cloud-pak-data-5.0.0#patchusergroup
############################################################
ibmZenAddRoleToGroup()
{
  local BASE_URL="${1}"
  local BEARER_TOKEN="${2}"
  local GROUP_ID="${3}"
  local ROLE_NAME="${4}"
  local addRoleResponse=$(curl -s -k "${BASE_URL}/usermgmt/v2/groups/${GROUP_ID}" \
    -H 'Accept: application/json' -H 'Content-Type: application/json' -H "Authorization: Bearer ${BEARER_TOKEN}" \
    --request PATCH \
    --data "{\"add_role_identifiers\": [${ROLE_NAME}]}" \
  )

  local SUCCESS_ROLE_ADD=$(echo $addRoleResponse | grep -c 'success')
  local SUCCESS_ROLE_EXIST=$(echo $addRoleResponse | grep -c 'duplicate key value violates unique constraint')
  if [ ${SUCCESS_ROLE_ADD} -lt 1 ] && [ ${SUCCESS_ROLE_EXIST} -lt 1 ]; then
    echo "${RED_TEXT}FAILED:${RESET_TEXT} Adding ${ROLE_NAME} role."
    echo "Response - ${addRoleResponse}"
    return 1
  elif [[ ${SUCCESS_ROLE_ADD} -eq 1 ]]; then
    echo "Complete  Added role ${ROLE_NAME}"
  elif [[ ${SUCCESS_ROLE_EXIST} -eq 1 ]]; then
    echo "Complete  Already existing role ${ROLE_NAME}"
  else
    echo "${RED_TEXT}FAILED:${RESET_TEXT} Adding ${ROLE_NAME} role."
    echo "addRoleResponse=${addRoleResponse}" 
    return 1
  fi
  return 0
}
############################################################
#ibmZenAddRolesToGroupBatch
#Args: BASE_URL BEARER_TOKEN GROUP_ID EXISTING_ROLES(newline list) ROLE...(quoted JSON strings)
#Sends all roles in ONE PATCH. Some roles are only accepted by Zen when
#zen_user_role is in the same request, so if the batch is rejected as invalid
#we retry once with zen_user_role added.
############################################################
ibmZenAddRolesToGroupBatch()
{
  local BASE_URL="${1}"
  local BEARER_TOKEN="${2}"
  local GROUP_ID="${3}"
  local EXISTING_ROLES="${4}"
  shift 4
  local ROLES_CSV=$(IFS=,; echo "$*")
  local RESPONSE
  RESPONSE=$(ibmZenPatchRoles "${BASE_URL}" "${BEARER_TOKEN}" "${GROUP_ID}" "${ROLES_CSV}")
  if echo "${RESPONSE}" | grep -q 'success'; then
    echo "Complete  Added role(s) ${ROLES_CSV}"
    return 0
  fi
  if echo "${RESPONSE}" | grep -q 'invalid role identifiers' \
     && ! echo "${EXISTING_ROLES}" | grep -qx 'zen_user_role' \
     && [[ ",${ROLES_CSV}," != *',"zen_user_role",'* ]]; then
    RESPONSE=$(ibmZenPatchRoles "${BASE_URL}" "${BEARER_TOKEN}" "${GROUP_ID}" "${ROLES_CSV},\"zen_user_role\"")
    if echo "${RESPONSE}" | grep -q 'success'; then
      echo "Complete  Added role(s) ${ROLES_CSV} (with zen_user_role)"
      return 0
    fi
  fi
  echo "${RED_TEXT}FAILED:${RESET_TEXT} Adding role(s) ${ROLES_CSV}"
  echo "addRoleResponse=${RESPONSE}"
  return 1
}
ibmZenPatchRoles()
{
  curl -s -k "${1}/usermgmt/v2/groups/${3}" \
    -H 'Accept: application/json' -H 'Content-Type: application/json' -H "Authorization: Bearer ${2}" \
    --request PATCH \
    --data "{\"add_role_identifiers\": [${4}]}"
}
############################################################
#ibmZenAddLdapGroupToGroup
#https://cloud.ibm.com/apidocs/cloud-pak-data/cloud-pak-data-5.0.0#postgroupmembers
############################################################
ibmZenAddLdapGroupToGroup()
{
  local BASE_URL="${1}"
  local BEARER_TOKEN="${2}"
  local GROUP_ID="${3}"
  local LDAP_GROUP="${4}"

  local addLdapGroupResponse=$(curl -s -k "${BASE_URL}/usermgmt/v2/groups/${GROUP_ID}/members" \
    -H 'Accept: application/json' -H 'Content-Type: application/json' -H "Authorization: Bearer ${BEARER_TOKEN}" \
    --request POST \
    --data "{\"ldap_groups\":[${LDAP_GROUP}],\"user_identifiers\":[]}" \
  )

  local SUCCESS_LDAP_GROUP_ADD=$(echo $addLdapGroupResponse | grep -c 'success')
  local SUCCESS_LDAP_GROUP_EXIST=$(echo $addLdapGroupResponse | grep -c 'Membership rule already exists')

  if [ ${SUCCESS_LDAP_GROUP_ADD} -lt 1 ] && [ ${SUCCESS_LDAP_GROUP_EXIST} -lt 1 ]; then
    echo "${RED_TEXT}FAILED:${RESET_TEXT} to add ${LDAP_GROUP} LDAP group."
    echo "addLdapGroupResponse=${addLdapGroupResponse}"
    return 1
  else
    if [ ${SUCCESS_LDAP_GROUP_ADD} -eq 1 ]; then
      echo "Complete:  Added ${LDAP_GROUP} from LDAP"
    fi
    if [ ${SUCCESS_LDAP_GROUP_EXIST} -eq 1 ]; then
      echo "Complete:  Already existing ldap membership ${LDAP_GROUP}"
    fi
  fi
  return 0
}

############################################################
#getBearerToken
############################################################
getBearerToken()
{
  printHeaderMessage "Get Bearer Token"
  CPD_HOST_NAME=$(oc get route -n ${NAMESPACE} cpd -o jsonpath="{.spec.host}" 2>/dev/null)
  BASE_URL="https://${CPD_HOST_NAME}"
  ZEN_PASSWORD=$(oc get secret admin-user-details --namespace ${NAMESPACE} -o json \
    | jq -r .data.initial_admin_password \
    | base64 --decode)
  if [ ! -z  "${CPD_HOST_NAME}" ] && [ ! -z  "${ZEN_PASSWORD}" ]; then
    echo "Cloud Pak Zen is ready - ${BASE_URL}"
  else
    echo "${RED_TEXT}FAILED:${RESET_TEXT} Creating ${GROUP_NAME} group. Cloud Pak Zen not ready, try command again in a few minutes."
    return 99
  fi
  BEARER_TOKEN=$(curl -s -k "${BASE_URL}/icp4d-api/v1/authorize" \
  -H "Content-Type: application/json" \
  --request POST \
  --data "{\"username\":\"admin\",\"password\":\"$ZEN_PASSWORD\"}" \
  | jq -r .token)
}
############################################################
#ibmZenMapLdapToRoles
############################################################
ibmZenMapLdapToRoles()
{
  #https://cloud.ibm.com/apidocs/cloud-pak-data/cloud-pak-data-5.0.0#createusergroup
  #ibmZenMapLdapToRoles "cp4ba-content-dev1" "CP4Administrators"   "Global Administrators(telko)"   '["zen_administrator_role","iaf-automation-admin", "iaf-automation-developer"]'  ""
  getBearerToken
  printHeaderMessage "IBM Zen Map LDAP to Zen Role"
  local NAMESPACE="${1}"
  local GROUP_NAME="${2}"
  local GROUP_DESCRIPTION="${3}"
  local ROLE_NAMES_JSON="${4}" # ["role1", "role2", ...]
  local SEARCH_STRING="${5}"
  local FAILED_FLAG=0
  declare -a roleNameArray=() # ("role1", "role2", ...)
  declare -a ldapGroupArray=() # ("user1", "user2", ...)

  while read -r roleName; do
    roleNameArray+=("$roleName")
  done < <(echo $ROLE_NAMES_JSON | jq '.[]')

  printHeaderMessage "Create Zen Group - $GROUP_NAME"
  local groupCreationResponse=$(curl -s -k "${BASE_URL}/usermgmt/v2/groups" \
    -H 'Accept: application/json' -H 'Content-Type: application/json' -H "Authorization: Bearer ${BEARER_TOKEN}" \
    --request POST \
    --data "{\"description\":\"$GROUP_DESCRIPTION\",\"name\":\"$GROUP_NAME\", \"role_identifiers\": [${roleNameArray[0]}]}" \
  )

  local SUCCESS_GROUP_CREATE=$(echo $groupCreationResponse | grep -c '"_messageCode_":"Created"')
  local SUCCESS_GROUP_EXIST=$(echo $groupCreationResponse | grep -c 'statusCode_":409')

  if [ ${SUCCESS_GROUP_CREATE} -eq 1 ]; then
    echo "Complete:  Created ${GROUP_NAME} group"
  elif [[ ${SUCCESS_GROUP_EXIST} -eq 1 ]]; then
    echo "Complete:  Already existing ${GROUP_NAME} group"
  else
    echo "FAILED:  Creating ${GROUP_NAME} group."
    echo "groupCreationResponse=${groupCreationResponse}"  
    return 1
  fi


  printHeaderMessage "Add Roles to Zen Group - $GROUP_NAME"
  local GROUP_ID=$(echo $groupCreationResponse | jq -r '.group_id // empty')
  # if group failed to create but did not exit, group exists but we have no GROUP_ID
  if [[ -z "${GROUP_ID}" ]]; then
    local groupList=$(curl -s -k "${BASE_URL}/usermgmt/v4/groups" \
      -H 'Accept: application/json' -H 'Content-Type: application/json' -H "Authorization: Bearer ${BEARER_TOKEN}" \
      --request GET)
    GROUP_ID=$(echo "$groupList" | jq -r --arg name "${GROUP_NAME}" '.results[]? | select(.name == $name) | .group_id' | head -n 1)
  fi
  if [[ -z "${GROUP_ID}" ]]; then
    echo "${RED_TEXT}FAILED:${RESET_TEXT} Unable to determine group_id for ${GROUP_NAME}"
    echo "groupList=${groupList}"
    return 1
  fi
  # Zen rejects the whole PATCH (duplicate key) if any role is already on the group,
  # so only send roles the group does not have yet.
  local existingRoles=$(curl -s -k "${BASE_URL}/usermgmt/v4/groups" \
    -H 'Accept: application/json' -H "Authorization: Bearer ${BEARER_TOKEN}" \
    | jq -r --arg id "${GROUP_ID}" '.results[]? | select((.group_id|tostring) == $id) | .roles[]?.role_id')
  declare -a missingRoles=()
  for roleName in "${roleNameArray[@]}"; do
    local roleId=$(echo "${roleName}" | sed 's/"//g')
    if echo "${existingRoles}" | grep -qx "${roleId}"; then
      echo "Complete  Already existing role ${roleName}"
    else
      missingRoles+=("${roleName}")
    fi
  done
  if [[ ${#missingRoles[@]} -gt 0 ]]; then
    ibmZenAddRolesToGroupBatch "${BASE_URL}" "${BEARER_TOKEN}" "${GROUP_ID}" "${existingRoles}" "${missingRoles[@]}"
    FAILED_FLAG=$(( $FAILED_FLAG+$? ))
  fi

  printHeaderMessage "Add LDAP Groups to Zen Group ($GROUP_NAME)"
  # SEARCH_STRING can be a comma separated list, e.g. "CP4Administrators,MyGroup,Admins".
  # Each entry is searched separately and the matching LDAP groups are combined (no duplicates).
  declare -a searchStrings=()
  IFS=',' read -r -a searchStrings <<< "${SEARCH_STRING}"
  if [[ ${#searchStrings[@]} -eq 0 ]]; then
    searchStrings=("")
  fi
  for searchString in "${searchStrings[@]}"; do
    # trim leading/trailing whitespace
    searchString=$(echo "${searchString}" | sed 's/^[[:space:]]*//;s/[[:space:]]*$//')
    local ldapSearchOutput=$(curl -s -k "${BASE_URL}/usermgmt/v2/ldap/groups" \
      -H 'Accept: application/json' -H 'Content-Type: application/json' -H "Authorization: Bearer ${BEARER_TOKEN}" \
      --request POST \
      --data "{\"search_string\": \"${searchString}\", \"limit\": 100}" \
    )
    local foundCount=0
    while read -r ldapGroup; do
      [[ -z "${ldapGroup}" ]] && continue
      foundCount=$(( foundCount+1 ))
      local alreadyListed=0
      for listedGroup in "${ldapGroupArray[@]}"; do
        if [[ "${listedGroup}" == "${ldapGroup}" ]]; then
          alreadyListed=1
          break
        fi
      done
      if [[ ${alreadyListed} -eq 0 ]]; then
        ldapGroupArray+=("${ldapGroup}")
      fi
    done < <(echo "${ldapSearchOutput}" | jq '.[]? | .dn?')
    if [[ ${foundCount} -eq 0 ]]; then
      echo "No LDAP groups found for search string \"${searchString}\""
    fi
  done

  for LDAP_GROUP in "${ldapGroupArray[@]}"; do
    ibmZenAddLdapGroupToGroup "${BASE_URL}" "${BEARER_TOKEN}" "${GROUP_ID}" "${LDAP_GROUP}"
    FAILED_FLAG=$(( $FAILED_FLAG+$? ))
  done

  if [ "${FAILED_FLAG}" -ge 1 ]; then
    #echo "ldapSearchOutput=${ldapSearchOutput}" 
    return 1
  fi
}