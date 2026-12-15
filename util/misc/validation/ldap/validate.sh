#!/bin/bash
############################################################
#Author           : Kyle Dawson
#Author email     : Kyle.Dawson@us.ibm.com
#Original Date    : 2025-03-26
############################################################
#
DIR="$( cd "$( dirname "$0" )" && pwd )"

preReq()
{
    FOUND_CURL=`which curl | grep -c curl`
    if [ ${FOUND_CURL} -ne "1" ]; then
        echo "Missing curl, installing now"
        if [ "$EUID" -ne 0 ] ; then
            echo "Please run as root!!!!!!"
            echo "Exiting Script!!!!!!!"
            exit 99
        fi
        yum -y install curl
    fi
}
preReq
if [ "${1}" == "--help"  ]; then
    echo "validate.sh [host] [port] [binddn] [basedn]"
    echo "example:"
    echo "          validate.sh myhost.com 389 cn=root mypassword dc=ibm,dc=com"
    exit 0
fi
LDAP_HOST=${1}
if [[ -z "${LDAP_HOST}" ]]; then
        read -e -p "LDAP Host: " -i "localhost" LDAP_HOST
fi
LDAP_PORT=${2}
if [[ -z "${LDAP_PORT}" ]]; then
         read -e -p "LDAP Port: " -i "389" LDAP_PORT
fi
LDAP_BIND_DN=${3}
if [[ -z "${LDAP_BIND_DN}" ]]; then
        read -e -p "LDAP Bind DN: " -i "cn=root" LDAP_BIND_DN
fi
LDAP_BASE_DN=${4}
if [[ -z "${LDAP_BASE_DN}" ]]; then
        read -e -p "LDAP Base DN: " -i "dn=ibm,dn=com" LDAP_BASE_DN
fi
LDAP_BIND_PASSWORD=${5}
if [[ -z "${LDAP_BIND_PASSWORD}" ]]; then
        read -e -p "LDAP Bind Password: " -i "" LDAP_BIND_PASSWORD
fi

echo "Testing ldap connection"
echo "##############################################################"
curl -u "${LDAP_BIND_DN}:${LDAP_BIND_PASSWORD}" "ldap://${LDAP_HOST}:${LDAP_PORT}/"
echo ""
echo ""
echo ""
echo ""
echo "Testing ldap base DN"
echo "##############################################################"
curl -u "${LDAP_BIND_DN}:${LDAP_BIND_PASSWORD}"  "ldap://${LDAP_HOST}:${LDAP_PORT}/${LDAP_BASE_DN}"
