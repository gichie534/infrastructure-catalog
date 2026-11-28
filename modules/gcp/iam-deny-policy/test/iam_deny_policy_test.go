package test

import (
	"os"
	"strings"
	"testing"

	"github.com/gruntwork-io/terratest/modules/random"
	"github.com/gruntwork-io/terratest/modules/terraform"
	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"
)

// TestIAMDenyPolicyBasic applies examples/basic (a two-rule deny policy on the sandbox project), asserts the
// outputs, and always destroys via defer. Deny policies are free.
//
// Requires GOOGLE_PROJECT (or GCP_PROJECT), ADC with roles/iam.denyAdmin on the project, and iam.googleapis.com.
func TestIAMDenyPolicyBasic(t *testing.T) {
	t.Parallel()

	projectID := os.Getenv("GOOGLE_PROJECT")
	if projectID == "" {
		projectID = os.Getenv("GCP_PROJECT")
	}
	require.NotEmpty(t, projectID, "set GOOGLE_PROJECT (or GCP_PROJECT) to a sandbox project to run this test")

	name := "deny-" + strings.ToLower(random.UniqueId())

	terraformOptions := terraform.WithDefaultRetryableErrors(t, &terraform.Options{
		TerraformDir: "../examples/basic",
		Vars: map[string]interface{}{
			"project_id": projectID,
			"name":       name,
		},
	})

	defer terraform.Destroy(t, terraformOptions)
	terraform.InitAndApply(t, terraformOptions)

	assert.Equal(t, name, terraform.Output(t, terraformOptions, "name"))
	assert.Equal(t, "2", terraform.Output(t, terraformOptions, "rule_count"))
}
