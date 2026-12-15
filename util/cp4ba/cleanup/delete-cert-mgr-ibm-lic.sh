#!/bin/bash
############################################################
#Author           : Kyle Dawson
#Author email     : Kyle.Dawson@us.ibm.com
#Original Date    : 2025-04-01
############################################################
#   This will delete the operators ibm-cert-manager and ibm-licensing
#   Requirements:
#           oc access to cluster with cluster admin privileges
############################################################
echo "###############################################################"
echo "Delete ibm-cert-manager"
echo "###############################################################"
oc delete sub ibm-cert-manager-operator -n ibm-cert-manager 
CERT_MANGER_CSV=$(oc get csv -n ibm-cert-manager --no-headers | grep ibm-cert-manager-operator | awk '{print $1}')
oc delete csv ${CERT_MANGER_CSV} -n ibm-cert-manager 
oc delete project ibm-cert-manager 
 
echo "###############################################################"
echo "Delete ibm-licensing"
echo "###############################################################"
oc delete sub ibm-licensing-operator-app -n ibm-licensing 
IBM_LIC_MANGER_CSV=$(oc get csv -n ibm-licensing --no-headers | grep ibm-licensing-operator.| awk '{print $1}')
oc delete csv ${IBM_LIC_MANGER_CSV} -n ibm-licensing 
oc delete project ibm-licensing 

echo "###############################################################"
echo "Delete licensing CRDs"
echo "###############################################################"
oc delete crd ibmlicensings.operator.ibm.com
oc delete crd ibmlicensingdefinitions.operator.ibm.com
oc delete crd ibmlicensingmetadatas.operator.ibm.com
oc delete crd ibmlicensingquerysources.operator.ibm.com

# echo "###############################################################"
# echo "Delete existing CP4BA CRDs"
# echo "###############################################################"
# oc get crd -o name | grep "icp4a.ibm.com" | xargs oc delete
