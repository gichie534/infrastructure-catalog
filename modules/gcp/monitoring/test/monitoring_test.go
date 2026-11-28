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

// TestMonitoringBasic applies examples/basic (one dashboard, one threshold alert, one log-match alert),
// asserts the outputs, and always destroys via defer. Dashboards and alert policies are free.
//
// Requires GOOGLE_PROJECT (or GCP_PROJECT) with monitoring and logging APIs enabled and ADC available.
func TestMonitoringBasic(t *testing.T) {
	t.Parallel()

	projectID := os.Getenv("GOOGLE_PROJECT")
	if projectID == "" {
		projectID = os.Getenv("GCP_PROJECT")
	}
	require.NotEmpty(t, projectID, "set GOOGLE_PROJECT (or GCP_PROJECT) to a sandbox project to run this test")

	name := "mon-" + strings.ToLower(random.UniqueId())

	terraformOptions := terraform.WithDefaultRetryableErrors(t, &terraform.Options{
		TerraformDir: "../examples/basic",
		Vars: map[string]interface{}{
			"project_id": projectID,
			"name":       name,
		},
	})

	defer terraform.Destroy(t, terraformOptions)
	terraform.InitAndApply(t, terraformOptions)

	dashboards := terraform.OutputMap(t, terraformOptions, "dashboard_ids")
	assert.Contains(t, dashboards["overview"], "/dashboards/")

	policies := terraform.OutputMap(t, terraformOptions, "alert_policy_ids")
	assert.Contains(t, policies["run_5xx"], "projects/"+projectID+"/alertPolicies/")
	assert.Contains(t, policies["permission_denied"], "projects/"+projectID+"/alertPolicies/")
}
