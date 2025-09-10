import boto3
import sys

# Read user provided arguments for cluster, service and region
tableName = sys.argv[1]
serviceName = sys.argv[2]
srcRegion = sys.argv[3]

# If you are using SSO Login through cli uncomment this section and provide your profile_name
#profile = sys.argv[4]
#session = boto3.Session(profile_name=profile)
#client = session.client('dynamodb', srcRegion)

# Initialize
# Comment this if you are using SSO Login
client = boto3.client('dynamodb', srcRegion)

resp = client.get_item(TableName=tableName,Key={'ServiceName': {'S': serviceName},'Region': {'S': srcRegion}})

if 'Item' in resp:
  print(resp['Item']['PreviousImage']['S'])
else:
  print("Item does not exist")
