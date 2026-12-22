import json
import os
import time

import boto3
from botocore.exceptions import ClientError

table = boto3.resource("dynamodb").Table(os.environ["TABLE_NAME"])


def handler(event, context):
    for record in event["Records"]:
        envelope = json.loads(record["body"])
        message = json.loads(envelope["Message"])
        event_id = message["eventId"]
        try:
            table.put_item(
                Item={"eventId": event_id, "expiresAt": int(time.time()) + 86400},
                ConditionExpression="attribute_not_exists(eventId)",
            )
        except ClientError as error:
            if error.response["Error"]["Code"] != "ConditionalCheckFailedException":
                raise
    return {"statusCode": 200}
