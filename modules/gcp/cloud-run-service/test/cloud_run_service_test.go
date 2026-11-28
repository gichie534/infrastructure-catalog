package test

import (
	"crypto/tls"
	"os"
	"strings"
	"testing"
	"time"

	http_helper "github.com/gruntwork-io/terratest/modules/http-helper"
	"github.com/gruntwork-io/terratest/modules/random"
	"github.com/gruntwork-io/terratest/modules/terraform"
	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"
)

// TestCloudRunServiceBasic applies examples/basic (a private service on the bootstrap hello image, invokable
// by one service account), asserts the outputs, checks that an anonymous request is rejected, and always
// destroys via defer. A scaled-to-zero service costs nothing while idle.
//
// Requires GOOGLE_PROJECT (or GCP_PROJECT) with run and iam APIs enabled and ADC available.
func TestCloudRunServiceBasic(t *testing.T) {
	t.Parallel()

	projectID := os.Getenv("GOOGLE_PROJECT")
	if projectID == "" {
		projectID = os.Getenv("GCP_PROJECT")
	}
	require.NotEmpty(t, projectID, "set GOOGLE_PROJECT (or GCP_PROJECT) to a sandbox project to run this test")

	name := "crs-" + strings.ToLower(random.UniqueId())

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
	caller := terraform.Output(t, terraformOptions, "caller_email")
	assert.Equal(t, []string{"serviceAccount:" + caller}, terraform.OutputList(t, terraformOptions, "invoker_members"))

	// The IAM invoker check is on (allow_unauthenticated = false), so a request without a token gets 403.
	uri := terraform.Output(t, terraformOptions, "uri")
	require.True(t, strings.HasPrefix(uri, "https://"), uri)
	http_helper.HttpGetWithRetryWithCustomValidation(t, uri, &tls.Config{}, 10, 10*time.Second,
		func(status int, _ string) bool { return status == 403 })
}
