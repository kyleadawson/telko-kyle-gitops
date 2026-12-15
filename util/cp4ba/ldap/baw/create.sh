#!/bin/bash
############################################################
#Author           : Kyle Dawson
#Author email     : Kyle.Dawson@us.ibm.com
#Original Date    : 2024-10-11
############################################################
#   This will create filenet user/group
#   Requirements:
#           must run as root
############################################################
source ~/.profile  1>/dev/null
RED_TEXT=`tput setaf 1`
GREEN_TEXT=`tput setaf 2`
ORANGE_TEXT=`tput setaf 5`
BLUE_TEXT=`tput setaf 6`
YELLOW_TEXT=`tput setaf 3`
RESET_TEXT=`tput sgr0`


DIR="$( cd "$( dirname "$0" )" && pwd )"
if [ "$EUID" -ne 0 ] ; then
    echo "Please run as root!!!!!!"
    echo "Exiting Script!!!!!!!"
    exit 99
fi

if [[ -z "${LDAP_PASSWORD}" ]]; then
prompt="Enter LDAP Password:${BLUE_TEXT}"
    while IFS= read -p "$prompt" -r -s -n 1 char
    do
        if [[ $char == $'\0' ]]
        then
            break
        fi
        prompt='*'
        LDAP_PASSWORD+="$char"
    done
    echo "export LDAP_PASSWORD=${LDAP_PASSWORD}" >> ~/.profile
fi
echo ${RESET_TEXT}

sed -i'' "s/userPassword:.*/userPassword: ${LDAP_PASSWORD}/g" ${DIR}/create.ldif

# echo "Remove LDAP ID/Groups if they exist"
# /opt/ibm/ldap/V6.4/bin/idsldapdelete -D cn=root -w ${LDAP_PASSWORD} -h 127.0.0.1 -p 389 "uid=ceadmin,ou=Users,DC=IBM,DC=COM"
# /opt/ibm/ldap/V6.4/bin/idsldapdelete -D cn=root -w ${LDAP_PASSWORD} -h 127.0.0.1 -p 389 "uid=banadmin,ou=Users,DC=IBM,DC=COM"/
# /opt/ibm/ldap/V6.4/bin/idsldapdelete -D cn=root -w ${LDAP_PASSWORD} -h 127.0.0.1 -p 389 "cn=P8Administrators,ou=Groups,DC=IBM,DC=COM"

 echo "Add LDAP ID/Group"
/opt/ibm/ldap/V6.4/bin/idsldapadd -c -D cn=root -w ${LDAP_PASSWORD} -i ${DIR}/create.ldif