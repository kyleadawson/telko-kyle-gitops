#!/bin/bash
############################################################
#Author           : Kyle Dawson
#Author email     : Kyle.Dawson@us.ibm.com
#Original Date    : 2023-09-22
############################################################
#  This will create DB2 Database
#   Requirements:
#           db2admin rights and local db2 installed
############################################################
if [ "$EUID" -ne 0 ] ; then
    echo "Please run as root!!!!!!"
    echo "Exiting Script!!!!!!!"
    exit 99
fi
DIR="$( cd "$( dirname "$0" )" && pwd )"
# if [[ -z "${1}" ]]; then
#     read -e -p "What env is this for? " -i "dev1" ENVIRONMENT_NAME
# else
#     ENVIRONMENT_NAME=${1}
# fi
ENVIRONMENT_NAME=dev1
echo "Creating GCDDB3"
echo "##############################################"
su - db2inst1 -c "db2 -tf ${DIR}/dbscript/${ENVIRONMENT_NAME}/fncm/createGCDDB.sql" 2>/dev/null | grep -v "SQL0554N"  | grep -v "SQLSTATE=42502" | grep -v "DB21034E" | grep -v "During SQL processing it returned"
echo "Creating ICNDB3"
echo "##############################################"
su - db2inst1 -c "db2 -tf ${DIR}/dbscript/${ENVIRONMENT_NAME}/ban/createICNDB.sql" 2>/dev/null | grep -v "SQL0554N"  | grep -v "SQLSTATE=42502" | grep -v "DB21034E" | grep -v "During SQL processing it returned"
echo "Creating OS1"
echo "##############################################"
su - db2inst1 -c "db2 -tf ${DIR}/dbscript/${ENVIRONMENT_NAME}/fncm/createOS1.sql" 2>/dev/null | grep -v "SQL0554N"  | grep -v "SQLSTATE=42502" | grep -v "DB21034E" | grep -v "During SQL processing it returned"
