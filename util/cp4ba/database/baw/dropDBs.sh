#!/bin/bash
############################################################
#Author           : Kyle Dawson
#Author email     : Kyle.Dawson@us.ibm.com
#Original Date    : 2024-12-03
############################################################
#  This will drop DB2 Database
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
        ENV_NAME=dev1
fi
DB_TYPE=${2}
if [[ -z "${DB_TYPE}" ]]; then
        DB_TYPE=db2
fi
DB_TYPE=$(echo "${DB_TYPE}" | tr '[:upper:]' '[:lower:]' )
case ${DB_TYPE} in
  postgresql)
        echo "Restarting postgresql Instances"
        systemctl restart postgresql.service
        sleep 5
        echo "Dropping icndb1"
        echo "##############################################"
        su - postgres -c "dropdb icndb1"
        echo "Dropping basdb"
        echo "##############################################"
        su - postgres -c "dropdb basdb"        
        echo "Dropping bawdb"
        echo "##############################################"
        su - postgres -c "dropdb bawdb"
        echo "Dropping bawdos"
        echo "##############################################"
        su - postgres -c "dropdb bawdos"
        echo "Dropping bawdocs"
        echo "##############################################"
        su - postgres -c "dropdb bawdocs"
        echo "Dropping bawtos"
        echo "##############################################"
        su - postgres -c "dropdb bawtos"
        echo "Dropping gcddb1"
        echo "##############################################"
        su - postgres -c "dropdb gcddb1"
        echo "Dropping all tablespaces"
        echo "##############################################"
        su - postgres -c "psql -f ${DIR}/${ENV_NAME}/sql/general/postgresql/dropTablespace.sql"
        ;;
    db2)
        printf "\nRestarting DB2 Instances\n"
        su - db2inst1 -c "db2stop force;db2start"
        printf "\nDropping icndb1\n"
        echo "##############################################"
        su - db2inst1 -c "db2 drop db icndb1" 2>/dev/null
        printf  "\nDropping bawdb\n"
        echo "##############################################"
        su - db2inst1 -c "db2 drop db bawdb" 2>/dev/null
        printf "\nDropping bawdos\n"
        echo "##############################################"
        su - db2inst1 -c "db2 drop db bawdos" 2>/dev/null
        printf "\nDropping bawdocs\n"
        echo "##############################################"
        su - db2inst1 -c "db2 drop db bawdocs" 2>/dev/null
        printf "\nDropping bawtos\n"
        echo "##############################################"
        su - db2inst1 -c "db2 drop db bawtos" 2>/dev/null
        printf "\nDropping gcddb1\n"
        echo "##############################################"
        su - db2inst1 -c "db2 drop db gcddb1" 2>/dev/null
        printf "\nDropping BASDB\n"
        echo "##############################################"
        su - db2inst1 -c "db2 drop db BASDB" 2>/dev/null
        ;;
  *)
        echo "Error:"
        echo "#####################################"
        echo "Unsupported DB type = ${DB_TYPE}"
        echo ""
        echo ""
        ;;
esac