#!/bin/bash
############################################################
#Author           : Kyle Dawson
#Author email     : Kyle.Dawson@us.ibm.com
#Original Date    : 2025-08-15
############################################################
#   This will delete the operators ibm-licensing
#   Requirements:
#           oc access to cluster with cluster admin privileges
############################################################
echo "###############################################################"
echo "Delete ibm-licensing"
echo "###############################################################"
oc delete sub ibm-licensing-operator-app -n ibm-licensing 
oc delete csv ibm-licensing-operator.v4.2.13 -n ibm-licensing 
oc delete project ibm-licensing 