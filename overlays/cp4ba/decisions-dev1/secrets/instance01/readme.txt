For each value, need to base64 encode
echo -n "Mysecret" | base64
#IBM Entitlement Key
#################################
echo -n "Mysecret" |base64 -w 0
Create local Secret file then sealed it.  Store sealed value in Git repo

NAMESPACE=cp4ba-decisions-dev1
IBM_ENTITLEMENT_KEY=<PUT_YOUR_KEY_HERE>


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
BASE64_DB_PASSWORD=$(echo -n ${DB_PASSWORD} | base64)
cat << EOF > cp4ba-odm-database-secret.yaml
apiVersion: v1
kind: Secret
metadata:
  name: cp4ba-odm-database-secret
  namespace: "${NAMESPACE}"
data:
  db-user: "${BASE64_DB_USERNAME}"
  db-password: "${BASE64_DB_PASSWORD}"
EOF
kubeseal -f cp4ba-odm-database-secret.yaml -w cp4ba-odm-database-secret-sealed.yaml  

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
