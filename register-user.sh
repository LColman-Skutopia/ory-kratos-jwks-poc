#!/bin/sh
EMAIL=${EMAIL:="alice@example.com"}
PASSWORD=${PASSWORD:="S3crEtPass"}

ORY_ADMIN_HOST=${ORY_ADMIN_HOST:="localhost:4434"}

if [ -z "${EXTERNAL_ID}" ]; then
  echo "Error: EXTERNAL_ID environment variable must be set." 1>&2
  exit 1
fi
if [ -z "${BCRYPT_HASH}" ]; then
  echo "Error: BCRYPT_HASH environment variable must be set." 1>&2
  exit 1
fi

DEBUG=${DEBUG:="0"}
if [ "${DEBUG}" == "1" ] || [ "${DEBUG}" == "true" ] || [ "${DEBUG}" == "TRUE" ]; then
  DEBUG="1"
fi

JSON="application/json"

REGISTER_RESPONSE=$(curl -s -X PATCH "http://${ORY_ADMIN_HOST}/admin/identities" \
  -H "Content-Type: ${JSON}" \
  -H "Accept: ${JSON}" \
  -d "{
    \"identities\": [
      {
        \"patch_id\": \"${EXTERNAL_ID}\",
        \"create\": {
          \"external_id\": \"${EXTERNAL_ID}\",
          \"traits\": {
            \"email\": \"${EMAIL}\"
          },
          \"verifiable_addresses\": [
            {
              \"value\": \"${EMAIL}\",
              \"verified\": true,
              \"via\": \"email\",
              \"status\": \"completed\"
            }
          ],
          \"credentials\": {
            \"password\": {
              \"config\": {
                \"hashed_password\": \"${BCRYPT_HASH}\"
              }
            }
          },
          \"state\": \"active\"
        }
      }
    ]
  }")

if [[ $? -ne 0 ]]; then
  echo "Error: Failed to create user via admin API: http://${ORY_ADMIN_HOST}/" 1>&2
  echo "Please ensure Kratos is running and accessible on the configured port." 1>&2
  exit 1
fi

# Check if the response contains an identity with the expected external_id
CREATED_EXTERNAL_ID=$(echo ${REGISTER_RESPONSE} | jq -r '.identities[0].external_id // empty')

if [ -n "${CREATED_EXTERNAL_ID}" ] && [ "${CREATED_EXTERNAL_ID}" == "${EXTERNAL_ID}" ]; then
  echo "User '${EMAIL}' created successfully with external_id: ${EXTERNAL_ID}"
  if [ "${DEBUG}" == "1" ]; then
      echo "Response Payload:" 1>&2
      echo ${REGISTER_RESPONSE} | jq 1>&2
  fi
else
  echo "Failed to create user '${EMAIL}'." 1>&2
  echo "Response:" 1>&2
  echo ${REGISTER_RESPONSE} | jq 1>&2
  exit 1
fi
