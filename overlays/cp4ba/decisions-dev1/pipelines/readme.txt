For each value, need to base64 encode
echo -n "Mysecret" | base64

#################################
Create local Secret file then sealed it.  Store sealed value in Git repo

NAMESPACE=telko-pipelines
NAME=cp4ba-decisions-dev1
GIT_HOST=github.com
GIT_ORG=<REPLACE>
GIT_PROJECT=telko-demo
GIT_USERNAME=<REPLACE>
GIT_TOKEN=<REPLACE>
IBM_ENTITLEMENT_KEY=<REPLACE>


##########################################################
BASE64_GIT_HOST=$(echo -n ${GIT_HOST}  | base64)
BASE64_GIT_ORG=$(echo -n ${GIT_ORG}  | base64)
BASE64_GIT_PROJECT=$(echo -n ${GIT_PROJECT}  | base64)
BASE64_GIT_USERNAME=$(echo -n ${GIT_USERNAME}  | base64)
BASE64_GIT_TOKEN=$(echo -n ${GIT_TOKEN}  | base64)
BASE64_IBM_ENTITLEMENT_KEY=$(echo -n ${IBM_ENTITLEMENT_KEY}  | base64  -w 0)
cat << EOF > ${NAME}-secret.yaml
apiVersion: v1
kind: Secret
metadata:
  name: "${NAME}"
  namespace: "${NAMESPACE}"
data:
  GIT_HOST: "${BASE64_GIT_HOST}"
  GIT_ORG: "${BASE64_GIT_ORG}"
  GIT_PROJECT: "${BASE64_GIT_PROJECT}"
  GIT_TOKEN: "${BASE64_GIT_TOKEN}"
  GIT_USERNAME: "${BASE64_GIT_USERNAME}"
  IBM_ENTITLEMENT_KEY: "${BASE64_IBM_ENTITLEMENT_KEY}"
EOF
kubeseal -f ${NAME}-secret.yaml -w ${NAME}-secret-sealed.yaml
