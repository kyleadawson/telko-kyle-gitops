#!/bin/bash
############################################################
#Author           : Kyle Dawson
#Author email     : Kyle.Dawson@us.ibm.com
#Original Date    : 2025-05-29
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

echo "Creating icndb"
echo "##############################################"
su - db2inst1 -c "db2 -tf ${DIR}/${ENV_NAME}/sql/ban/db2/instance01/createICNDB.sql" 2>/dev/null | grep -v "SQL0554N"  | grep -v "SQLSTATE=42502" | grep -v "DB21034E" | grep -v "During SQL processing it returned"
echo "Creating OS1"
echo "##############################################"
su - db2inst1 -c "db2 -tf ${DIR}/${ENV_NAME}/sql/fncm/db2/instance01/createOS1DB.sql" 2>/dev/null | grep -v "SQL0554N"  | grep -v "SQLSTATE=42502" | grep -v "DB21034E" | grep -v "During SQL processing it returned"
echo "Creating DEVOS1"
echo "##############################################"
su - db2inst1 -c "db2 -tf ${DIR}/${ENV_NAME}/sql/fncm/db2/instance01/createDEVOS1.sql" 2>/dev/null | grep -v "SQL0554N"  | grep -v "SQLSTATE=42502" | grep -v "DB21034E" | grep -v "During SQL processing it returned"
echo "Creating AEOS"
echo "##############################################"
su - db2inst1 -c "db2 -tf ${DIR}/${ENV_NAME}/sql/fncm/db2/instance01/createAEOS.sql" 2>/dev/null | grep -v "SQL0554N"  | grep -v "SQLSTATE=42502" | grep -v "DB21034E" | grep -v "During SQL processing it returned"
echo "Creating gccdb"
echo "##############################################"
su - db2inst1 -c "db2 -tf ${DIR}/${ENV_NAME}/sql/fncm/db2/instance01/createGCDDB.sql" 2>/dev/null | grep -v "SQL0554N"  | grep -v "SQLSTATE=42502" | grep -v "DB21034E" | grep -v "During SQL processing it returned"


echo "Creating basdb"
echo "##############################################"
su - db2inst1 -c "db2 -tf ${DIR}/${ENV_NAME}/sql/bas/db2/instance01/create_bas_studio_db.sql" 2>/dev/null | grep -v "SQL0554N"  | grep -v "SQLSTATE=42502" | grep -v "DB21034E" | grep -v "During SQL processing it returned"

echo "Creating AE Playback"
echo "##############################################"
su - db2inst1 -c "db2 -tf ${DIR}/${ENV_NAME}/sql/ae/db2/instance01/create_ae_playback_db.sql" 2>/dev/null | grep -v "SQL0554N"  | grep -v "SQLSTATE=42502" | grep -v "DB21034E" | grep -v "During SQL processing it returned"
echo "Creating AE Engine"
echo "##############################################"
su - db2inst1 -c "db2 -tf ${DIR}/${ENV_NAME}/sql/ae/db2/instance01/create_app_engine_db.sql" 2>/dev/null | grep -v "SQL0554N"  | grep -v "SQLSTATE=42502" | grep -v "DB21034E" | grep -v "During SQL processing it returned"



echo "Creating ADP Base"
echo "##############################################"
su - db2inst1 -c "db2 -tf ${DIR}/${ENV_NAME}/sql/adp/db2/instance01/1a_createADPBaseDB.sql" 2>/dev/null | grep -v "SQL0554N"  | grep -v "SQLSTATE=42502" | grep -v "DB21034E" | grep -v "During SQL processing it returned"
echo "Update ADP Base"
echo "##############################################"
su - db2inst1 -c "db2 -tf ${DIR}/${ENV_NAME}/sql/adp/db2/instance01/1b_grantPerms_ADPBaseDB.sql" 2>/dev/null | grep -v "SQL0554N"  | grep -v "SQLSTATE=42502" | grep -v "DB21034E" | grep -v "During SQL processing it returned"
echo "Create ADP Base Tables"  
echo "##############################################"
su - db2inst1 -c "db2 -tf ${DIR}/${ENV_NAME}/sql/adp/db2/instance01/2_createADPBaseTable.sql" 2>/dev/null | grep -v "SQL0554N"  | grep -v "SQLSTATE=42502" | grep -v "DB21034E" | grep -v "During SQL processing it returned"

