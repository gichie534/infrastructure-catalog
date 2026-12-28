package test

import (
	"testing"

	"github.com/gruntwork-io/terratest/modules/terraform"
	"github.com/stretchr/testify/assert"
)

// TestGuardDutyDetectorBasic applies examples/basic in an account/region without an existing
// GuardDuty detector, asserts on the detector outputs, and destroys via defer.
func TestGuardDutyDetectorBasic(t *testing.T) {
	terraformOptions := terraform.WithDefaultRetryableErrors(t, &terraform.Options{
		TerraformDir: "../examples/basic",
	})

	defer terraform.Destroy(t, terraformOptions)
	terraform.InitAndApply(t, terraformOptions)

	assert.NotEmpty(t, terraform.Output(t, terraformOptions, "detector_id"))
	assert.Contains(t, terraform.Output(t, terraformOptions, "detector_arn"), ":detector/")
}
