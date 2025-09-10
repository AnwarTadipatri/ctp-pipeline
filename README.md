# Table of Content
  - CTP Standard GitLab Pipeline
  - Digital AI (XLRelease)
  - Side Car Container
  - Additional Resources

# ctp-pipeline
This project is a product of the Horizontal Cross Functional Team (HXF Team). Any concerns or comments should be directed to ConnectedSamurais@toyota.com.

## CTP Standard GitLab Pipeline
This CTP generic GitLab Pipeline YAMLs allows application team to create and configure their Gitlab project with very minimal configuration.
It ensures certain standards in the testing, building, pipeline security, and deployment of application code into respective environments.
To setup a functional GitLab pipeline within your project, follow the simple steps below;
  - Send a request to ConnectedSamurais@toyota.com with the project url, providing the variables below;
      - AWS_ECR_REPO_NAME: "svpp/ctp-products-apigw"
      - DEV_CLUSTER_NAME: "ctp-apigw-dev-svpp-cluster"
      - DEV_SERVICE_NAME: "ctp-apigw-dev-svpp-products"
      - QA_CLUSTER_NAME: "ctp-apigw-qa-svpp-cluster"
      - QA_SERVICE_NAME: "ctp-apigw-qa-svpp-products-service"
      - STG_CLUSTER_NAME: "ctpa-ecs-svpp-stg-us-east-1-ecs-cluster"
      - STG_SERVICE_NAME: "ctpa-svpp-products-stg-us-east-1"
      - PROD_CLUSTER_NAME: "ctpa-ecs-svpp-prod-us-east-1-ecs-cluster"
      - PROD_SERVICE_NAME: "ctpa-svpp-products-prod-us-east-1"
  - HXF team will determine the compatibility of your repository.
  - If your project is out of scope, a customized pipeline will be created and hosted in this centralized repository
  - Happy DevOpsing


### Runner
The default runner dedicated to execute a job for this respective pipeline
```yaml
default:
  tags:
    - 17cyk8sjfrog
  retry:
    max: 2
    when: runner_system_failure
```

### Global Variable
Global and environment specific variables can be are declared here. All other project specific variable can be added to the respective project itself.
```yaml
variables:
  MAVEN_OPTS: "-Dhttps.protocols=TLSv1.2 -Dmaven.repo.local=$CI_PROJECT_DIR/.m2/repository -Dorg.slf4j.simpleLogger.log.org.apache.maven.cli.transfer.Slf4jMavenTransferListener=WARN -Dorg.slf4j.simpleLogger.showDateTime=true -Djava.awt.headless=true"
  MAVEN_CLI_OPTS: "-s .m2/settings.xml --batch-mode --errors --fail-at-end --show-version -DinstallAtEnd=true -DdeployAtEnd=true"
  MAVEN_REPO_KEY: libs-snapshot-local
  DEV_REGION: "us-east-1"
  QA_REGION: "us-east-2"
  STG_REGION: "us-east-1"
  PROD_REGION: "us-east-1"
  ECR_REGION_NA: "us-east-1"
  EU_DEV_REGION: "eu-central-1"
  EU_STG_REGION: "eu-central-1"
  EU_PRD_REGION: "eu-central-1"
  GIT_DEPTH: 10
  CACHE_PATH: target
  PUSH_DESTINATION: prod
  ACCOUNT_TYPE_NA: "17CY"
  ACCOUNT_TYPE_EU: "EU"
  ACCOUNT_TYPE_IN: "TKM"
  MISSING_TAG: "!!! Without commit tag there is no commitment"
  MISSING_REPO: "!!! Your Container will sink without a Registry"
  MISSING_REGION: "!!! No Region no problem, Antartica is stable"
  EU_DEV_IMAGE_NAME: "alpine-java-8-dd"
  IMAGE_NAME: "alpine-java-8-appd"
  DYNAMODB_TBL_BASENAME: "release-images-store"
  ROLLBACK: "false"
  DUAL: "false"
  TEMPLATE_REGISTRY_HOST: 'registry.gitlab.com'
  CS_ANALYZER_IMAGE: "$TEMPLATE_REGISTRY_HOST/security-products/container-scanning:5"
  IMAGE_TO_PUSH: "${CI_COMMIT_TAG}-${CI_COMMIT_SHORT_SHA}-snapshot"

.dev_variables: &dev_variables
  STAGE: dev
  AWS_ACCOUNT_ID: ${PREPROD_ACCOUNT_ID}
  AWS_REGION: ${DEV_REGION}
  CLUSTER: ${DEV_CLUSTER_NAME}
  SERVICE: ${DEV_SERVICE_NAME}
  IMAGE: "${PREPROD_ACCOUNT_ID}.dkr.ecr.us-east-1.amazonaws.com/${AWS_ECR_REPO_NAME}"
  SERVICE_ROLE: "arn:aws:iam::${PROD_ACCOUNT_ID}:role/${CI_LINK_ROLE_NAME}"

.qa_variables: &qa_variables
  STAGE: qa
  AWS_ACCOUNT_ID: ${PREPROD_ACCOUNT_ID}
  AWS_REGION: ${QA_REGION}
  CLUSTER: ${QA_CLUSTER_NAME}
  SERVICE: ${QA_SERVICE_NAME}
  IMAGE: "${PREPROD_ACCOUNT_ID}.dkr.ecr.us-east-1.amazonaws.com/${AWS_ECR_REPO_NAME}"

.stg_variables: &stg_variables
  STAGE: stg
  AWS_ACCOUNT_ID: ${PREPROD_ACCOUNT_ID}
  AWS_REGION: ${STG_REGION}
  CLUSTER: ${STG_CLUSTER_NAME}
  SERVICE: ${STG_SERVICE_NAME}
  IMAGE: "${PREPROD_ACCOUNT_ID}.dkr.ecr.us-east-1.amazonaws.com/${AWS_ECR_REPO_NAME}"

.prod_variables: &prod_variables
  STAGE: prod
  AWS_ACCOUNT_ID: ${PROD_ACCOUNT_ID}
  AWS_REGION: ${PROD_REGION}
  CLUSTER: ${PROD_CLUSTER_NAME}
  SERVICE: ${PROD_SERVICE_NAME}
  IMAGE: "${PROD_ACCOUNT_ID}.dkr.ecr.us-east-1.amazonaws.com/${AWS_ECR_REPO_NAME}"
  SERVICE_ROLE: "arn:aws:iam::${PROD_ACCOUNT_ID}:role/${CI_LINK_ROLE_NAME}"
```

