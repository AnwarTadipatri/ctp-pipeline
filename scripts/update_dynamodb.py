import boto3
import sys

# Read user provided arguments for cluster, service and region
tableName = sys.argv[1]
clusterName = sys.argv[2]
serviceName = sys.argv[3]
srcRegion = sys.argv[4]
currentImage = sys.argv[5]
previousImage = sys.argv[6]

# If you are using SSO Login through cli uncomment this section and provide your profile_name
#profile = sys.argv[7]
#session = boto3.Session(profile_name=profile)
#client = session.client('dynamodb', srcRegion)

# Initialize
# Comment this if you are using SSO Login
client = boto3.client('dynamodb', srcRegion)

client.put_item(TableName=tableName,
   Item={
       'ClusterName': {'S': clusterName},
       'ServiceName': {'S': serviceName},
       'Region': {'S': srcRegion},
       'CurrentImage': {'S': currentImage},
       'PreviousImage': {'S': previousImage}
   })
