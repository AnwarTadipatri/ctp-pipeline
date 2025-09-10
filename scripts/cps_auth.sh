#!/usr/bin/env bash

echo ""
echo "             CCCCCCCCCCC       TTTTTTTTTTTTTTTTTTTTT     PPPPPPPPPPPPPPPP"
echo "          CCCCCCCCCCCCCCCC     TTTTTTTTTTTTTTTTTTTTT      PPPPPPPPPPPPPPPPP"
echo "        CCCCCC        CCCCCC           TTTTT              PPPPP        PPPPP"
echo "       CCCCC           CCCCC           TTTTT              PPPPP        PPPPP"
echo "      CCCCC                            TTTTT              PPPPP        PPPPP"
echo "      CCCCC                            TTTTT              PPPPP       PPPPP"
echo "      CCCCC                            TTTTT              PPPPPPPPPPPPPPPP"
echo "      CCCCC                            TTTTT              PPPPPPPPPPPPP"
echo "       CCCCC           CCCCC           TTTTT              PPPPP"
echo "        CCCCCC        CCCCCC           TTTTT              PPPPP"
echo "          CCCCCCCCCCCCCCCCC            TTTTT              PPPPP"
echo "             CCCCCCCCCCC               TTTTT              PPPPP"
echo ""
echo "     You are using CTP's Centralized DevOps Pipeline Auth Method for any pipeline related "
echo "     issues please understand the error before reaching out to ConnectedSamurais@toyota.com"
echo "     --------------------------------------------------------------------------------------"
echo ""
echo ""

echo "=====   17CY AWS PRE-PROD Login   ====="
echo "=====   Authenticating.........   ====="
# aws sts get-caller-identity
auth=$(aws secretsmanager get-secret-value --secret-id $CTP_PIPELINE_SECRET --region us-east-1 --query SecretString --output text  | tr -d '",{,},:')
export AWS_ACCESS_KEY_ID=$(echo $auth | awk '{print $1}')
export AWS_SECRET_ACCESS_KEY=$(echo $auth | awk '{print $2}')
export AWS_DEFAULT_REGION=$AWS_REGION
# aws sts get-caller-identity
echo "=====      Login Successful       ====="


echo "=====   $AWS_ACCOUNT_ID Account Login   ====="
echo "=====   Authenticating.....   ====="
session_name="${CI_PROJECT_NAME}-${CI_BUILD_ID}-`date +%Y%m%d`"
sts=$(aws sts assume-role --role-arn $SERVICE_ROLE --role-session-name "$session_name" --query 'Credentials.[AccessKeyId,SecretAccessKey,SessionToken]' --output text)
export AWS_ACCESS_KEY_ID=$(echo $sts | awk '{print $1}')
export AWS_SECRET_ACCESS_KEY=$(echo $sts | awk '{print $2}')
export AWS_SESSION_TOKEN=$(echo $sts | awk '{print $3}')
aws sts get-caller-identity
auth=$(aws secretsmanager get-secret-value --secret-id $CPS_PIPELINE_SECRET --region $AWS_REGION --query SecretString --output text  | tr -d '",{,},' | sed -r 's/:+/ /g')
export AWS_ACCESS_KEY_ID=$(echo $auth | awk '{print $1}')
export AWS_SECRET_ACCESS_KEY=$(echo $auth | awk '{print $2}')
export AWS_DEFAULT_REGION=$AWS_REGION
unset AWS_SESSION_TOKEN
aws sts get-caller-identity
mkdir -p ~/.aws
touch ~/.aws/config
touch ~/.aws/credentials
echo [ct_ccpa_${STAGE}_serverless] > ~/.aws/credentials
echo aws_access_key_id = $(echo $auth | awk '{print $1}') >> ~/.aws/credentials
echo aws_secret_access_key = $(echo $auth | awk '{print $2}') >> ~/.aws/credentials
export AWS_PROFILE=ct_ccpa_${STAGE}_serverless
echo "=====     Login Successful    ====="
