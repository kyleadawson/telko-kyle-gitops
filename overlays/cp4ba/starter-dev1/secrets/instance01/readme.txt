For each value, need to base64 encode
echo -n "Mysecret" | base64
#IBM Entitlement Key
#################################
echo -n "Mysecret" |base64 -w 0
Create local Secret file then sealed it.  Store sealed value in Git repo

NAMESPACE=cp4ba-starter-dev1
IBM_ENTITLEMENT_KEY=<PUT_YOUR_KEY_HERE>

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
