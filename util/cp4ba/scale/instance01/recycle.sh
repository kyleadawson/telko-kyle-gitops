#!/bin/bash
############################################################
#Author           : Kyle Dawson
#Author email     : Kyle.Dawson@us.ibm.com
#Original Date    : 2025-05-01
############################################################
CP4BA_DEPLOYMENT_NAME="icp4adeploy01"
NAME_SPACE=${1}
if [[ -z "${NAME_SPACE}" ]]; then
         read -e -p "Please enter namespace:  " -i "cp4ba-dev1"  NAME_SPACE
fi
oc project ${NAME_SPACE}

CP4BA_COMPONENT=${2}
if [[ -z "${CP4BA_COMPONENT}" ]]; then
         read -e -p "Please enter component to recycle (all/zen/platform/common):  " -i "all"  CP4BA_COMPONENT
fi
CP4BA_COMPONENT=$(echo "${CP4BA_COMPONENT}" | tr '[:upper:]' '[:lower:]' )
case ${CP4BA_COMPONENT} in
    all|zen)
          #Zen
          #####################################
          echo "Scaling Down and Up (recycle) Zen"
          echo "#####################################"
          oc scale --replicas=0 deployment ibm-zen-operator
          oc scale --replicas=0 deployment zen-core
          oc scale --replicas=0 deployment usermgmt
          oc scale --replicas=0 deployment ibm-nginx
          oc scale --replicas=0 deployment ibm-nginx-tester
          oc scale --replicas=0 deployment zen-audit
          oc scale --replicas=0 deployment zen-core-api
          oc scale --replicas=0 deployment zen-watcher
          sleep 5
          oc scale --replicas=1 deployment ibm-zen-operator
          oc scale --replicas=1 deployment zen-core
          oc scale --replicas=1 deployment usermgmt
          oc scale --replicas=1 deployment ibm-nginx
          oc scale --replicas=1 deployment ibm-nginx-tester
          oc scale --replicas=1 deployment zen-audit
          oc scale --replicas=1 deployment zen-core-api
          oc scale --replicas=1 deployment zen-watcher 
          echo ""
          echo ""
          ;;&
    all|platform)
          #platform
          #####################################
          echo "Scaling Down and Up (recycle) platform"
          echo "#####################################"
          oc scale --replicas=0 deployment platform-auth-service
          oc scale --replicas=0 deployment platform-identity-management
          oc scale --replicas=0 deployment platform-identity-provider
          sleep 5
          oc scale --replicas=1 deployment platform-auth-service
          oc scale --replicas=1 deployment platform-identity-management
          oc scale --replicas=1 deployment platform-identity-provider
          echo ""
          echo ""
          ;;&
    all|common)
          #common
          #####################################
          echo "Scaling Down and Up (recycle) common"
          echo "#####################################"
          oc scale --replicas=0 deployment common-web-ui
          oc scale --replicas=0 deployment ibm-common-service-operator
          oc scale --replicas=0 deployment ibm-commonui-operator
          sleep 5
          oc scale --replicas=1 deployment common-web-ui
          oc scale --replicas=1 deployment ibm-common-service-operator
          oc scale --replicas=1 deployment ibm-commonui-operator
          echo ""
          echo ""
          ;;&
esac