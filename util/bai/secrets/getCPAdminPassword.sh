#!/bin/bash
############################################################
#Author           : Kyle Dawson
#Author email     : Kyle.Dawson@us.ibm.com
#Original Date    : 2025-08-15
############################################################
#   This will get cpadmin info
#   Requirements:
#           oc access to cluster 
############################################################
read -e -p "Please enter the namespace for the operator: " -i "bai-dev1"  NAME_SPACE

ROUTE_HOST=$(oc get ZenService iaf-zen-cpdservice -n ${NAME_SPACE} -o jsonpath='{.spec.zenCustomRoute.route_host'})
echo ""
echo "########################################################################################"
echo "CPD:       https://${ROUTE_HOST}"
echo "BPC:       https://${ROUTE_HOST}/bai-bpc"
echo "########################################################################################"
echo ""
ADMIN_USERNAME=$(oc get secret platform-auth-idp-credentials -n ${NAME_SPACE} -o jsonpath='{.data.admin_username}' | base64 -d)
ADMIN_PASSWORD=$(oc get secret platform-auth-idp-credentials -n ${NAME_SPACE} -o jsonpath='{.data.admin_password}' | base64 -d)
echo "Cloud Pak Default Admin UserName:   ${ADMIN_USERNAME}"
echo "Cloud Pak Default Admin Password:   ${ADMIN_PASSWORD}"
echo ""
echo ""

