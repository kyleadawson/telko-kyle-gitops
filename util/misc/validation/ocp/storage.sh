#!/bin/bash
############################################################
#Author           : Kyle Dawson
#Author email     : Kyle.Dawson@us.ibm.com
#Original Date    : 2025-08-27
############################################################
ICON_CHECK_MARK=`echo -e "\xE2\x9C\x85" `
ICON_RED_X=`echo -e "\xE2\x9D\x8C" `
PVC_NAME=test-pvc-for-sc-validation
PVC_NAMESPACE=default
PVC_YAML_FILE=test-pvc.yaml
createYAML()
{
cat << EOF > ${PVC_YAML_FILE}
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
    name: ${PVC_NAME}
    namespace: default
spec:
    accessModes:
    - ReadWriteOnce
    storageClassName: ${STORAGE_CLASS}
    resources:
        requests:
            storage: 1Gi
EOF
}
STORAGE_CLASS=${1}
if [ -z "${STORAGE_CLASS}" ]; then
    oc get storageclass 
    read -e -p "What storage class do you want to validate? " STORAGE_CLASS
    echo ""
    echo ""
    echo ""
fi

createYAML
oc apply -f ${PVC_YAML_FILE} 1> /dev/null 2> /dev/null
rm -fR ${PVC_YAML_FILE}
count=0
while true; do
    SUCCESS=$(oc get pvc ${PVC_NAME} -n ${PVC_NAMESPACE} | grep -c "Bound")
    if [ "${SUCCESS}" == "1" ]; then
        echo "${ICON_CHECK_MARK} Success ${STORAGE_CLASS}"
        oc get pvc ${PVC_NAME} -n ${PVC_NAMESPACE} --no-headers
        oc delete pvc ${PVC_NAME} -n ${PVC_NAMESPACE} 1> /dev/null 2> /dev/null
        PV_NAME=$(oc get pv | grep  ${PVC_NAMESPACE}/${PVC_NAME}  |  awk '{print $1}')
        oc delete pv ${PV_NAME}  1> /dev/null 2> /dev/null
        break
    fi   
    ((count++))
    if [ $count -ge 10 ]; then
        echo "${ICON_RED_X} Failed ${STORAGE_CLASS}" 
        oc get pvc ${PVC_NAME} -n ${PVC_NAMESPACE} --no-headers
        break
    fi
    sleep 1
done
echo ""
echo ""
