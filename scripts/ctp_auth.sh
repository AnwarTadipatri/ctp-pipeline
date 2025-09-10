#!/usr/bin/env bash
echo "=====   17CY AWS PRE-PROD Login   ====="
echo "=====   Authenticating.........   ====="
# aws sts get-caller-identity
auth=$(aws secretsmanager get-secret-value --secret-id $CTP_PIPELINE_SECRET --region us-east-1 --query SecretString --output text  | tr -d '",{,},:')
export AWS_ACCESS_KEY_ID=$(echo $auth | awk '{print $1}')
export AWS_SECRET_ACCESS_KEY=$(echo $auth | awk '{print $2}')
export AWS_DEFAULT_REGION=$AWS_REGION
aws sts get-caller-identity
echo "=====      Login Successful       ====="
