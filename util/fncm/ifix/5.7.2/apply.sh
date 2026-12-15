#!/bin/bash
############################################################
#Author           : Kyle Dawson
#Author email     : Kyle.Dawson@us.ibm.com
#Original Date    : 2025-12-25
############################################################
#   This will apply any quick ifixes before IBM can release them
#   Requirements:
#           must have cluster admin access
############################################################
NAMESPACE=${1}
addMissingRole()
{
    ROLE_NAME=$(oc get roles -n ${NAMESPACE} --no-headers | grep ibm-fncm-operator.v57.0.- |  awk '{print $1}')
    oc get role ${ROLE_NAME} -n ${NAMESPACE} -o yaml > /tmp/telko-original-role.yaml
    cat << EOF > newRole.yaml
[
  {
    "op": "add",
    "path": "/rules/-",
    "value": {
      "apiGroups": ["icp4a.ibm.com"],
      "resources": ["*"],
      "verbs": ["create", "list", "delete","update","patch","get","watch","use"]
    }
  }
]
EOF
    ROLE_EXIST=$(oc get role ${ROLE_NAME} -n ${NAMESPACE} -o yaml | grep -c icp4a.ibm.com)
    if [  ${ROLE_EXIST} == 0 ]; then
        oc patch role ${ROLE_NAME} -n ${NAMESPACE} --type=json -p "$(cat newRole.yaml)"
    else
      echo "Role Already exist, do not add."
    fi
}

addMissingRole
