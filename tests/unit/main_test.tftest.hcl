# Unit Tests for tf-atom-lb-aws
#
# These tests use a mock AWS provider — no real AWS calls are made.
# Assertions target plan-KNOWN values only (input pass-throughs, the
# tf-label enabled flag, resource counts) — never computed arn/id/dns_name,
# which are unknown under a mock provider.
#
# Run:         terraform test -test-directory=tests/unit
# Verbose:     terraform test -test-directory=tests/unit -verbose

mock_provider "aws" {}

variables {
  # tf-label context (required for a meaningful id)
  namespace = "eg"
  stage     = "test"
  name      = "thing"

  # module's own required input
  subnet_ids = ["subnet-aaaa1111", "subnet-bbbb2222"]

  # optional inputs with valid sample values
  load_balancer_type = "application"
  security_group_ids = ["sg-cccc3333"]
  internal           = false
}

# ---------------------------------------------------------------------------
# Test: module creates the load balancer when enabled (default)
# ---------------------------------------------------------------------------
run "creates_when_enabled" {
  command = plan

  assert {
    condition     = output.enabled == true
    error_message = "Module should report enabled=true by default"
  }

  assert {
    condition     = length(aws_lb.this) == 1
    error_message = "Exactly one aws_lb should be planned when enabled"
  }

  assert {
    condition     = aws_lb.this[0].name == "eg-test-thing"
    error_message = "LB name should equal the tf-label id 'eg-test-thing'"
  }

  assert {
    condition     = aws_lb.this[0].load_balancer_type == "application"
    error_message = "load_balancer_type should pass through to the resource"
  }
}

# ---------------------------------------------------------------------------
# Test: module creates nothing when disabled
# ---------------------------------------------------------------------------
run "disabled_creates_nothing" {
  command = plan

  variables {
    enabled = false
  }

  assert {
    condition     = output.enabled == false
    error_message = "Module should report enabled=false when disabled"
  }

  assert {
    condition     = length(aws_lb.this) == 0
    error_message = "No aws_lb should be planned when disabled"
  }

  assert {
    condition     = output.arn == null
    error_message = "arn output should be null when the module is disabled"
  }
}
