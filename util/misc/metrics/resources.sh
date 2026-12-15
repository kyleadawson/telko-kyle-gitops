#!/bin/bash
############################################################
#Author           : Kyle Dawson
#Author email     : Kyle.Dawson@us.ibm.com
#Original Date    : 2025-05-08
############################################################
DIR="$( cd "$( dirname "$0" )" && pwd )"

CP4BA_AUTO_NAMESPACE=${1}
if [ -z "${CP4BA_AUTO_NAMESPACE}" ]; then
    read -e -p "What namespace do you want to display? " -i "cp4ba-dev1" CP4BA_AUTO_NAMESPACE
fi
if [ "${CP4BA_AUTO_NAMESPACE}" == "All" ]; then
    CP4BA_AUTO_NAMESPACE="-A"
else
    CP4BA_AUTO_NAMESPACE="--namespace ${CP4BA_AUTO_NAMESPACE}"
fi 
clear
CLI_OPTION=${2}
if [ "${CLI_OPTION}" == "details" ]; then
  echo "Current request metrics for ${CP4BA_AUTO_NAMESPACE}"
  echo "############################################################################"
  oc get pods --field-selector=status.phase==Running ${CP4BA_AUTO_NAMESPACE} --no-headers=true \
  -o custom-columns='NAME:.metadata.name, CPU_REQUEST:.spec.containers[*].resources.requests.cpu, MEMORY_REQUEST:.spec.containers[*].resources.requests.memory'
  echo ""
  echo ""
  echo "Current limit metrics for ${CP4BA_AUTO_NAMESPACE}"
  echo "############################################################################"
  oc get pods --field-selector=status.phase==Running ${CP4BA_AUTO_NAMESPACE} --no-headers=true \
  -o custom-columns='NAME:.metadata.name, CPU_REQUEST:.spec.containers[*].resources.limits.cpu, MEMORY_REQUEST:.spec.containers[*].resources.limits.memory'
  echo ""
  echo ""
fi
echo "Summary metrics details for ${CP4BA_AUTO_NAMESPACE}"
echo "############################################################################"

#Request values
#######################################################
oc get pods --field-selector=status.phase==Running ${CP4BA_AUTO_NAMESPACE} --no-headers=true \
  -o custom-columns='NAME:.metadata.name, CPU_REQUEST:.spec.containers[*].resources.requests.cpu, MEMORY_REQUEST:.spec.containers[*].resources.requests.memory' \
  | sed "s/Gi/000Mi/g"  > resources-request.orig

cat  resources-request.orig \
  | egrep  " 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 " \
  | awk '{print $1 " " $2 "000m " $3}' > resources-request.tmp

cat  resources-request.orig \
  | egrep  -v " 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 "  \
  | awk '{print $1 " " $2 " " $3}' >> resources-request.tmp
cat resources-request.tmp | awk 'BEGIN {cpu=0; memory=0} {cpu+=$2; memory+=$3} END {print "Total CPU Requests:       " cpu/1000 "  VCPU \nTotal Memory Requests:    " memory/1024 " GB"}'

rm -f resources-request.orig resources-request.tmp

#Limits values
#######################################################
oc get pods --field-selector=status.phase==Running ${CP4BA_AUTO_NAMESPACE} --no-headers=true \
  -o custom-columns='NAME:.metadata.name, CPU_REQUEST:.spec.containers[*].resources.limits.cpu, MEMORY_REQUEST:.spec.containers[*].resources.limits.memory' \
 | sed "s/Gi/000Mi/g"  > resources-limits.orig

cat  resources-limits.orig \
  | egrep  " 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 " \
  | awk '{print $1 " " $2 "000m " $3}' > resources-limits.tmp

cat  resources-limits.orig \
  | egrep  -v " 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 "  \
  | awk '{print $1 " " $2 " " $3}' >> resources-limits.tmp
cat resources-limits.tmp | awk 'BEGIN {cpu=0; memory=0} {cpu+=$2; memory+=$3} END {print "Total CPU Limits:         " cpu/1000 "  VCPU \nTotal Memory limits:      " memory/1024 " GB"}'

rm -f resources-limits.orig resources-limits.tmp
echo ""
echo ""