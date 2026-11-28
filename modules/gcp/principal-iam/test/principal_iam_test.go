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

// TestPrincipalIAMBasic applies examples/basic (a service account granted a project role plus bucket- and
// dataset-scoped roles), asserts the grant outputs, and always destroys via defer. Nothing here is billable.
//
// Requires GOOGLE_PROJECT (or GCP_PROJECT) with iam, storage and bigquery APIs enabled and ADC available.
func TestPrincipalIAMBasic(t *testing.T) {
	t.Parallel()

	projectID := os.Getenv("GOOGLE_PROJECT")
	if projectID == "" {
		projectID = os.Getenv("GCP_PROJECT")
	}
	require.NotEmpty(t, projectID, "set GOOGLE_PROJECT (or GCP_PROJECT) to a sandbox project to run this test")

	name := "piam-" + strings.ToLower(random.UniqueId())

	terraformOptions := terraform.WithDefaultRetryableErrors(t, &terraform.Options{
		TerraformDir: "../examples/basic",
		Vars: map[string]interface{}{
			"project_id": projectID,
			"name":       name,
		},
	})

	defer terraform.Destroy(t, terraformOptions)
	terraform.InitAndApply(t, terraformOptions)

	member := terraform.Output(t, terraformOptions, "member")
	assert.Equal(t, "serviceAccount:"+name+"@"+projectID+".iam.gserviceaccount.com", member)
	assert.Equal(t, []string{"roles/bigquery.jobUser"}, terraform.OutputList(t, terraformOptions, "project_roles"))

	grants := terraform.OutputMapOfObjects(t, terraformOptions, "grants")
	buckets := grants["buckets"].(map[string]interface{})
	datasets := grants["datasets"].(map[string]interface{})
	assert.Equal(t, projectID+"-"+name+" roles/storage.objectViewer", buckets["docs"])
	assert.Equal(t, strings.ReplaceAll(name, "-", "_")+" roles/bigquery.dataViewer", datasets["analytics"])

	accounts := grants["service_accounts"].(map[string]interface{})
	assert.Contains(t, accounts["target"], name+"-tgt@"+projectID+".iam.gserviceaccount.com roles/iam.serviceAccountTokenCreator")
}
