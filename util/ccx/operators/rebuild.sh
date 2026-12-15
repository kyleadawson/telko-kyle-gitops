#!/bin/bash
############################################################
#Author           : Kyle Dawson
#Author email     : Kyle.Dawson@us.ibm.com
#Original Date    : 2026-10-24
############################################################
DIR="$( cd "$( dirname "$0" )" && pwd )"

CCX_VERSION=${1}
if [ -z "${CCX_VERSION}" ]; then
    read -e -p "What version of ccx is this for?(26.0.X, 26.1.X) " -i "26.1.0" CCX_CASE_VERSION
fi
NAME_SPACE=${2}
if [ -z "${NAME_SPACE}" ]; then
    read -e -p "What namespace do you want to redeploy to? " -i "ccx-dev1" NAME_SPACE
fi
PLATFORM=${3}
if [ -z "${PLATFORM}" ]; then
        read -e -p "What platform do you want to cleanup?(ocp, or cncf) " -i "ocp" PLATFORM
fi
PLATFORM=$(echo "${PLATFORM}" | tr '[:upper:]' '[:lower:]' )

${DIR}/delete.sh ${CCX_VERSION} ${NAME_SPACE} ${PLATFORM}
${DIR}/install.sh ${CCX_VERSION} ${NAME_SPACE}