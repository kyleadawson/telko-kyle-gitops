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
ENV_NAME=${1}
if [[ -z "${ENV_NAME}" ]]; then
        read -e -p "Please enter environment name:  " -i "dev1"  ENV_NAME
fi
DB_TYPE=${2}
if [[ -z "${DB_TYPE}" ]]; then
        DB_TYPE=db2
fi
DB_TYPE=$(echo "${DB_TYPE}" | tr '[:upper:]' '[:lower:]' )
case ${DB_TYPE} in
  postgresql)  
    echo "Creating user cp4baid"
    # echo "##############################################"
    # su - postgres -c "psql -v role_name=cp4baid -v role_password=$DB_PASSWORD -f ${DIR}/${ENV_NAME}/sql/general/postgresql/createRole.sql "
    
    echo "Creating odmdb(postgresql)"
    echo "##############################################"
    su - postgres -c "psql -f ${DIR}/${ENV_NAME}/sql/odm/postgresql/createODMDB.sql"
    ;;
  db2)
    su - db2inst1 -c "db2 CONNECT RESET" &>/dev/null
    echo "Creating odmdb(DB2)"
    echo "##############################################"
    su - db2inst1 -c "db2 -tvf ${DIR}/${ENV_NAME}/sql/odm/db2/createODMDB.sql" | grep -v "SQL0554N"  | grep -v "SQLSTATE=42502" | grep -v "DB21034E" | grep -v "During SQL processing it returned"
    ;;
  *)
    echo "Error:"
    echo "#####################################"
    echo "Unsupported DB type = ${DB_TYPE}"
    echo ""
    echo ""
    ;;
esac