echo "Create ADP Project 1"  
echo "##############################################"
su - db2inst1 -c "db2 -tf ${DIR}/${ENV_NAME}/sql/adp/db2/instance01/3a_createADPProject1_DB.sql" 2>/dev/null | grep -v "SQL0554N"  | grep -v "SQLSTATE=42502" | grep -v "DB21034E" | grep -v "During SQL processing it returned"
echo "Grant ADP Project 1 permissions"  
echo "##############################################"
su - db2inst1 -c "db2 -tf ${DIR}/${ENV_NAME}/sql/adp/db2/instance01/3b_grantPerms_ADPProject1_DB.sql" 2>/dev/null | grep -v "SQL0554N"  | grep -v "SQLSTATE=42502" | grep -v "DB21034E" | grep -v "During SQL processing it returned"
echo "Create ADP Project 1 tables"  
echo "##############################################"
su - db2inst1 -c "db2 -tf ${DIR}/${ENV_NAME}/sql/adp/db2/instance01/4_createADPProject1_Tables.sql" 2>/dev/null | grep -v "SQL0554N"  | grep -v "SQLSTATE=42502" | grep -v "DB21034E" | grep -v "During SQL processing it returned"
echo "Grant ADP Project 1 table permissions"  
echo "##############################################"
su - db2inst1 -c "db2 -tf ${DIR}/${ENV_NAME}/sql/adp/db2/instance01/5_createADPProject1_TablePerms.sql" 2>/dev/null | grep -v "SQL0554N"  | grep -v "SQLSTATE=42502" | grep -v "DB21034E" | grep -v "During SQL processing it returned"
echo "Insert ADP Project 1"  
echo "##############################################"
su - db2inst1 -c "db2 -tf ${DIR}/${ENV_NAME}/sql/adp/db2/instance01/6_insertADPProject1.sql" 2>/dev/null | grep -v "SQL0554N"  | grep -v "SQLSTATE=42502" | grep -v "DB21034E" | grep -v "During SQL processing it returned"


echo "Create ADP Project 1"  
echo "##############################################"
su - db2inst1 -c "db2 -tf ${DIR}/${ENV_NAME}/sql/adp/db2/instance01/3a_createADPProject2_DB.sql" 2>/dev/null | grep -v "SQL0554N"  | grep -v "SQLSTATE=42502" | grep -v "DB21034E" | grep -v "During SQL processing it returned"
echo "Grant ADP Project 1 permissions"  
echo "##############################################"
su - db2inst1 -c "db2 -tf ${DIR}/${ENV_NAME}/sql/adp/db2/instance01/3b_grantPerms_ADPProject2_DB.sql" 2>/dev/null | grep -v "SQL0554N"  | grep -v "SQLSTATE=42502" | grep -v "DB21034E" | grep -v "During SQL processing it returned"
echo "Create ADP Project 1 tables"  
echo "##############################################"
su - db2inst1 -c "db2 -tf ${DIR}/${ENV_NAME}/sql/adp/db2/instance01/4_createADPProject2_Tables.sql" 2>/dev/null | grep -v "SQL0554N"  | grep -v "SQLSTATE=42502" | grep -v "DB21034E" | grep -v "During SQL processing it returned"
echo "Grant ADP Project 1 table permissions"  
echo "##############################################"
su - db2inst1 -c "db2 -tf ${DIR}/${ENV_NAME}/sql/adp/db2/instance01/5_createADPProject2_TablePerms.sql" 2>/dev/null | grep -v "SQL0554N"  | grep -v "SQLSTATE=42502" | grep -v "DB21034E" | grep -v "During SQL processing it returned"
echo "Insert ADP Project 1"  
echo "##############################################"
su - db2inst1 -c "db2 -tf ${DIR}/${ENV_NAME}/sql/adp/db2/instance01/6_insertADPProject2.sql" 2>/dev/null | grep -v "SQL0554N"  | grep -v "SQLSTATE=42502" | grep -v "DB21034E" | grep -v "During SQL processing it returned"
