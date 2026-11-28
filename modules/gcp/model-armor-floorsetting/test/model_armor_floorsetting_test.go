package test

import (
	"os"
	"testing"

	"github.com/gruntwork-io/terratest/modules/terraform"
	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"
)

// TestModelArmorFloorSettingBasic applies examples/basic against a sandbox project's floor setting and asserts
// the integrated services. There is one floor setting per project, so this test is NOT parallel and it takes
// over whatever floor setting the sandbox project had; destroy does not switch it off.
//
// Requires GOOGLE_PROJECT (or GCP_PROJECT) with modelarmor.googleapis.com enabled and ADC available.
func TestModelArmorFloorSettingBasic(t *testing.T) {
	projectID := os.Getenv("GOOGLE_PROJECT")
	if projectID == "" {
		projectID = os.Getenv("GCP_PROJECT")
	}
	require.NotEmpty(t, projectID, "set GOOGLE_PROJECT (or GCP_PROJECT) to a sandbox project to run this test")

	terraformOptions := terraform.WithDefaultRetryableErrors(t, &terraform.Options{
		TerraformDir: "../examples/basic",
		Vars: map[string]interface{}{
			"project_id": projectID,
		},
	})

	defer terraform.Destroy(t, terraformOptions)
	terraform.InitAndApply(t, terraformOptions)

	assert.Equal(t, "projects/"+projectID+"/locations/global/floorSetting", terraform.Output(t, terraformOptions, "name"))
	assert.ElementsMatch(t, []string{"AI_PLATFORM", "GOOGLE_MCP_SERVER"}, terraform.OutputList(t, terraformOptions, "integrated_services"))
}
