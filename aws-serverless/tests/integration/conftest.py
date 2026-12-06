import os
import boto3
import pytest


@pytest.fixture(scope="session")
def stack_name():
    return os.environ.get("STACK_NAME", "lambdastore-dev")


@pytest.fixture(scope="session")
def api_url(stack_name):
    """Get deployed API URL from CloudFormation outputs."""
    cf = boto3.client("cloudformation")
    response = cf.describe_stacks(StackName=stack_name)
    outputs = response["Stacks"][0].get("Outputs", [])
    for output in outputs:
        if output["OutputKey"] == "ApiUrl":
            return output["OutputValue"]
    pytest.skip(f"ApiUrl not found in stack {stack_name} outputs")