### Cache
Cache is used to store temporary file that are shared between jobs in a single pipeline.
The $CACHE_PATH variable here helps to customiz instances where an application build artifact target path maybe different from the default path "target" 
```yaml
cache:
  paths:
    - .m2/repository
    - $CACHE_PATH/
```

### Secrets Detection
Secret Detection allows the pipeline to scan the repository for potential credential/secrets that may exist within the project
```yaml
include:
  - template: Security/Secret-Detection.gitlab-ci.yml

secret_detection:
  variables:
    SECRET_DETECTION_HISTORIC_SCAN: "true"
  artifacts:
    reports:
      secret_detection: gl-secret-detection-report.json
    paths:
      - gl-secret-detection-report.json
    when: always
```

### Stages
Stages are used to define the sequence of job execution.

```yaml
stages:
  - test
  - code-build
  - verification
  - image-build
  - container-scan
  - push-image
  - deploy
  - rollback
  - dast
```

### Jobs
The jobs are triggered by variable passed from XL Release application which serves as the pipeline orchestrator.

```yaml
################################
# Builds & Test
################################
test:
  <<: *cbuild
  stage: test
  script:
    - mvn $MAVEN_CLI_OPTS clean
    - mvn $MAVEN_CLI_OPTS org.jacoco:jacoco-maven-plugin:prepare-agent test
  only:
    - merge_requests
    - develop

build:code:
  <<: *cbuild
  stage: code-build
  artifacts:
    paths:
      - $CACHE_PATH
    expire_in: 30 days
  rules:
    - if: '$JOB == "build"'
    - if: '$JOB == "eu-build"'
    - if: '$JOB == "eubuild"'
    - if: '$JOB == "tkm-build"'
    - if: '$JOB == "au-build"'

################################
# Scan Code
################################

scan:jfrog:
  <<: *jfrog
  stage: code-build
  only:
    variables:
      - $JOB == "jfrog"
      
scan:sonar:
  <<: *cscan
  stage: verification
  rules:
    - if: '$JOB == "build"'
    - if: '$JOB == "eu-build"'
    - if: '$JOB == "eubuild"'
    - if: '$JOB == "tkm-build"'
    - if: '$JOB == "au-build"'

################################
# Builds Images
################################
build:image:
  # <<: *ibuild
  <<: *ibuild_global
  stage: image-build
  variables:
    <<: *dev_variables
  only:
    variables:
      - $JOB == "build"

build:image:eu:
  <<: *ibuild_eu
  stage: image-build
  variables:
    <<: *eu_dev_variables
  rules:
    - if: '$JOB == "eubuild"'
    - if: '$JOB == "eu-build"'
  
build:image:tkm:
  <<: *ibuild_global
  stage: image-build
  variables:
    <<: *tkm_stg_variables
  only:
    variables:
      - $JOB == "tkm-build"

################################
# Container
################################
gtc_scan:na:
  <<: *gtc_scan
  variables:
    <<: *dev_variables
  rules:
    - if: '$JOB == "build"'

gtc_scan:eu:
  <<: *gtc_scan
  variables:
    <<: *eu_dev_variables
  rules:
    - if: '$JOB == "eu-build"'
    - if: '$JOB == "eubuild"'

gtc_scan:tkm:
  <<: *gtc_scan
  variables:
    <<: *tkm_stg_variables
  rules:
    - if: '$JOB == "tkm-build"'

################################
# Rollback
################################
rollback:dev:
  <<: *irollback
  stage: rollback
  variables:
    <<: *dev_variables
  only:
    variables:
      - $ROLLBACK == "true" && $ROLLBACK_TO == "17cydev"
  
rollback:qa:
  <<: *irollback
  stage: rollback
  variables:
    <<: *qa_variables
  only:
    variables:
      - $ROLLBACK == "true" && $ROLLBACK_TO == "17cyqa"

rollback:stg:
  <<: *irollback
  stage: rollback
  variables:
    <<: *stg_variables
  only:
    variables:
      - $ROLLBACK == "true" && $ROLLBACK_TO == "17cystg"

rollback:prod:
  <<: *irollback
  stage: rollback
  variables:
    <<: *prod_variables
  script:
    - echo "Retreiving image to rollback for $SERVICE from $DYNAMODB_TABLE in $DYNAMODB_REGION"
    - RELEASE_VERSION=$(python3 ctp_platform/osmo/roll_back/read_dynamodb.py)
    - echo "Rolling back to the following image version - $RELEASE_VERSION"
    - chmod 755 ctp_platform/scripts/ecs-deploy
    - ctp_platform/scripts/ecs-deploy -a $SERVICE_ROLE -r $AWS_REGION -c $CLUSTER -n $SERVICE -i $RELEASE_VERSION
  only:
    variables:
      - $ROLLBACK == "true" && $ROLLBACK_TO == "17cyprod"

################################
# Deploys
################################
deploy:dev:
  <<: *ideploy
  stage: deploy
  variables:
    <<: *dev_variables
  only:
    variables:
      - $DEPLOY_TO == "17cydev"

deploy:dev:eu:
  <<: *ideploy_eu
  stage: deploy
  variables:
    <<: *eu_dev_variables
  rules:
    - if: '$DEPLOY_TO == "17cydeveu"'
    - if: '$DEPLOY_TO == "eu-dev"'

deploy:qa:
  <<: *ideploy
  stage: deploy
  variables:
    <<: *qa_variables
  only:
    variables:
      - $DEPLOY_TO == "17cyqa"

deploy:stg:
  <<: *ideploy
  stage: deploy
  variables:
    <<: *stg_variables
  only:
    variables:
      - $DEPLOY_TO == "17cystg"

deploy:stg:eu:
  <<: *ideploy_eu
  stage: deploy
  variables:
    <<: *eu_stg_variables
  rules:
    - if: '$DEPLOY_TO == "eustg"'
    - if: '$DEPLOY_TO == "eu-stg"'

deploy:stg:tkm:
  <<: *ideploy_global
  stage: deploy
  variables:
    <<: *tkm_stg_variables
  only:
    variables:
      - $DEPLOY_TO == "tkm-stg"

push:stg:eu:
  <<: *ipushGlobal
  stage: push-image
  variables:
    <<: *eu_dev_variables
  rules:
    - if: '$PUSH_TO == "eu-stg"'

push:prd:eu:
  <<: *ipushGlobal
  stage: push-image
  variables:
    <<: *eu_stg_variables
  rules:
    - if: '$PUSH_TO == "eu-prd"'

push:stgif:tkm:
  <<: *ipushGlobal
  stage: push-image
  variables:
    <<: *tkm_stg_variables
  only:
    variables:
      - $PUSH_TO == "tkm-stgif"

push:prod:tkm:
  <<: *ipushGlobal
  stage: push-image
  variables:
    <<: *tkmprdpush_variables
  only:
    variables:
      - $PUSH_TO == "tkm-prod"

push:prod:
  <<: *ipushGlobal
  stage: push-image
  variables:
    <<: *dev_variables
  only:
    variables:
      - $PUSH_TO == "17cyprod"

deploy:stgif:tkm:
  <<: *ideploy_global
  stage: deploy
  script:
    - RELEASE_VERSION=$(echo ${CI_COMMIT_TAG}-${CI_COMMIT_SHORT_SHA}-release)
    - echo $RELEASE_VERSION
    - chmod 755 ctp_platform/scripts/ecs-deploy
    - echo $SERVICE_ROLE
    - echo $AWS_REGION
    - echo $CLUSTER
    - echo $SERVICE
    - echo $IMAGE:$RELEASE_VERSION
    - ctp_platform/scripts/ecs-deploy -a $SERVICE_ROLE -r $AWS_REGION -c $CLUSTER -n $SERVICE -i $IMAGE:$RELEASE_VERSION
  variables:
    <<: *tkm_stgif_variables
  only:
    variables:
      - $DEPLOY_TO == "tkm-stgif"

deploy:prod:tkm:
  <<: *ideploy_global
  stage: deploy
  script:
    - RELEASE_VERSION=$(echo ${CI_COMMIT_TAG}-${CI_COMMIT_SHORT_SHA}-release)
    - echo $RELEASE_VERSION
    - chmod 755 ctp_platform/scripts/ecs-deploy
    - echo $SERVICE_ROLE
    - echo $AWS_REGION
    - echo $CLUSTER
    - echo $SERVICE
    - echo $IMAGE:$RELEASE_VERSION
    - ctp_platform/scripts/ecs-deploy -a $SERVICE_ROLE -r $AWS_REGION -c $CLUSTER -n $SERVICE -i $IMAGE:$RELEASE_VERSION
  variables:
    <<: *tkm_prd_variables
  only:
    variables:
      - $DEPLOY_TO == "tkm-prod"

deploy:prod:
  <<: *ideploy
  stage: deploy
  script:
    - chmod 755 ctp_platform/osmo/*
    - PREVIOUS_IMAGE=$(python3 ctp_platform/osmo/roll_back/get_ecs_image.py)
    - export PREVIOUS_IMAGE=${PREVIOUS_IMAGE}
    - echo "Existing image (to be used for rollback) - ${PREVIOUS_IMAGE}"
    - RELEASE_VERSION=$(echo ${CI_COMMIT_TAG}-${CI_COMMIT_SHORT_SHA}-release)
    - export RELEASE_VERSION=${RELEASE_VERSION}
    - echo $RELEASE_VERSION
    - echo "Updating DynamoDB table $DYNAMODB_TABLE with the previous and current image"
    - python3 ctp_platform/osmo/roll_back/update_dynamodb.py
    - chmod 755 ctp_platform/scripts/ecs-deploy
    - ctp_platform/scripts/ecs-deploy -a $SERVICE_ROLE -r $AWS_REGION -c $CLUSTER -n $SERVICE -i $IMAGE:$RELEASE_VERSION
  variables:
    <<: *prod_variables
  only:
    variables:
      - $DEPLOY_TO == "17cyprod"

deploy:prdeu:
  <<: *ideploy_eu
  stage: deploy
  variables:
    <<: *eu_prd_variables
  only:
    variables:
      - $DEPLOY_TO == "eu-prd" 

```

