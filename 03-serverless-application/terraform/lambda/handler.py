import json
import os
import uuid

import boto3

table = boto3.resource("dynamodb").Table(os.environ["TABLE_NAME"])


def handler(event, context):
    method = event["httpMethod"]
    if method == "GET":
        response = table.scan()
        return reply(200, {"items": response.get("Items", [])})
    if method == "POST":
        body = json.loads(event.get("body") or "{}")
        if not isinstance(body.get("name"), str) or not body["name"].strip():
            return reply(400, {"error": "A non-empty name is required"})
        item = {"id": str(uuid.uuid4()), "name": body["name"].strip()}
        table.put_item(Item=item)
        return reply(201, item)
    return reply(405, {"error": "Method not allowed"})


def reply(status, body):
    return {
        "statusCode": status,
        "headers": {"Content-Type": "application/json"},
        "body": json.dumps(body, default=str),
    }
