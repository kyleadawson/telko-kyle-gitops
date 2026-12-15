#!/bin/bash
############################################################
#Author           : Kyle Dawson
#Author email     : Kyle.Dawson@us.ibm.com
#Original Date    : 2024-12-06
############################################################
installKustomize()
{
    echo "Installing kustomize cli"
    echo "###################################################"
    cd /usr/bin
    rm -fR /usr/bin/kustomize
    curl -s "https://raw.githubusercontent.com/kubernetes-sigs/kustomize/master/hack/install_kustomize.sh"  | bash
    echo ""
    echo ""
}