### RollBacks
Rollback features designed on the pipeline is supported by [OSMO](https://gitlab.com/ctp1/ctp_platform/-/tree/master/osmo) python scripts found in the [roll_back](https://gitlab.com/ctp1/ctp_platform/-/tree/master/osmo/roll_back) folder. This script has a Dynamodb backend for each environment to store deployment metadatas required to successfully completea rollback

## Custom Configuration
This config method give the respective project more option to customize their pipeline. To unilize this method, youd need a .gitlab-ci.yml file in the root of your project.
```yaml
variables:
  DEV_REGION: "us-east-1"
  QA_REGION: "us-east-2"
  STG_REGION: "us-east-1"
  PROD_REGION: "us-east-1"


include:
  - project: 'ctp1/ctp-pipeline'
    ref: main
    file:
      - '/runners/17runner.yml'
      - '/custom/build_app.yml'   

```

# XL Release
This software supports and is used as an ochestration tool for application deployment into AWS environments

![XL Release](docs/xlr_snp_001.PNG)



# Additional Resources
- [ ] [Rollback by OSMO](https://gitlab.com/ctp1/ctp_platform/-/tree/master/osmo)
- [ ] [GitLab Runners in gitlab-k8s-runners-configs repo](https://gitlab.com/ctp1/hxf/runner/gitlab-k8s-runners-configs) - This contains all the runner configurations. the pipeline to runner deployment can be found in [runner-deploy-automation](https://gitlab.com/ctp1/hxf/runner/runner-deploy-automation) repository. While runner image build is in [ubuntu-build-tools-base-image](https://gitlab.com/ctp1/hxf/runner/ubuntu-build-tools-base-image) repository
- [ ] [Vault Configuration](https://gitlab.com/ctp1/hxf/security/vault)
- [ ] [Jira Ticket Automation](https://toyotaconnected.atlassian.net/wiki/spaces/TMNA17P/pages/1347423455/Automate+Jira+Ticket+Creation) This link contains Jira Automation Documentation.

