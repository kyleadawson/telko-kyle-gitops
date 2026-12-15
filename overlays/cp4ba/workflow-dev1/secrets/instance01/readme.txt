For each value, need to base64 encode
echo -n "Mysecret" | base64
#IBM Entitlement Key
#################################
echo -n "Mysecret" |base64 -w 0
Create local Secret file then sealed it.  Store sealed value in Git repo

NAMESPACE=cp4ba-workflow-dev1
APP_USER_NAME=CEAdmin
IBM_ENTITLEMENT_KEY=<PUT_YOUR_KEY_HERE>

##########################################################
BASE64_LDAP_USERNAME=$(echo -n cn=root  | base64)
BASE64_LDAP_PASSWORD=$(echo -n ${LDAP_PASSWORD} | base64)
cat << EOF > ibm-baw-wfs-server-db-secret.yaml
apiVersion: v1
kind: Secret
metadata:
  name: ibm-baw-wfs-server-db-secret
  namespace: "${NAMESPACE}"
data:
  dbUser: "${BASE64_LDAP_USERNAME}"
  password: "${BASE64_LDAP_PASSWORD}"
EOF
kubeseal -f ibm-baw-wfs-server-db-secret.yaml -w ibm-baw-wfs-server-db-secret-sealed.yaml

##########################################################
BASE64_DB_USERNAME=$(echo -n db2inst1 | base64)
#BASE64_DB_USERNAME=$(echo -n postgres | base64)
BASE64_DB_PASSWORD=$(echo -n ${DB_PASSWORD} | base64)
cat << EOF > bas-admin-db2-secret.yaml
apiVersion: v1
kind: Secret
metadata:
  name: bas-admin-db2-secret
  namespace: "${NAMESPACE}"
data:
  dbUsername: "${BASE64_DB_USERNAME}"
  dbPassword: "${BASE64_DB_PASSWORD}"
EOF
kubeseal -f bas-admin-db2-secret.yaml -w bas-admin-db2-secret-sealed.yaml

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
#BASE64_DB_USERNAME=$(echo -n postgres | base64)
BASE64_APP_USER_NAME=$(echo -n ${APP_USER_NAME} | base64)
BASE64_DB_PASSWORD=$(echo -n ${DB_PASSWORD} | base64)
cat << EOF > ibm-ban-db2-secret.yaml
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
kubeseal -f ibm-ban-db2-secret.yaml -w ibm-ban-db2-secret-sealed.yaml  


##########################################################
BASE64_DB_USERNAME=$(echo -n db2inst1 | base64)
#BASE64_DB_USERNAME=$(echo -n postgres | base64)
BASE64_APP_USER_NAME=$(echo -n ${APP_USER_NAME} | base64)
BASE64_DB_PASSWORD=$(echo -n ${DB_PASSWORD} | base64)
cat << EOF > ibm-fncm-db2-secret.yaml 
apiVersion: v1
kind: Secret
metadata:
  name: ibm-fncm-postgres-secret
  namespace: "${NAMESPACE}"
data:
  gcdDBUsername: "${BASE64_DB_USERNAME}" 
  gcdDBPassword: "${BASE64_DB_PASSWORD}" 
  cpeDBUsername: "${BASE64_DB_USERNAME}" 
  cpeDBPassword: "${BASE64_DB_PASSWORD}" 
  bawtosDBUsername: "${BASE64_DB_USERNAME}" 
  bawtosDBPassword: "${BASE64_DB_PASSWORD}" 
  bawdosDBUsername: "${BASE64_DB_USERNAME}" 
  bawdosDBPassword: "${BASE64_DB_PASSWORD}" 
  bawdocsDBUsername: "${BASE64_DB_USERNAME}" 
  bawdocsDBPassword: "${BASE64_DB_PASSWORD}" 
  appLoginUsername: "${BASE64_APP_USER_NAME}" 
  appLoginPassword: "${BASE64_DB_PASSWORD}" 
  ltpaPassword: "${BASE64_DB_PASSWORD}"
  keystorePassword: "${BASE64_DB_PASSWORD}"
EOF
kubeseal -f ibm-fncm-db2-secret.yaml -w ibm-fncm-db2-secret-sealed.yaml  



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