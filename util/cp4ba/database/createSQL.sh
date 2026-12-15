#!/bin/bash
############################################################
#Author           : Kyle Dawson
#Author email     : Kyle.Dawson@us.ibm.com
#Original Date    : 2025-07-29
############################################################
#  This will create Database SQL
#   Requirements:
#           
############################################################
DIR="$( cd "$( dirname "$0" )" && pwd )"
CP4BA_CASE_VERSION=${1}
if [[ -z "${CP4BA_CASE_VERSION}" ]]; then
        read -e -p "Please enter case version to use:  " -i "25.0.0"  CP4BA_CASE_VERSION
fi
DB_TYPE=${2}
if [[ -z "${DB_TYPE}" ]]; then
        read -e -p "Please enter database type to build: (db2/postgresql/oracle)  " -i "db2"  DB_TYPE
fi
CASE_TOOL_BASE=/opt/ibm/cp4ba-case/${CP4BA_CASE_VERSION}/cert-kubernetes/scripts
if [ ! -d "${CASE_TOOL_BASE}" ]; then
    ${DIR}/../case/install.sh ${CP4BA_CASE_VERSION}
fi
DB_TYPE=$(echo "${DB_TYPE}" | tr '[:upper:]' '[:lower:]' )

if [[ "${CP4BA_CASE_VERSION}" == "24.0.0" ]]; then
    PROJECT_NAME=""
    PROJECT_BASE=""
else
    PROJECT_NAME="telko"
    PROJECT_BASE="project/"
fi

case "${CP4BA_CASE_VERSION}" in
    21.*|22.*|23.*|24.*|25.*)
        ECM_NAME="fncm"
        ;;
    26.*|2[7-9].*)
        ECM_NAME="content-cortex"
        ;;
    *)
        echo "Unsupported CP4BA version: '${CP4BA_CASE_VERSION}'" >&2
        exit 1
        ;;
esac

