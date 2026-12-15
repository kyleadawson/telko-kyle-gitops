#!/bin/bash
############################################################
#Author           : Kyle Dawson
#Author email     : Kyle.Dawson@us.ibm.com
#Original Date    : 2025-07-01
############################################################
DIR="$( cd "$( dirname "$0" )" && pwd )"


NAMESPACE=telko-pipelines
TASK_RUNS=$(oc get taskruns -n ${NAMESPACE} --no-headers | awk '{print $1 }')
for TASK_RUN in ${TASK_RUNS}
do
        #echo "oc delete taskruns ${TASK_RUN} -n ${NAMESPACE} "
        oc delete taskruns ${TASK_RUN} -n ${NAMESPACE} 
done


PIPELINE_RUNS=$(oc get pipelineruns -n ${NAMESPACE} --no-headers | awk '{print $1 }')
for PIPELINE_RUN in ${PIPELINE_RUNS}
do
        #echo "oc delete pipelineruns ${TASK_RUN} -n ${NAMESPACE} "
        oc delete pipelineruns ${PIPELINE_RUN} -n ${NAMESPACE} 
done
