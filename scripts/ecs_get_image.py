import boto3
import json
import sys
import os

# Read user provided arguments for cluster, service and region
clusterName = sys.argv[1]
serviceName = sys.argv[2]
srcRegion = sys.argv[3]

# If you are using SSO Login through cli uncomment this section and provide your profile_name
#profile = sys.argv[4]
#session = boto3.Session(profile_name=profile)
#client = session.client('ecs', srcRegion)

# Initialize
# Comment this if you are using SSO Login
client = boto3.client('ecs', srcRegion)

# Get the taskArn
taskList = client.list_tasks(cluster=clusterName,serviceName=serviceName,desiredStatus='RUNNING',maxResults=1)

# Get the container dict
imageName = client.describe_tasks(cluster=clusterName,tasks=taskList['taskArns'])

# Get the image name from container dict
data = (imageName['tasks'][0]['containers'][0]['image'])
taskdef = (imageName['tasks'][0]['taskDefinitionArn'])

# Print the image name
#print ("Requested cluster:", clusterName)
#print ("Requested service:", serviceName)
#print ("Requested region:", srcRegion)
#print ("Current image:", data)
#print ("Current task definition is -", taskdef)
##print ("Current task definition version number is -", taskdef[-1])

print(data)
