#!/bin/bash
############################################################
#Author           : Kyle Dawson
#Author email     : Kyle.Dawson@us.ibm.com
#Original Date    : 2025-07-02
############################################################

#Setup Install 
############################################################
DIR="$( cd "$( dirname "$0" )" && pwd )"


############################################################
#Install ekton Pipelines CLI 
############################################################
echo "Tekton Pipelines CLI "
curl -LO https://github.com/tektoncd/cli/releases/download/v0.41.0/tkn_0.41.0_Linux_x86_64.tar.gz
tar xvzf tkn_0.41.0_Linux_x86_64.tar.gz -C /usr/local/bin/ tkn
echo ""
echo ""
