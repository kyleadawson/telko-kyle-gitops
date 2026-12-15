#!/bin/bash
############################################################
#Author           : Kyle Dawson
#Author email     : Kyle.Dawson@us.ibm.com
#Original Date    : 2023-09-22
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
        # echo "Dropping cpe"
        # echo "##############################################"
        # su - postgres -c "dropdb cpe"
        echo "Dropping icndb"
        echo "##############################################"
        su - postgres -c "dropdb icndb"
        echo "Dropping os1"
        echo "##############################################"
        su - postgres -c "dropdb os1"
        # echo "Dropping os2"
        # echo "##############################################"
        # su - postgres -c "dropdb os2"
        # echo "Dropping os3"
        # echo "##############################################"
        # su - postgres -c "dropdb os3"
        echo "Dropping gcddb"
        echo "##############################################"
        su - postgres -c "dropdb gcddb"
        echo "Dropping all tablespaces"
        echo "##############################################"
        su - postgres -c "psql -f ${DIR}/${ENV_NAME}/sql/general/postgresql/dropTablespace.sql"
        ;;
    db2)
        echo "Restarting DB2 Instances"
        su - db2inst1 -c "db2stop force;db2start"
        echo "Dropping icndb"
        echo "##############################################"
        su - db2inst1 -c "db2 drop database icndb" 2>/dev/null
        echo "Dropping os1"
        echo "##############################################"
        su - db2inst1 -c "db2 drop db os1" 2>/dev/null
        echo "Dropping os2"
        echo "##############################################"
        su - db2inst1 -c "db2 drop db os2" 2>/dev/null
        echo "Dropping os3"
        echo "##############################################"
        su - db2inst1 -c "db2 drop db os3" 2>/dev/null
        echo "Dropping gcddb"
        echo "##############################################"
        su - db2inst1 -c "db2 drop db gcddb" 2>/dev/null
    ;;
  *)
        echo "Error:"
        echo "#####################################"
        echo "Unsupported DB type = ${DB_TYPE}"
        echo ""
        echo ""
        ;;
esac


