#!/bin/bash
############################################################
#Author           : Kyle Dawson
#Author email     : Kyle.Dawson@us.ibm.com
#Original Date    : 2025-02-24
############################################################
#https://docs.redhat.com/en/documentation/red_hat_quay/3.16/html-single/use_red_hat_quay/index#use-quay-create-repo
#https://docs.redhat.com/en/documentation/red_hat_quay/3.16/html/proof_of_concept_-_deploying_red_hat_quay/index
#https://docs.redhat.com/en/documentation/red_hat_quay/3.16/html/deploying_the_red_hat_quay_operator_on_openshift_container_platform/index
#https://docs.redhat.com/en/documentation/red_hat_quay/3.16/pdf/proof_of_concept_-_deploying_red_hat_quay/Red_Hat_Quay-3.13-Proof_of_Concept_-_Deploying_Red_Hat_Quay-en-US.pdf
DIR="$( cd "$( dirname "$0" )" && pwd )"
export QUAY_NAMESPACE=quay-enterprise
export QUAY_REGISTRY=telko
export QUAY_CONFIG_BUNDLE_SECRET=quay-config-bundle-secret
export QUAY_VERSION=v3.16.0
export QUAY=/opt/rh/quay
displayConnectionInfo()
{
    printHeaderMessage "Console access Info"
    URL_HOST=$(cat ${QUAY}/config/config.yaml | grep SERVER_HOSTNAME |  awk '{print $2}')

    echo "User Name:       quayadmin"
    echo "Password :       <CreateOnFirstAccess>"
    echo "URL      :       ${BLUE_TEXT}https://${URL_HOST}${RESET_TEXT}"
    echo ""
    echo "****** Make sure to create account then disable creation via $QUAY/config/config.yaml"
    echo "       FEATURE_USER_CREATION: false"
    echo "" 
    echo ""    
    printHeaderMessage "Useful commands"
    echo "Install Path:   $QUAY"
    echo "podman attach --no-stdin quay"
    echo "podman logs -f quay"
    echo "podman ps"
    echo "service quay restart"
    echo "service quay status"
    echo ""

}
startQuay()
{
    podman run -d --replace --rm -p 80:8080 -p 443:8443  \
    --name=quay \
    -v $QUAY/config:/conf/stack:Z \
    -v $QUAY/storage:/datastorage:Z \
    registry.redhat.io/quay/quay-rhel9:${QUAY_VERSION}

}


