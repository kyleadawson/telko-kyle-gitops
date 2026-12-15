#!/bin/bash
############################################################
#Author           : Kyle Dawson
#Author email     : Kyle.Dawson@us.ibm.com
#Original Date    : 2026-10-24
############################################################
#   This will deploy operator and the FNCMCluster CR
#   Requirements:
#           oc access to cluster with cluster admin privileges
############################################################
cd operators/
oc apply -k .
cd ../
echo "###############################################################"
echo "Sleeping for 2 min to wait for operators to be running"
echo "###############################################################"
echo ""
sleep 120
oc apply -k .