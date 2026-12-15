#!/bin/bash
############################################################
#Author           : Kyle Dawson
#Author email     : Kyle.Dawson@us.ibm.com
#Original Date    : 2025-05-01
############################################################
FNCM_DEPLOYMENT_NAME="fncmdeploy01"
NAME_SPACE=${1}
if [[ -z "${NAME_SPACE}" ]]; then
         read -e -p "Please enter namespace:  " -i "fncm-dev1"  NAME_SPACE
fi
oc project ${NAME_SPACE}

SCALE_OPTION=${2}
if [[ -z "${SCALE_OPTION}" ]]; then
         read -e -p "Please enter scale option (Up/Down/Bounce):  " -i "Up"  SCALE_OPTION
fi


scalePods() 
{
        #FNCM Operator
        #####################################
        echo "Scaling ${SCALE_OPTION} FNCM Operator"
        echo "#####################################"
        oc scale --replicas=${SCALE_DIRECTION} deployment ibm-fncm-operator
        echo ""
        echo ""

        FNCM_COMPONENT=${1}
        if [[ -z "${FNCM_COMPONENT}" ]]; then
                read -e -p "Please enter component to scale (All/cmis/cpe/css/es/tm/graphql/navigator):  " -i "All"  FNCM_COMPONENT
        fi
        FNCM_COMPONENT=$(echo "${FNCM_COMPONENT}" | tr '[:upper:]' '[:lower:]' )
        case ${FNCM_COMPONENT} in
        all|cmis)
                echo "Scaling ${SCALE_OPTION} CMIS"
                echo "#####################################"
                oc scale --replicas=${SCALE_DIRECTION} deployment ${FNCM_DEPLOYMENT_NAME}-cmis-deploy
                echo ""
                echo ""
                ;;&
        all|cpe)
                echo "Scaling ${SCALE_OPTION} CPE"
                echo "#####################################"
                oc scale --replicas=${SCALE_DIRECTION} deployment ${FNCM_DEPLOYMENT_NAME}-cpe-deploy
                echo ""
                echo ""
                ;;&
        all|css)
                echo "Scaling ${SCALE_OPTION} CSS"
                echo "#####################################"
                oc scale --replicas=${SCALE_DIRECTION} deployment ${FNCM_DEPLOYMENT_NAME}-css-deploy-1
                echo ""
                echo ""
                ;;&
        all|es)
                echo "Scaling ${SCALE_OPTION} ES"
                echo "#####################################"
                oc scale --replicas=${SCALE_DIRECTION} deployment ${FNCM_DEPLOYMENT_NAME}-es-deploy
                echo ""
                echo ""
                ;;&
        all|graphql)
                echo "Scaling ${SCALE_OPTION} graphql"
                echo "#####################################"
                oc scale --replicas=${SCALE_DIRECTION} deployment ${FNCM_DEPLOYMENT_NAME}-graphql-deploy
                echo ""
                echo ""
                ;;&
        all|tm)
                echo "Scaling ${SCALE_OPTION} TM"
                echo "#####################################"
                oc scale --replicas=${SCALE_DIRECTION} deployment ${FNCM_DEPLOYMENT_NAME}-tm-deploy
                echo ""
                echo ""
                ;;&
        all|navigator)
                echo "Scaling ${SCALE_OPTION} Navigator"
                echo "#####################################"
                oc scale --replicas=${SCALE_DIRECTION} deployment ${FNCM_DEPLOYMENT_NAME}-navigator-deploy
                echo ""
                echo ""
                ;;&
        esac
}


SCALE_OPTION=$(echo "${SCALE_OPTION}" | tr '[:upper:]' '[:lower:]' )
case ${SCALE_OPTION} in
  up)
       SCALE_DIRECTION=1
       echo "Scaling ${SCALE_OPTION} - will set all to setting of 1. Within 10 min, operator will correct scale based on deployment CR"
       scalePods ${3}
       ;;
  down)
       SCALE_DIRECTION=0
       scalePods ${3}
       ;;
  bounce)
       SCALE_DIRECTION=0
       scalePods ${3}
       echo "Sleep 10 seconds to allow pods to terminate"
       sleep 10 
       SCALE_DIRECTION=1
       echo "Scaling ${SCALE_OPTION} - will set all to setting of 1. Within 10 min, operator will correct scale based on deployment CR"
       scalePods ${3}
       ;;
esac

