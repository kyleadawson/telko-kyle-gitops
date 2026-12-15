For each value, need to base64 encode
echo -n "Mysecret" | base64
#IBM Entitlement Key
#################################
echo -n "Mysecret" | base64 -w 0
Create local Secret file then sealed it.  Store sealed value in Git repo

NAMESPACE=cp4ba-content-dev1
APP_USER_NAME=CEAdmin
IBM_ENTITLEMENT_KEY=<YOURKEY>



##########################################################
BASE64_LDAP_USERNAME=$(echo -n cn=root  | base64)
BASE64_LDAP_PASSWORD=$(echo -n ${LDAP_PASSWORD} | base64)
cat << EOF > ldap-bind-secret.yaml
apiVersion: v1
kind: Secret
metadata:
  name: ldap-bind-secret
  namespace: "${NAMESPACE}"
data:
  ldapUsername: "${BASE64_LDAP_USERNAME}"
  ldapPassword: "${BASE64_LDAP_PASSWORD}"
EOF
kubeseal -f ldap-bind-secret.yaml -w ldap-bind-secret-sealed.yaml

##########################################################
BASE64_DB_USERNAME=$(echo -n db2inst1 | base64)
BASE64_APP_USER_NAME=$(echo -n ${APP_USER_NAME} | base64)
BASE64_DB_PASSWORD=$(echo -n ${DB_PASSWORD} | base64)
cat << EOF > ibm-ban-secret.yaml
apiVersion: v1
kind: Secret
metadata:
  name: ibm-ban-db2-secret
  namespace: "${NAMESPACE}"
data:
  appLoginUsername: "${BASE64_APP_USER_NAME}" 
  appLoginPassword: "${BASE64_DB_PASSWORD}" 
  navigatorDBUsername: "${BASE64_DB_USERNAME}" 
  navigatorDBPassword: "${BASE64_DB_PASSWORD}" 
  jMailUsername: "${BASE64_DB_USERNAME}" 
  jMailPassword: "${BASE64_DB_PASSWORD}" 
  ltpaPassword: "${BASE64_DB_PASSWORD}"
  keystorePassword: "${BASE64_DB_PASSWORD}"
EOF
kubeseal -f ibm-ban-secret.yaml -w ibm-ban-db2-secret-sealed.yaml 


##########################################################
BASE64_DB_USERNAME=$(echo -n db2inst1 | base64)
BASE64_APP_USER_NAME=$(echo -n ${APP_USER_NAME} | base64)
BASE64_DB_PASSWORD=$(echo -n ${DB_PASSWORD} | base64)
cat << EOF > ibm-fncm-secret.yaml 
apiVersion: v1
kind: Secret
metadata:
  name: ibm-fncm-db2-secret
  namespace: "${NAMESPACE}"
data:
  gcdDBUsername: "${BASE64_DB_USERNAME}" 
  gcdDBPassword: "${BASE64_DB_PASSWORD}" 
  cpeDBUsername: "${BASE64_DB_USERNAME}" 
  cpeDBPassword: "${BASE64_DB_PASSWORD}" 
  os1DBUsername: "${BASE64_DB_USERNAME}" 
  os1DBPassword: "${BASE64_DB_PASSWORD}" 
  os1DBUsername: "${BASE64_DB_USERNAME}" 
  os2DBPassword: "${BASE64_DB_PASSWORD}" 
  os3DBUsername: "${BASE64_DB_USERNAME}" 
  os3DBPassword: "${BASE64_DB_PASSWORD}"   
  appLoginUsername: "${BASE64_APP_USER_NAME}" 
  appLoginPassword: "${BASE64_DB_PASSWORD}" 
  ltpaPassword: "${BASE64_DB_PASSWORD}"
  keystorePassword: "${BASE64_DB_PASSWORD}"
EOF
kubeseal -f ibm-fncm-secret.yaml -w ibm-fncm-db2-secret-sealed.yaml  

##########################################################
###########               postgres             ###########               
##########################################################

##########################################################
BASE64_DB_USERNAME=$(echo -n postgres | base64)
BASE64_APP_USER_NAME=$(echo -n ${APP_USER_NAME} | base64)
BASE64_DB_PASSWORD=$(echo -n ${DB_PASSWORD} | base64)
cat << EOF > ibm-fncm-secret.yaml 
apiVersion: v1
kind: Secret
metadata:
  name: ibm-fncm-postgresql-secret
  namespace: "${NAMESPACE}"
