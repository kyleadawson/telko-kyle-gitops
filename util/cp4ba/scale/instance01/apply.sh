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

SCALE_OPTION=${2}
if [[ -z "${SCALE_OPTION}" ]]; then
         read -e -p "Please enter scale option (Up/Down):  " -i "Up"  SCALE_OPTION
fi
SCALE_OPTION=$(echo "${SCALE_OPTION}" | tr '[:upper:]' '[:lower:]' )
case ${SCALE_OPTION} in
  up)
       SCALE_DIRECTION=1
       echo "Scaling ${SCALE_OPTION} - will set all to setting of 1. Within 15 min, operator will correct scale based on deployment CR"
       ;;
  down)
       SCALE_DIRECTION=0
       ;;
esac


#CP4BA Operator
#####################################
echo "Scaling ${SCALE_OPTION} CP4BA Operator"
echo "#####################################"
oc scale --replicas=${SCALE_DIRECTION} deployment ibm-cp4a-operator
echo ""
echo ""

CP4BA_COMPONENT=${3}
if [[ -z "${CP4BA_COMPONENT}" ]]; then
         read -e -p "Please enter component to scale (All/ODM/BAW/FileNet/zen/cp-console):  " -i "All"  CP4BA_COMPONENT
fi
CP4BA_COMPONENT=$(echo "${CP4BA_COMPONENT}" | tr '[:upper:]' '[:lower:]' )
case ${CP4BA_COMPONENT} in
  all|cp-console)
          #cp-console
          #####################################
          echo "Scaling Down and Up(recycle) cp-console "
          echo "#####################################"
          oc scale --replicas=0 deployment platform-auth-service
          oc scale --replicas=0 deployment platform-identity-management
          oc scale --replicas=0 deployment platform-identity-provider
          oc scale --replicas=0 deployment ibm-zen-operator
          oc scale --replicas=0 deployment usermgmt
          sleep 5
          oc scale --replicas=1 deployment platform-auth-service
          oc scale --replicas=1 deployment platform-identity-management
          oc scale --replicas=1 deployment platform-identity-provider
          oc scale --replicas=1 deployment ibm-zen-operator
          oc scale --replicas=1 deployment usermgmt
          echo ""
          echo ""
          ;;&

  all|odm)
          #Decisions
          #####################################
          echo "Scaling ${SCALE_OPTION} ODM (Decisions)"
          echo "#####################################"
          oc scale --replicas=${SCALE_DIRECTION} deployment ibm-odm-operator
          oc scale --replicas=${SCALE_DIRECTION} deployment ${CP4BA_DEPLOYMENT_NAME}-odm-decisionserverruntime
          oc scale --replicas=${SCALE_DIRECTION} deployment ${CP4BA_DEPLOYMENT_NAME}-odm-decisionserverconsole
          oc scale --replicas=${SCALE_DIRECTION} deployment ${CP4BA_DEPLOYMENT_NAME}-odm-decisioncenter
          oc scale --replicas=${SCALE_DIRECTION} deployment ${CP4BA_DEPLOYMENT_NAME}-odm-decisionrunner
          echo ""
          echo ""
          ;;&
  all|baw)
          #Workflow
          #####################################
          echo "Scaling ${SCALE_OPTION} BAW (Workflow)"
          echo "#####################################"
          oc scale --replicas=${SCALE_DIRECTION} deployment ibm-workflow-operator
        #   oc scale --replicas=${SCALE_DIRECTION} deployment ibm-cp4a-wfps-operator
          oc scale --replicas=${SCALE_DIRECTION} statefulsets ${CP4BA_DEPLOYMENT_NAME}-bastudio-deployment
          oc scale --replicas=${SCALE_DIRECTION} statefulsets ${CP4BA_DEPLOYMENT_NAME}-bawins1-baw-server
          echo ""
          echo ""
          ;;&
   all|filenet)
          #Content
          #####################################
          echo "Scaling ${SCALE_OPTION} FileNet (Content)"
          echo "#####################################"
          oc scale --replicas=${SCALE_DIRECTION} deployment ibm-content-operator
          oc scale --replicas=${SCALE_DIRECTION} deployment ${CP4BA_DEPLOYMENT_NAME}-cmis-deploy
          oc scale --replicas=${SCALE_DIRECTION} deployment ${CP4BA_DEPLOYMENT_NAME}-cpe-deploy
          oc scale --replicas=${SCALE_DIRECTION} deployment ${CP4BA_DEPLOYMENT_NAME}-css-deploy-1
          oc scale --replicas=${SCALE_DIRECTION} deployment ${CP4BA_DEPLOYMENT_NAME}-graphql-deploy
          oc scale --replicas=${SCALE_DIRECTION} deployment ${CP4BA_DEPLOYMENT_NAME}-navigator-deploy
          oc scale --replicas=${SCALE_DIRECTION} deployment ${CP4BA_DEPLOYMENT_NAME}-tm-deploy
          echo ""
          echo ""
          ;;&
  all|zen)
          #Zen
          #####################################
          echo "Scaling Down and Up(recycle) Zen "
          echo "#####################################"
          oc scale --replicas=0 deployment ibm-zen-operator
          oc scale --replicas=0 deployment zen-core
          sleep 5
          oc scale --replicas=1 deployment ibm-zen-operator
          oc scale --replicas=1 deployment zen-core
          echo ""
          echo ""
          ;;&
esac