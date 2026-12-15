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
    echo "Setup Local table space"
    echo "##############################################"
    echo "mkdir -p /pgsqldata/icndb /pgsqldata/gcddb /pgsqldata/cpe /pgsqldata/os1 /pgsqldata/os2 /pgsqldata/os3"
    mkdir -p /pgsqldata/icndb /pgsqldata/gcddb /pgsqldata/cpe /pgsqldata/os1 /pgsqldata/os2 /pgsqldata/os3 
    echo "chown -fR postgres:postgres /pgsqldata"
    chown -fR postgres:postgres /pgsqldata
    echo ""

    # echo "Creating user cp4baid"
    # echo "##############################################"
    # su - postgres -c "psql -v role_name=cp4baid -v role_password=$DB_PASSWORD -f ${DIR}/${ENV_NAME}/sql/general/postgresql/createRole.sql "
    
    echo "Creating icndb"
    echo "##############################################"
    su - postgres -c "psql -f ${DIR}/${ENV_NAME}/sql/ban/postgresql/instance01/createICNDB.sql"
    echo ""

    # echo "Creating CPE"
    # echo "##############################################"
    # su - postgres -c "psql -f ${DIR}/${ENV_NAME}/sql/fncm/postgresql/instance01/createCPE.sql"
    # echo ""
    
    echo "Creating OS1"
    echo "##############################################"
    su - postgres -c "psql -v role_name=cp4baid -v role_password=$DB_PASSWORD -f ${DIR}/${ENV_NAME}/sql/fncm/postgresql/instance01/createOS1.sql"
    echo ""
    
    # echo "Creating OS2"
    # echo "##############################################" 
    # su - postgres -c "psql -v role_name=cp4baid -v role_password=$DB_PASSWORD -f ${DIR}/${ENV_NAME}/sql/fncm/postgresql/instance01/createOS2.sql"
    # echo ""
    
    # echo "Creating OS3"
    # echo "##############################################"
    # su - postgres -c "psql -v role_name=cp4baid -v role_password=$DB_PASSWORD -f ${DIR}/${ENV_NAME}/sql/fncm/postgresql/instance01/createOS3.sql" 
    # echo ""
    
    echo "Creating gccdb"
    echo "##############################################"
    su - postgres -c "psql -f ${DIR}/${ENV_NAME}/sql/fncm/postgresql/instance01/createGCDDB.sql" 
    echo ""
    
    ;;
  db2)
    echo "Creating icndb"
    echo "##############################################"
    su - db2inst1 -c "db2 -tf ${DIR}/${ENV_NAME}/sql/ban/db2/instance01/createICNDB.sql" 2>/dev/null | grep -v "SQL0554N"  | grep -v "SQLSTATE=42502" | grep -v "DB21034E" | grep -v "During SQL processing it returned"
    echo ""
  
    # echo "Creating CPE"
    # echo "##############################################"
    # su - db2inst1 -c "db2 -tf ${DIR}/${ENV_NAME}/sql/fncm/db2/instance01/createCPE.sql" 2>/dev/null | grep -v "SQL0554N"  | grep -v "SQLSTATE=42502" | grep -v "DB21034E" | grep -v "During SQL processing it returned"
    # echo ""
    
    echo "Creating OS1"
    echo "##############################################"
    su - db2inst1 -c "db2 -tf ${DIR}/${ENV_NAME}/sql/fncm/db2/instance01/createOS1.sql" 2>/dev/null | grep -v "SQL0554N"  | grep -v "SQLSTATE=42502" | grep -v "DB21034E" | grep -v "During SQL processing it returned"
    echo ""
    
    echo "Creating OS2"
    echo "##############################################" 
    su - db2inst1 -c "db2 -tf ${DIR}/${ENV_NAME}/sql/fncm/db2/instance01/createOS2.sql" 2>/dev/null | grep -v "SQL0554N"  | grep -v "SQLSTATE=42502" | grep -v "DB21034E" | grep -v "During SQL processing it returned"
    echo ""
    
    echo "Creating OS3"
    echo "##############################################"
    su - db2inst1 -c "db2 -tf ${DIR}/${ENV_NAME}/sql/fncm/db2/instance01/createOS3.sql" 2>/dev/null | grep -v "SQL0554N"  | grep -v "SQLSTATE=42502" | grep -v "DB21034E" | grep -v "During SQL processing it returned"
    echo ""
    
    echo "Creating gccdb"
    echo "##############################################"
    su - db2inst1 -c "db2 -tf ${DIR}/${ENV_NAME}/sql/fncm/db2/instance01/createGCDDB.sql" 2>/dev/null | grep -v "SQL0554N"  | grep -v "SQLSTATE=42502" | grep -v "DB21034E" | grep -v "During SQL processing it returned"
    echo ""
    echo "DB2 Workload and Min settings"
    echo "##############################################"
    echo "db2set DB2_WORKLOAD=FILENET_CM"
    su - db2inst1 -c "db2set DB2_WORKLOAD=FILENET_CM"
    echo "db2set DB2_MINIMIZE_LISTPREFETCH=YES"
    su - db2inst1 -c "db2set DB2_MINIMIZE_LISTPREFETCH=YES"
    ;;
  *)
    echo "Error:"
    echo "#####################################"
    echo "Unsupported DB type = ${DB_TYPE}"
    echo ""
    echo ""
    ;;
esac


