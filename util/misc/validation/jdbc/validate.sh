#!/bin/bash
############################################################
#Author           : Kyle Dawson
#Author email     : Kyle.Dawson@us.ibm.com
#Original Date    : 2025-03-11
############################################################
#
DIR="$( cd "$( dirname "$0" )" && pwd )"
TRUST_STORE_FILE=${DIR}/truststore.jks
TRUST_STORE_PASSWORD="123456"    
ver=1.12.0
#wget https://repo1.maven.org/maven2/sqlline/sqlline/$ver/sqlline-$ver-jar-with-dependencies.jar


preReq()
{
    FOUND_JAVA=`which java | grep -c java`
    if [ ${FOUND_JAVA} -ne "1" ]; then
        echo "Missing Java, installing now"
        if [ "$EUID" -ne 0 ] ; then
            echo "Please run as root!!!!!!"
            echo "Exiting Script!!!!!!!"
            exit 99
        fi
        yum -y install java
    fi
}
preReq
if [ "${1}" == "--help"  ]; then
    echo "validate-db.sh [dbtype] [username] [password] [host] [dbname] [UseSSL] [port]"
    echo "example:"
    echo "          validate-db.sh db2 db2inst1 mypassword myhost.com ODM No 50000"
    exit 0
fi

arumentsPassed=$(echo "$@" | awk '{print NF}')
if [ "${arumentsPassed}"  -ne 7  ]; then
    read -e -p "What database do you want to validate? " -i "db2" DB_TYPE
    read -e -p "Database username: " -i "db2inst1" USERNAME
    read -e -p "Database password: " -i "" PASSWORD
    read -e -p "Database Host: " -i "localhost" DB_HOST
    read -e -p "Database Name: " -i "ODMDB" DB_NAME
    read -e -p "Use SSL: " -i "No" SSL_CONNECTION
    read -e -p "Database Port: " -i "50000" DB_PORT
else
    DB_TYPE="${1}"
    USERNAME="${2}"
    PASSWORD="${3}"
    DB_HOST="${4}"
    DB_NAME="${5}"
    DB_PORT="${6}"
    SSL_CONNECTION="${7}"
fi

case ${DB_TYPE} in
        db2|DB2)
            DB_URL=jdbc:db2://${DB_HOST}:${DB_PORT}/${DB_NAME}
            CLASSPATH=${DIR}/jars/db2/db2jcc4.jar:${DIR}/jars/db2/db2jcc_license_cu.jar
            JDBC_DRIVER=com.ibm.db2.jcc.DB2Driver
            ;; 
        oracle|ORACLE)
            DB_URL=jdbc:oracle:thin:@//${DB_HOST}:${DB_PORT}/${DB_NAME}
            CLASSPATH=${DIR}/jars/oracle/ojdbc11.jar
            JDBC_DRIVER=oracle.jdbc.OracleDriver
            ;; 
        postgresql|POSTGRESQL|postgres)
            DB_URL=jdbc:postgresql://${DB_HOST}:${DB_PORT}/${DB_NAME}
            CLASSPATH=${DIR}/jars/postgresql/postgresql-42.7.5.jar
            JDBC_DRIVER=org.postgresql.Driver
            ;;                                                
        *)
            echo "Invalid Database type. Only supported option is db2/oracle. "
            exit 1
            ;;
esac

case ${SSL_CONNECTION} in
        y|Y|YES|yes|Yes)                    
            echo "Setting up temp truststore."
            rm -fR ${TRUST_STORE_FILE}
            read -e -p "Debug SSL: " -i "No" SSL_DEBUG_CONNECTION
            case ${SSL_DEBUG_CONNECTION} in
                    y|Y|YES|yes|Yes)
                        #SSL_CLI="-Djavax.net.debug=ssl:hanshake:verbose:keymanger:trustmanger"
                        SSL_CLI="-Djavax.net.debug=all"
                        ;;
                    *) echo "*******ssl debug off**********"
                        ;;
            esac
            DB_URL="${DB_URL}:sslConnection=true;sslTrustStoreLocation=${TRUST_STORE_FILE};sslTrustStorePassword=${TRUST_STORE_PASSWORD};"
            PS3='How do you want to trust the DB SSL cert?'
            select SSL_CERT_TYPE in "Use my Trust Cert File" "Retrieve Cert from DB Server" 
            do
                case ${REPLY} in
                        1) 
                            read -e -p "Your Trusted Cert Chain File Location: " -i "/tmp/mycertchain.crt" CERT_FILE
                            keytool -import \
                                -noprompt \
                                -trustcacerts \
                                -alias ${DB_HOST} \
                                -file ${CERT_FILE} \
                                -keystore ${TRUST_STORE_FILE} \
                                -storepass ${TRUST_STORE_PASSWORD} \
                                -storetype JKS

                            break
                            ;;
                        2)
                            rm -fR ${DIR}/jdbc-ssl-${DB_HOST}.cert
                            keytool -printcert -sslserver ${DB_HOST}:${DB_PORT} -rfc > ${DIR}/jdbc-ssl-${DB_HOST}.cert
                            echo "Downloaded DB SSL Cert - ${DIR}/jdbc-ssl-${DB_HOST}.cert"
                            keytool -import \
                                -noprompt \
                                -trustcacerts \
                                -alias ${DB_HOST} \
                                -file ${DIR}/jdbc-ssl-${DB_HOST}.cert \
                                -keystore ${TRUST_STORE_FILE} \
                                -storepass ${TRUST_STORE_PASSWORD} \
                                -storetype JKS
                            dos2unix ${DIR}/jdbc-ssl-${DB_HOST}.cert
                            break
                            ;;
                        *) echo "Please pick from the number list. "
                            ;;
                esac
            done
            ;;
        *)
            SSL_CLI=""
            ;;
esac
echo "Testing connection with sql to get current date from database."
echo "##############################################################"
echo ""
echo ""
echo "DB_URL=${DB_URL}"
echo "SSL_CLI=${SSL_CLI}"
java ${SSL_CLI} -cp ${CLASSPATH}:${DIR}/jars/sqlline-$ver-jar-with-dependencies.jar sqlline.SqlLine \
  -u ${DB_URL} \
  -n ${USERNAME} \
  -p ${PASSWORD} \
  -d ${JDBC_DRIVER} \
   --run=${DIR}/test.sql