setupQuayBootScripts()
{
    FOUND_CKCONFIG=$(chkconfig --version 2>/dev/null | grep -c version)
    if (( ${FOUND_CKCONFIG} <= 0 )); then
        echo "Missing chkconfig, installing now"
        if [ -d "/etc/init.d" ]; then
            echo "Found existing directory(/etc/init.d), making backup first"
            mv /etc/init.d /tmp/init.d.bk 
            yum install -y chkconfig > $QUAY/logs/yum-ckconfig-install.log 2>&1
            echo "Restore existing directory(/etc/init.d)"
            mv /tmp/init.d.bk/* /etc/init.d
        else
            yum install -y chkconfig > $QUAY/logs/yum-ckconfig-install.log 2>&1
        fi      
    fi
    cp ${DIR}/functions/templates/quay/quay.rhel /etc/init.d/quay
    chmod 755 /etc/init.d/quay
    echo "chkconfig --add quay"
    chkconfig --add quay
}
uninstallQuay()
{
    ############################################################
    #Remove everything 
    ############################################################
    echo "${RED_TEXT}${ICON_WARNING}Uninstalling !!!!!!!!!!!"
    read -p "Are you sure you want to destroy the ENTIRE Quay Instance? ( Enter Yes to confirm)    :  ${RESET_TEXT}" CONFIRM_DESTROY
    case ${CONFIRM_DESTROY} in
    Y|Yes|yes|YES)
        echo "Stopping pods."
        podman stop quay
        podman stop postgresql-quay
        podman stop redis
        echo "Removing file systems/configs."
        rm -fR ${QUAY}/storage/
        rm -fR ${QUAY}/postgres-quay
        rm -fR ${QUAY}/config
        echo "Removing boot scripts"
        chkconfig --del quay 2>/dev/null
        rm -fR /etc/init.d/quay
        ;;
    *)
        echo "Will NOT destroy Quay Instances, Exiting Script!!!!!!!!!!!!!!!!!!!"
        exit 1
        ;;
    esac
}
ocpInstall()
{
    rm -fR ${DIR}/functions/templates/working
    mkdir ${DIR}/functions/templates/working
    cp -fR ${DIR}/functions/templates/quay/* ${DIR}/functions/templates/working
    find ${DIR}/functions/templates/working -type f | xargs sed -i'' "s|@QUAY_NAMESPACE@|${QUAY_NAMESPACE}|g"
    find ${DIR}/functions/templates/working -type f | xargs sed -i'' "s|@QUAY_REGISTRY@|${QUAY_REGISTRY}|g"
    find ${DIR}/functions/templates/working -type f | xargs sed -i'' "s|@QUAY_CONFIG_BUNDLE_SECRET@|${QUAY_CONFIG_BUNDLE_SECRET}|g"
        
    printHeaderMessage "Create Namespace - ${QUAY_NAMESPACE}"
    oc apply -f ${DIR}/functions/templates/working/namespace.yaml

    printHeaderMessage "Install Operator"
    oc apply -f ${DIR}/functions/templates/working/operator.yaml
    sleep 15

    printHeaderMessage "Deploy Registry"
    # oc apply -f ${DIR}/functions/templates/working/config-bundle-secret.yaml
    oc apply -f ${DIR}/functions/templates/working/config-bundle-secret-ibm.yaml
    oc apply -f ${DIR}/functions/templates/working/registry.yaml

}
ocpUninstall()
{
    echo "${RED_TEXT}${ICON_WARNING}Uninstalling !!!!!!!!!!!"
    read -p "Are you sure you want to destroy the ENTIRE Quay Instance? ( Enter Yes to confirm)    :  ${RESET_TEXT}" CONFIRM_DESTROY
    case ${CONFIRM_DESTROY} in
    Y|Yes|yes|YES)
        rm -fR ${DIR}/functions/templates/working
        mkdir ${DIR}/functions/templates/working
        cp -fR ${DIR}/functions/templates/quay/* ${DIR}/functions/templates/working
        find ${DIR}/functions/templates/working -type f | xargs sed -i'' "s|@QUAY_NAMESPACE@|${QUAY_NAMESPACE}|g"
        find ${DIR}/functions/templates/working -type f | xargs sed -i'' "s|@QUAY_REGISTRY@|${QUAY_REGISTRY}|g"
        find ${DIR}/functions/templates/working -type f | xargs sed -i'' "s|@QUAY_CONFIG_BUNDLE_SECRET@|${QUAY_CONFIG_BUNDLE_SECRET}|g"
            
        printHeaderMessage "Delete Registry"
        oc delete -f ${DIR}/functions/templates/working/config-bundle-secret.yaml 2>&1 | grep -v NotFound
        oc delete -f ${DIR}/functions/templates/working/registry.yaml 2>&1 | grep -v NotFound

        printHeaderMessage "Delete Operator"
        CSV_NAME=$(oc get subscription quay-operator -n openshift-operators -o jsonpath='{.status.installedCSV}' 2>/dev/null) 
        oc delete csv ${CSV_NAME} -n openshift-operators 2>&1 | grep -v NotFound | grep -v error
        oc delete subscription quay-operator -n openshift-operators 2>&1 | grep -v NotFound | grep -v error

        printHeaderMessage "Delete Namespace -  ${QUAY_NAMESPACE}"
        oc delete -f ${DIR}/functions/templates/working/namespace.yaml 2>&1 | grep -v NotFound
        ;;
    *)
        echo "Will NOT destroy Quay Instances, Exiting Script!!!!!!!!!!!!!!!!!!!"
        exit 1
        ;;
    esac



}
ocp()
{
    case ${1} in
        --uninstall|--unInstall|--delete|--remove)
            ocpUninstall
            ;;
        --reinstall|--reInstall)
            ocpUninstall
            ocpInstall
            ;;
        *)
            ocpInstall
            ;;
    esac
  
}

installQuay()
{
    case ${1} in
        --ocp)
            ocp ${2}
            exit 0
            ;;
        --uninstall)
            uninstallQuay
            exit 0
            ;;
        --info)
            displayConnectionInfo
            exit 0
            ;;
        --restart)
            startQuay
            exit 0
            ;;
        --reinstall)
            uninstallQuay
            ;;
    esac    

    read -e -p "What is DNS Host name for this local Repo? " LOCAL_REPO_HOST
    export LOCAL_REPO_HOST=${LOCAL_REPO_HOST}
    read -e -p "What is IP for this local Repo? " LOCAL_REPO_IP
    export LOCAL_REPO_IP=${LOCAL_REPO_IP}

    echo "Installing Quay Repo now!......."
    ############################################################
    #Install core tools
    ############################################################
    yum install -y podman
    #yum module install -y container-tools
    echo "Need to login to the redhat registry that allows you to download the quay images. Please login now:"
    podman login registry.redhat.io
    mkdir -p $QUAY/logs $QUAY/config $QUAY/postgres-quay $QUAY/storage
    # chmod -fR 775  $QUAY/logs $QUAY/config $QUAY/postgres-quay $QUAY/storage
    ############################################################
    #setup postgres
    ############################################################
    setfacl -m u:26:-wx $QUAY/postgres-quay
    podman run -d --rm --name postgresql-quay \
    -e POSTGRESQL_USER=quayuser \
    -e POSTGRESQL_PASSWORD=quaypass \
    -e POSTGRESQL_DATABASE=quay \
    -e POSTGRESQL_ADMIN_PASSWORD=adminpass \
    -p 5432:5432 \
    -v $QUAY/postgres-quay:/var/lib/pgsql/data:Z \
    registry.redhat.io/rhel8/postgresql-13
    sleep 5
    podman exec -it postgresql-quay /bin/bash -c 'echo "CREATE EXTENSION IF NOT EXISTS pg_trgm" | psql -d quay -U postgres'
    # read -e -p "Postgresql done"
    ############################################################
    #setup redis
    ############################################################
    podman run -d --rm --name redis \
    -p 6379:6379 \
    -e REDIS_PASSWORD=strongpassword \
    registry.redhat.io/rhel8/redis-6:1-110
    # read -e -p "redis done"
    ############################################################
    #setup quay config files
    ############################################################
    echo "BUILDLOGS_REDIS:
    host: ${LOCAL_REPO_HOST}
    password: strongpassword
    port: 6379
CREATE_NAMESPACE_ON_PUSH: true
DATABASE_SECRET_KEY: a8c2744b-7004-4af2-bcee-e417e7bdd235
DB_URI: postgresql://quayuser:quaypass@${LOCAL_REPO_HOST}:5432/quay
DISTRIBUTED_STORAGE_CONFIG:
    default:
        - LocalStorage
        - storage_path: /datastorage/registry
DISTRIBUTED_STORAGE_DEFAULT_LOCATIONS: []
DISTRIBUTED_STORAGE_PREFERENCE:
    - default
FEATURE_MAILING: false
FEATURE_USER_CREATION: true
FEATURE_ASSIGN_OAUTH_TOKEN: true
SECRET_KEY: e9bd34f4-900c-436a-979e-7530e5d74ac8
SERVER_HOSTNAME: ${LOCAL_REPO_HOST}
PREFERRED_URL_SCHEME: https
SETUP_COMPLETE: true
SUPER_USERS:
- quayadmin
FEATURE_GENERAL_OCI_SUPPORT: true
USER_EVENTS_REDIS:
    host: ${LOCAL_REPO_HOST}
    password: strongpassword
    port: 6379" > $QUAY/config/config.yaml
# chmod 775 $QUAY/config/config.yaml

    ############################################################
    #setup quay ssl files
    ############################################################
    cd $QUAY/config
    echo "[req]
default_bits=2048
encrypt_key=no
default_md=sha256
distinguished_name=req_subj
prompt = no
[req_distinguished_name]
organizationName = ibm-tel
commonName = ${LOCAL_REPO_HOST}
[req_subj]
commonName="${LOCAL_REPO_HOST}"
emailAddress="kyle.dawson@us.ibm.com"
countryName="US"
stateOrProvinceName="NY"
localityName="New York"
organizationName="IBM"
organizationalUnitName="TEL"" >  $QUAY/config/root-req.conf 

    # chmod 775 $QUAY/config/root-req.conf 
    openssl genrsa -out rootCA.key 2048
    openssl req -x509 -new -config root-req.conf  -nodes -key rootCA.key -sha256 -days 1024 -out rootCA.pem
    openssl genrsa -out ssl.key 2048
    openssl req -new -config root-req.conf  -key ssl.key -out ssl.csr
    echo "[req]
req_extensions = v3_req
distinguished_name = req_distinguished_name
prompt = no
[req_distinguished_name]
[ v3_req ]
basicConstraints = CA:FALSE
keyUsage = nonRepudiation, digitalSignature, keyEncipherment
subjectAltName = @alt_names
[alt_names]
DNS.1 = ${LOCAL_REPO_HOST}
IP.1 = ${LOCAL_REPO_IP}" > $QUAY/config/openssl.cnf

    openssl x509 -req -in ssl.csr -CA rootCA.pem -CAkey rootCA.key -CAcreateserial -out ssl.cert -days 356 -extensions v3_req -extfile openssl.cnf

    ############################################################
    #setup quay
    ############################################################
    chmod -fR 775 $QUAY
    setfacl -m u:1001:-wx $QUAY/storage
    startQuay
    setupQuayBootScripts
    displayConnectionInfo
}

