import json
import os
import uuid

import boto3

topic = boto3.client("sns")


def handler(event, context):
    body = json.loads(event.get("body") or "{}")
    body.setdefault("eventId", str(uuid.uuid4()))
    response = topic.publish(
        TopicArn=os.environ["TOPIC_ARN"],
        Message=json.dumps(body),
    )
    return {
        "statusCode": 202,
        "headers": {"Content-Type": "application/json"},
        "body": json.dumps({"eventId": body["eventId"], "messageId": response["MessageId"]}),
    }
