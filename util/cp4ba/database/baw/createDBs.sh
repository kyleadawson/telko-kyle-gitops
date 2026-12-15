#!/bin/bash
############################################################
#Author           : Kyle Dawson
#Author email     : Kyle.Dawson@us.ibm.com
#Original Date    : 2024-12-03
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
    echo "Setup Local table space"
    echo "##############################################"
    echo "mkdir -p /pgsqldata/icndb1 /pgsqldata/bawdb /pgsqldata/bawdocs /pgsqldata/bawdos /pgsqldata/bawtos /pgsqldata/basdb /pgsqldata/gcddb1"
    mkdir -p /pgsqldata/icndb1 /pgsqldata/bawdb /pgsqldata/bawdocs /pgsqldata/bawdos /pgsqldata/bawtos /pgsqldata/basdb /pgsqldata/gcddb1
    echo "chown -fR postgres:postgres /pgsqldata"
    chown -fR postgres:postgres /pgsqldata
    echo ""
    echo "Creating icndb1"
    echo "##############################################"
    su - postgres -c "psql -f ${DIR}/${ENV_NAME}/sql/ban/postgresql/instance01/createICNDB.sql"
    echo ""
    echo "Creating bawdb"
    echo "##############################################"
    su - postgres -c "psql -f ${DIR}/${ENV_NAME}/sql/baw-std/postgresql/instance01/create_baw_db_instance1_for_baw.sql"
    echo ""
    echo "Creating bawdocs"
    echo "##############################################"
    su - postgres -c "psql -f ${DIR}/${ENV_NAME}/sql/fncm/postgresql/instance01/createBAWDOCS.sql"
    echo ""
    echo "Creating bawdos"
    echo "##############################################"
    su - postgres -c "psql -f ${DIR}/${ENV_NAME}/sql/fncm/postgresql/instance01/createBAWDOS.sql"
    echo ""
    echo "Creating bawtos"
    echo "##############################################"
    su - postgres -c "psql -f ${DIR}/${ENV_NAME}/sql/fncm/postgresql/instance01/createBAWTOS.sql"
    echo ""
    echo "Creating gccdb1"
    echo "##############################################"
    su - postgres -c "psql -f ${DIR}/${ENV_NAME}/sql/fncm/postgresql/instance01/createGCDDB.sql"
    echo ""
    echo "Creating basdb"
    echo "##############################################"
    su - postgres -c "psql -f ${DIR}/${ENV_NAME}/sql/bas/postgresql/instance01/create_bas_studio_db.sql"
    echo ""
    ;;
  db2)
    echo "Creating icndb1"
    echo "##############################################"
    su - db2inst1 -c "db2 -tf ${DIR}/${ENV_NAME}/sql/ban/db2/instance01/createICNDB.sql" 2>/dev/null | grep -v "SQL0554N"  | grep -v "SQLSTATE=42502" | grep -v "DB21034E" | grep -v "During SQL processing it returned"
    echo "Creating bawdb"
    echo "##############################################"
    su - db2inst1 -c "db2 -tf ${DIR}/${ENV_NAME}/sql/baw-std/db2/instance01/create_baw_db.sql" 2>/dev/null | grep -v "SQL0554N"  | grep -v "SQLSTATE=42502" | grep -v "DB21034E" | grep -v "During SQL processing it returned"
    echo "Creating bawdocs"
    echo "##############################################"
    su - db2inst1 -c "db2 -tf ${DIR}/${ENV_NAME}/sql/fncm/db2/instance01/createBAWDOCS.sql" 2>/dev/null | grep -v "SQL0554N"  | grep -v "SQLSTATE=42502" | grep -v "DB21034E" | grep -v "During SQL processing it returned"
    echo "Creating bawdos"
    echo "##############################################"
    su - db2inst1 -c "db2 -tf ${DIR}/${ENV_NAME}/sql/fncm/db2/instance01/createBAWDOS.sql" 2>/dev/null | grep -v "SQL0554N"  | grep -v "SQLSTATE=42502" | grep -v "DB21034E" | grep -v "During SQL processing it returned"
    echo "Creating bawtos"
    echo "##############################################"
    su - db2inst1 -c "db2 -tf ${DIR}/${ENV_NAME}/sql/fncm/db2/instance01/createBAWTOS.sql" 2>/dev/null | grep -v "SQL0554N"  | grep -v "SQLSTATE=42502" | grep -v "DB21034E" | grep -v "During SQL processing it returned"
    echo "Creating gccdb1"
    echo "##############################################"
    su - db2inst1 -c "db2 -tf ${DIR}/${ENV_NAME}/sql/fncm/db2/instance01/createGCDDB.sql" 2>/dev/null | grep -v "SQL0554N"  | grep -v "SQLSTATE=42502" | grep -v "DB21034E" | grep -v "During SQL processing it returned"
    echo "Creating basdb"
    echo "##############################################"
    su - db2inst1 -c "db2 -tf ${DIR}/${ENV_NAME}/sql/bas/db2/instance01/create_bas_studio_db.sql" 2>/dev/null | grep -v "SQL0554N"  | grep -v "SQLSTATE=42502" | grep -v "DB21034E" | grep -v "During SQL processing it returned"
    ;;
  *)
    echo "Error:"
    echo "#####################################"
    echo "Unsupported DB type = ${DB_TYPE}"
    echo ""
    echo ""
    ;;
esac
