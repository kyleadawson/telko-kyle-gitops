#!/bin/bash
############################################################
#Author           : Kyle Dawson
#Author email     : Kyle.Dawson@us.ibm.com
#Original Date    : 2025-08-11
############################################################
#   This will delete the all operator finalizers from bad cleanup
#   Requirements:
#           oc access to cluster with cluster admin privileges
############################################################
DIR="$( cd "$( dirname "$0" )" && pwd )"
NAME_SPACE=${1}
if [[ -z "${NAME_SPACE}" ]]; then
         read -e -p "Please enter namespace:  " -i "cp4ba-decisions-dev1"  NAME_SPACE
fi

oc project ${NAME_SPACE}
echo "Delete operandrequest"
echo "###########################################"
for i in $(oc get operandrequest --no-headers | awk '{print $1}'); do
	echo "operandrequest/$i"
	oc patch operandrequest/$i -p '{"metadata":{"finalizers":[]}}' --type=merge
	oc delete operandrequest $i --ignore-not-found=true --wait=true
done
echo ""

echo "Delete zenextension"
echo "###########################################"
for i in $(oc get zenextension --no-headers | awk '{print $1}'); do
	echo "zenextension/$i"
	oc patch zenextension/$i -p '{"metadata":{"finalizers":[]}}' --type=merge
	oc delete zenextension $i --ignore-not-found=true --wait=true
done
echo ""

echo "Delete operandbindinfo"
echo "###########################################"
for i in $(oc get operandbindinfo --no-headers | awk '{print $1}'); do
	echo "operandbindinfo/$i"
	oc patch operandbindinfo/$i -p '{"metadata":{"finalizers":[]}}' --type=merge
	oc delete operandbindinfo $i --ignore-not-found=true --wait=true
done
echo ""

echo "Delete clients.oidc.security.ibm.com"
echo "###########################################"
for i in $(oc get clients.oidc.security.ibm.com --no-headers | awk '{print $1}'); do
	echo "clients.oidc.security.ibm.com/$i"
	oc patch clients.oidc.security.ibm.com/$i -p '{"metadata":{"finalizers":[]}}' --type=merge
	oc delete clients.oidc.security.ibm.com $i --ignore-not-found=true --wait=true
done
echo ""

echo "Delete authentications.operator.ibm.com"
echo "###########################################"
for i in $(oc get authentications.operator.ibm.com --no-headers | awk '{print $1}'); do
	echo "authentications.operator.ibm.com /$i"
	oc patch authentications.operator.ibm.com/$i -p '{"metadata":{"finalizers":[]}}' --type=merge
	oc delete authentications.operator.ibm.com $i --ignore-not-found=true --wait=true
done