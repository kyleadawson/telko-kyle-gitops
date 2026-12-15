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

if [ -z "${LDAP_PASSWORD}" ]; then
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
    echo ${RESET_TEXT}
fi
sed -i'' "s/userPassword:.*/userPassword: ${LDAP_PASSWORD}/g" ${DIR}/create.ldif

# echo "Remove LDAP ID/Groups if they exist"
# /opt/ibm/ldap/V6.4/bin/idsldapdelete -D cn=root -w ${LDAP_PASSWORD} -h 127.0.0.1 -p 389 "uid=cp4admin,ou=Users,DC=IBM,DC=COM"
# /opt/ibm/ldap/V6.4/bin/idsldapdelete -D cn=root -w ${LDAP_PASSWORD} -h 127.0.0.1 -p 389 "uid=cpadmin,ou=Users,DC=IBM,DC=COM"

# /opt/ibm/ldap/V6.4/bin/idsldapdelete -D cn=root -w ${LDAP_PASSWORD} -h 127.0.0.1 -p 389 "cn=rtsAdministrators,ou=Groups,DC=IBM,DC=COM"
# /opt/ibm/ldap/V6.4/bin/idsldapdelete -D cn=root -w ${LDAP_PASSWORD} -h 127.0.0.1 -p 389 "cn=rtsInstallers,ou=Groups,DC=IBM,DC=COM"
# /opt/ibm/ldap/V6.4/bin/idsldapdelete -D cn=root -w ${LDAP_PASSWORD} -h 127.0.0.1 -p 389 "cn=rtsConfigManagers,ou=Groups,DC=IBM,DC=COM"
# /opt/ibm/ldap/V6.4/bin/idsldapdelete -D cn=root -w ${LDAP_PASSWORD} -h 127.0.0.1 -p 389 "cn=rtsUsers,ou=Groups,DC=IBM,DC=COM"
# /opt/ibm/ldap/V6.4/bin/idsldapdelete -D cn=root -w ${LDAP_PASSWORD} -h 127.0.0.1 -p 389 "cn=resExecutors,ou=Groups,DC=IBM,DC=COM"
# /opt/ibm/ldap/V6.4/bin/idsldapdelete -D cn=root -w ${LDAP_PASSWORD} -h 127.0.0.1 -p 389 "cn=resDeployers,ou=Groups,DC=IBM,DC=COM"
# /opt/ibm/ldap/V6.4/bin/idsldapdelete -D cn=root -w ${LDAP_PASSWORD} -h 127.0.0.1 -p 389 "cn=resMonitors,ou=Groups,DC=IBM,DC=COM"

 echo "Add LDAP ID/Group"
/opt/ibm/ldap/V6.4/bin/idsldapadd -c -D cn=root -w ${LDAP_PASSWORD} -i ${DIR}/create.ldif