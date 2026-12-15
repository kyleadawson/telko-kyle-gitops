#!/bin/bash
############################################################
#Author           : Kyle Dawson
#Author email     : Kyle.Dawson@us.ibm.com
#Original Date    : 2025-08-27
############################################################
ICON_CHECK_MARK=`echo -e "\xE2\x9C\x85" `
ICON_RED_X=`echo -e "\xE2\x9D\x8C" `
echo ""
echo ""
FINAL_RESULT=0
for host in quay.io icr.io cp.icr.io dd0.icr.io dd2.icr.io github.com api.github.com raw.githubusercontent.com mirror.openshift.com
do
    echo "Testing $host"
    echo "##################################"
    RESULT=$(timeout 5 curl -k -s -o /dev/null -w "%{http_code}\n" https://$host)
    case ${RESULT} in
    2*|3*|4*|5*)
        echo "${ICON_CHECK_MARK} Success ${RESULT}" 
        ;;
    *)
        if [[ -z "${RESULT}" ]]; then
            echo "${ICON_RED_X} Timed out" 
        else
            echo "${ICON_RED_X} Failed ${RESULT}"
        fi
        FINAL_RESULT=1 
        ;;
    esac
    echo ""
done
exit ${FINAL_RESULT}
