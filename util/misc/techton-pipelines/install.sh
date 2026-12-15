#!/bin/bash
############################################################
#Author           : Kyle Dawson
#Author email     : Kyle.Dawson@us.ibm.com
#Original Date    : 2026-11-11
############################################################
DIR="$( cd "$( dirname "$0" )" && pwd )"
helpBanner()
{
            echo "Help Menu for install"
            echo "Techton Pipelines"
            echo "###########################################################################################"
            echo "Sorry no help yet, but you can run the script with no arguments to install Tekton Pipelines"
            echo ""
}
setupNamespace()
{
    oc new-project tekton-pipelines
    oc adm policy add-scc-to-user anyuid -z tekton-pipelines-controller
    oc adm policy add-scc-to-user anyuid -z tekton-pipelines-webhook
}
installTechtonPipelines()
{

    curl https://storage.googleapis.com/tekton-releases/pipeline/latest/release.notags.yaml | yq 'del(.spec.template.spec.containers[].securityContext.runAsUser, .spec.template.spec.containers[].securityContext.runAsGroup)' | oc apply -f -

}

watchInstallation()
{
    oc get pods --namespace tekton-pipelines --watch
}
if [ $# ==  0 ]; then
    helpBanner
    exit 0
fi
setupNamespace
installTechtonPipelines
echo "Waiting for Tekton Pipelines to be installed, this may take a few minutes. You can ctrl-c to exit the watch and check the status of the pods with 'oc get pods --namespace tekton-pipelines'"
watchInstallation

