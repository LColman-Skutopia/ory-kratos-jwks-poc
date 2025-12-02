#!/bin/sh
EMAIL=${EMAIL:="alice@example.com"}
PASSWORD=${PASSWORD:="S3crEtPass"}

ORY_HOST=${ORY_HOST:="localhost:4433"}
DEBUG=${DEBUG:="0"}
if [ "${DEBUG}" == "1" ] || [ "${DEBUG}" == "true" ] || [ "${DEBUG}" == "TRUE" ]; then
  DEBUG="1"
fi

COOKIE_JAR=$(mktemp)
trap "rm -f $COOKIE_JAR" EXIT
if [ "${DEBUG}" == "1" ]; then
  echo Created temporary cookie jar at $COOKIE_JAR 1>&2
fi

JSON="application/json"

# Step 1: Get flow (save cookies)
FLOW_RESPONSE=$(curl -s -X GET http://${ORY_HOST}/self-service/registration/browser \
  -H "Accept: ${JSON}" \
  -c "$COOKIE_JAR")
if [[ $? -ne 0 ]]; then
  echo "Error: Failed to initiate registration flow with server: http://${ORY_HOST}/" 1>&2
  echo "Please ensure the server is running and accessible on the configured port." 1>&2
  exit 1
fi

FLOW_ID=$(echo $FLOW_RESPONSE | jq -r '.id')
CSRF_TOKEN=$(echo $FLOW_RESPONSE | jq -r '.ui.nodes[] | select(.attributes.name=="csrf_token") | .attributes.value')
if [ "${DEBUG}" == "1" ]; then
  echo "Flow Response: $FLOW_RESPONSE" 1>&2
  echo "Flow ID: $FLOW_ID" 1>&2
  echo "CSRF Token: $CSRF_TOKEN" 1>&2
fi

# Step 2: Submit registration (send cookies back)
# REGISTER_RESPONSE=$(curl -s -X POST http://${ORY_HOST}/self-service/registration?flow=${FLOW_ID} \
#   -H "Content-Type: ${JSON}" \
#   -H "Accept: ${JSON}" \
#   -b "$COOKIE_JAR" \
#   -c "$COOKIE_JAR" \
#   -d "{
#     \"method\": \"password\",
#     \"traits\": {
#       \"email\": \"${EMAIL}\"
#     },
#     \"password\": \"${PASSWORD}\",
#     \"csrf_token\": \"${CSRF_TOKEN}\"
#   }")


if [ "$(echo ${REGISTER_RESPONSE} | jq -r '.identity.state')" == "active" ]; then
  echo "User '${EMAIL}' registered successfully."
  if [ "${DEBUG}" == "1" ]; then
      echo "Response Payload:" 1>&2
      echo ${REGISTER_RESPONSE} | jq 1>&2
  fi
else
  echo "Failed to register user '${EMAIL}'." 1>&2
  echo "Response Messages:" 1>&2
  echo ${REGISTER_RESPONSE} | jq '.ui.messages' 1>&2
  exit 1
fi
