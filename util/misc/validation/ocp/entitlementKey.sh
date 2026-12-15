 #!/bin/bash
############################################################
#Author           : Kyle Dawson
#Author email     : Kyle.Dawson@us.ibm.com
#Original Date    : 2025-09-18
############################################################
ICON_CHECK_MARK=`echo -e "\xE2\x9C\x85" `
ICON_RED_X=`echo -e "\xE2\x9D\x8C" `

echo " " > /etc/containers/nodocker
DOCKER_NOT_FOUND=$(docker -v | grep -c "command not found")
if [ ${DOCKER_NOT_FOUND} == 1 ];then
  yum install -y docker
fi
IBM_ENTITLEMENT_KEY=${1}
if [ -z "${IBM_ENTITLEMENT_KEY}" ]; then
    read -e -p "Enter your IBM Entitlement Key : " IBM_ENTITLEMENT_KEY
fi

echo ""
echo ""
RESULT=$(docker login cp.icr.io --username cp --password ${IBM_ENTITLEMENT_KEY} 2>&1)
rm -fR  /etc/containers/nodocker &>/dev/null

echo "Testing IBM Entitlement Key"
echo "######################################"
if [[ "${RESULT}" == *"Login Succeeded"* ]]; then
    echo "${ICON_CHECK_MARK} Success - ${RESULT}"
else
    echo "${ICON_RED_X} Failed - ${RESULT}"  
fi