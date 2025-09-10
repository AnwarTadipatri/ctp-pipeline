#!/usr/bin/env bash
echo "=====   17CY AWS PROD Login   ====="
echo "=====   Authenticating.....   ====="
session_name="${CI_PROJECT_NAME}-${CI_BUILD_ID}-`date +%Y%m%d`"
sts=$(aws sts assume-role --role-arn $SERVICE_ROLE --role-session-name "$session_name" --query 'Credentials.[AccessKeyId,SecretAccessKey,SessionToken]' --output text)
export AWS_ACCESS_KEY_ID=$(echo $sts | awk '{print $1}')
export AWS_SECRET_ACCESS_KEY=$(echo $sts | awk '{print $2}')
export AWS_SESSION_TOKEN=$(echo $sts | awk '{print $3}')
aws sts get-caller-identity
echo "=====     Login Successful    ====="
