import os
import pytest


@pytest.fixture(autouse=True)
def aws_credentials(monkeypatch):
    """Mock AWS credentials for unit tests — never hit real AWS."""
    monkeypatch.setenv("AWS_ACCESS_KEY_ID", "testing")
    monkeypatch.setenv("AWS_SECRET_ACCESS_KEY", "testing")
    monkeypatch.setenv("AWS_SECURITY_TOKEN", "testing")
    monkeypatch.setenv("AWS_SESSION_TOKEN", "testing")
    monkeypatch.setenv("AWS_DEFAULT_REGION", "ap-southeast-1")
    monkeypatch.setenv("POWERTOOLS_SERVICE_NAME", "lambdastore-test")
    monkeypatch.setenv("POWERTOOLS_METRICS_NAMESPACE", "LambdaStore")
    monkeypatch.setenv("STAGE", "test")
