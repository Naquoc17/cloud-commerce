import json
import os
import boto3
from aws_lambda_powertools import Logger
from aws_lambda_powertools.utilities.typing import LambdaContext

logger = Logger()

TABLE_NAME = os.environ.get("PRODUCTS_TABLE")
dynamodb = boto3.resource("dynamodb")
table = dynamodb.Table(TABLE_NAME)

def lambda_handler(event: dict, context: LambdaContext) -> dict:
    return {"statusCode": 200, "body": json.dumps({"message": "not implemented"})}