#Source Scripts
##########################
CUR_DIR=${CASE_TOOL_BASE}
source ${CASE_TOOL_BASE}/helper/common.sh ${PROJECT_NAME}
#source DB scripts 
source ${CASE_TOOL_BASE}/helper/database-sql/${DB_TYPE}/odm/create-odm-dbscript.sh
source ${CASE_TOOL_BASE}/helper/database-sql/${DB_TYPE}/fncm/create-fncm-dbscript.sh
source ${CASE_TOOL_BASE}/helper/database-sql/${DB_TYPE}/ban/create-ban-dbscript.sh
source ${CASE_TOOL_BASE}/helper/database-sql/${DB_TYPE}/bas/create-bas-dbscript.sh
source ${CASE_TOOL_BASE}/helper/database-sql/${DB_TYPE}/baw-std/create-baw-dbscript.sh
#BAW std and authoring are same scripts
#source ${CASE_TOOL_BASE}/helper/database-sql/${DB_TYPE}/baw-authoring/create-baw-dbscript.sh
#skip, not normally used
#source ${CASE_TOOL_BASE}/helper/database-sql/${DB_TYPE}/baa/create-baa-dbscript.sh
#source ${CUR_DIR}/helper/database-sql/${DB_TYPE}/ums/create-ums-dbscript.sh
rm -fR ${CASE_TOOL_BASE}/cp4ba-prerequisites/${PROJECT_BASE}${PROJECT_NAME}/dbscript
case ${DB_TYPE} in
oracle)
      echo "Generating Oracle SQL"
      echo "#####################################"
      echo ""
      echo "ODM"
      echo "###################"
      create_odm_oracle_sql_file "<DATABASE_ID>" "<DATABASE_PASSWORD>" dbserver1
      find ${CASE_TOOL_BASE}/cp4ba-prerequisites/${PROJECT_BASE}${PROJECT_NAME}/dbscript/odm/${DB_TYPE}/dbserver1
      echo ""
      echo "FNCM"
      echo "###################"
      create_fncm_gcddb_oracle_sql_file "<DATABASE_ID>" "<DATABASE_PASSWORD>" dbserver1
      create_fncm_osdb_oracle_sql_file  "<DATABASE_ID>" "<DATABASE_PASSWORD>" dbserver1 1
      find ${CASE_TOOL_BASE}/cp4ba-prerequisites/${PROJECT_BASE}${PROJECT_NAME}/dbscript/${ECM_NAME}/${DB_TYPE}/dbserver1
      echo ""
      echo "BAN"
      echo "###################"
      create_ban_oracle_sql_file  "<DATABASE_ID>" "<DATABASE_PASSWORD>" dbserver1
      find ${CASE_TOOL_BASE}/cp4ba-prerequisites/${PROJECT_BASE}${PROJECT_NAME}/dbscript/ban/${DB_TYPE}/dbserver1
      echo ""
      echo "BAS"
      echo "###################"
      create_bas_studio_db_oracle_sql_file "<DATABASE_ID>" "<DATABASE_PASSWORD>" dbserver1    
      find ${CASE_TOOL_BASE}/cp4ba-prerequisites/${PROJECT_BASE}${PROJECT_NAME}/dbscript/bas/${DB_TYPE}/dbserver1     
      echo "" 
      echo "BAW"
      echo "###################"
      create_baw_db_oracle_sql_file  "<DATABASE_ID>" "<DATABASE_PASSWORD>" dbserver1
      mv ${CASE_TOOL_BASE}/cp4ba-prerequisites/${PROJECT_BASE}${PROJECT_NAME}/dbscript/baw-authoring ${CUR_DIR}/cp4ba-prerequisites/${PROJECT_BASE}${PROJECT_NAME}/dbscript/baw
      find ${CASE_TOOL_BASE}/cp4ba-prerequisites/${PROJECT_BASE}${PROJECT_NAME}/dbscript/baw/${DB_TYPE}/dbserver1      
      ;;
  postgresql)
      echo "Generating Postgresql SQL"
      echo "#####################################"
      echo ""
      echo "ODM"
      echo "###################"
      create_odm_postgresql_sql_file "<DATABASE_NAME>" "<DATABASE_ID>" "<DATABASE_PASSWORD>" dbserver1
      find ${CASE_TOOL_BASEmv }/cp4ba-prerequisites/${PROJECT_BASE}${PROJECT_NAME}/dbscript/odm/${DB_TYPE}/dbserver1
      echo ""
      echo "FNCM"
      echo "###################"
      create_fncm_gcddb_postgresql_sql_file "<DATABASE_NAME>" "<DATABASE_ID>" "<DATABASE_PASSWORD>" dbserver1
      create_fncm_osdb_postgresql_sql_file "<DATABASE_NAME>" "<DATABASE_ID>" "<DATABASE_PASSWORD>" dbserver1 1
      find ${CASE_TOOL_BASE}/cp4ba-prerequisites/${PROJECT_BASE}${PROJECT_NAME}/dbscript/fncm/${DB_TYPE}/dbserver1
      echo ""
      echo "BAN"
      echo "###################"
      create_ban_postgresql_sql_file "<DATABASE_NAME>" "<DATABASE_ID>" "<DATABASE_PASSWORD>" dbserver1
      find ${CASE_TOOL_BASE}/cp4ba-prerequisites/${PROJECT_BASE}${PROJECT_NAME}/dbscript/ban/${DB_TYPE}/dbserver1
      echo ""
      echo "BAS"
      echo "###################"
      create_bas_studio_db_postgresql_sql_file "<DATABASE_NAME>" "<DATABASE_ID>" "<DATABASE_PASSWORD>" dbserver1    
      find ${CASE_TOOL_BASE}/cp4ba-prerequisites/${PROJECT_BASE}${PROJECT_NAME}/dbscript/bas/${DB_TYPE}/dbserver1     
      echo "" 
      echo "BAW"
      echo "###################"
      create_baw_db_postgresql_sql_file "<DATABASE_NAME>" "<DATABASE_ID>" "<DATABASE_PASSWORD>" dbserver1
      mv ${CASE_TOOL_BASE}/cp4ba-prerequisites/${PROJECT_BASE}${PROJECT_NAME}/dbscript/baw-authoring ${CUR_DIR}/cp4ba-prerequisites/${PROJECT_BASE}${PROJECT_NAME}/dbscript/baw
      find ${CASE_TOOL_BASE}/cp4ba-prerequisites/${PROJECT_BASE}${PROJECT_NAME}/dbscript/baw/${DB_TYPE}/dbserver1      
      ;;
  db2)
      echo "Generating DB2 SQL"
      echo "#####################################"
      echo ""
      echo "ODM"
      echo "###################"
      create_odm_db2_sql_file "<DATABASE_NAME>" "<DATABASE_ID>" dbserver1
      find ${CASE_TOOL_BASE}/cp4ba-prerequisites/${PROJECT_BASE}${PROJECT_NAME}/dbscript/odm/${DB_TYPE}/dbserver1
      echo ""
      echo "FNCM"
      echo "###################"
      create_fncm_gcddb_db2_sql_file "<DATABASE_NAME>" "<DATABASE_ID>" dbserver1
      create_fncm_osdb_db2_sql_file "<DATABASE_NAME>" "<DATABASE_ID>" dbserver1 1
      find ${CASE_TOOL_BASE}/cp4ba-prerequisites/${PROJECT_BASE}${PROJECT_NAME}/dbscript/fncm/${DB_TYPE}/dbserver1
      
      if [[ "${CP4BA_CASE_VERSION}" == "25.0.0" ]]; then
            create_fncm_gcddb_db2rds_sql_file "<DATABASE_NAME>" "<DATABASE_ID>" dbserver1-rds
            create_fncm_osdb_db2rds_sql_file "<DATABASE_NAME>" "<DATABASE_ID>" dbserver1-rds 1
            find ${CASE_TOOL_BASE}/cp4ba-prerequisites/${PROJECT_BASE}${PROJECT_NAME}/dbscript/fncm/${DB_TYPE}/dbserver1-rds
      fi

      echo ""
      echo "BAN"
      echo "###################"
      create_ban_db2_sql_file "<DATABASE_NAME>" "<DATABASE_ID>" dbserver1
      find ${CASE_TOOL_BASE}/cp4ba-prerequisites/${PROJECT_BASE}${PROJECT_NAME}/dbscript/ban/${DB_TYPE}/dbserver1
      echo ""
      echo "BAS"
      echo "###################"
      create_bas_studio_db_db2_sql_file "<DATABASE_NAME>" "<DATABASE_ID>" dbserver1
      find ${CASE_TOOL_BASE}/cp4ba-prerequisites/${PROJECT_BASE}${PROJECT_NAME}/dbscript/bas/${DB_TYPE}/dbserver1
      echo ""      
      echo "BAW"
      echo "###################"
      create_baw_db_db2_sql_file "<DATABASE_NAME>" "<DATABASE_ID>" dbserver1
      if [[ "${CP4BA_CASE_VERSION}" == "25.0.0" ]]; then
            create_baw_db_db2rds_sql_file "<DATABASE_NAME>" "<DATABASE_ID>" dbserver1-rds
      fi
      mv ${CASE_TOOL_BASE}/cp4ba-prerequisites/${PROJECT_BASE}${PROJECT_NAME}/dbscript/baw-authoring ${CUR_DIR}/cp4ba-prerequisites/${PROJECT_BASE}${PROJECT_NAME}/dbscript/baw
      find ${CASE_TOOL_BASE}/cp4ba-prerequisites/${PROJECT_BASE}${PROJECT_NAME}/dbscript/baw/${DB_TYPE}/dbserver1
      if [[ "${CP4BA_CASE_VERSION}" == "25.0.0" ]]; then
            find ${CASE_TOOL_BASE}/cp4ba-prerequisites/${PROJECT_BASE}${PROJECT_NAME}/dbscript/baw/${DB_TYPE}/dbserver1-rds 
      fi
      ;;
  *)
      echo "Error:"
      echo "#####################################"
      echo "Unsupported DB type = ${DB_TYPE}"
      echo ""
      echo ""
      ;;
 esac

           