data:
  gcdDBUsername: "${BASE64_DB_USERNAME}" 
  gcdDBPassword: "${BASE64_DB_PASSWORD}" 
  CPEDBUsername: "${BASE64_DB_USERNAME}" 
  CPEDBPassword: "${BASE64_DB_PASSWORD}" 
  os1DBUsername: "${BASE64_DB_USERNAME}" 
  os1DBPassword: "${BASE64_DB_PASSWORD}" 
  os2DBUsername: "${BASE64_DB_USERNAME}" 
  os2DBPassword: "${BASE64_DB_PASSWORD}" 
  os3DBUsername: "${BASE64_DB_USERNAME}" 
  os3DBPassword: "${BASE64_DB_PASSWORD}"   
  appLoginUsername: "${BASE64_APP_USER_NAME}" 
  appLoginPassword: "${BASE64_DB_PASSWORD}" 
  ltpaPassword: "${BASE64_DB_PASSWORD}"
  keystorePassword: "${BASE64_DB_PASSWORD}"
EOF
kubeseal -f ibm-fncm-secret.yaml -w ibm-fncm-postgresql-secret-sealed.yaml  

##########################################################
BASE64_DB_USERNAME=$(echo -n postgres | base64)
BASE64_APP_USER_NAME=$(echo -n ${APP_USER_NAME} | base64)
BASE64_DB_PASSWORD=$(echo -n ${DB_PASSWORD} | base64)
cat << EOF > ibm-ban-secret.yaml
apiVersion: v1
kind: Secret
metadata:
  name: ibm-ban-postgresql-secret
  namespace: "${NAMESPACE}"
data:
  appLoginUsername: "${BASE64_APP_USER_NAME}" 
  appLoginPassword: "${BASE64_DB_PASSWORD}" 
  navigatorDBUsername: "${BASE64_DB_USERNAME}" 
  navigatorDBPassword: "${BASE64_DB_PASSWORD}" 
  jMailUsername: "${BASE64_DB_USERNAME}" 
  jMailPassword: "${BASE64_DB_PASSWORD}" 
  ltpaPassword: "${BASE64_DB_PASSWORD}"
  keystorePassword: "${BASE64_DB_PASSWORD}"
EOF
kubeseal -f ibm-ban-secret.yaml -w ibm-ban-postgresql-secret-sealed.yaml  

##########################################################
BASE64_KEYSTORE_PASSWORD=$(echo -n ${DB_PASSWORD} | base64)
cat << EOF > ibm-iccsap-secret.yaml
apiVersion: v1
kind: Secret
metadata:
  name: ibm-iccsap-secret
  namespace: "${NAMESPACE}"
data:
  keystorePassword: "${BASE64_KEYSTORE_PASSWORD}" 
EOF
kubeseal -f ibm-iccsap-secret.yaml -w ibm-iccsap-secret-sealed.yaml  


##########################################################
BASE64_KEYSTORE_PASSWORD=$(echo -n ${DB_PASSWORD} | base64)
cat << EOF > ibm-ier-secret.yaml
apiVersion: v1
kind: Secret
metadata:
  name: ibm-ier-secret
  namespace: "${NAMESPACE}"
data:
  keystorePassword: "${BASE64_KEYSTORE_PASSWORD}" 
EOF
kubeseal -f ibm-ier-secret.yaml -w ibm-ier-secret-sealed.yaml  

##########################################################
BASE64_IBM_ENTITLEMENT_KEY=$(echo -n '{
  "auths": {
      "cp.icr.io": {
          "username": "cp",
          "password": "'${IBM_ENTITLEMENT_KEY}'",
          "email": "",
          "auth": ""
      }
  }
}' | base64 -w 0)
cat << EOF > ibm-entitlement-key.yaml
apiVersion: v1
kind: Secret
type: kubernetes.io/dockerconfigjson
immutable: true
metadata:
  name: ibm-entitlement-key
  namespace: "${NAMESPACE}"
data:
  .dockerconfigjson: "${BASE64_IBM_ENTITLEMENT_KEY}"
EOF
kubeseal -f ibm-entitlement-key.yaml -w ibm-entitlement-key-sealed.yaml 

# Apply all new secrets
###########################
for f in *.yaml; do
    oc apply -f "$f"
done