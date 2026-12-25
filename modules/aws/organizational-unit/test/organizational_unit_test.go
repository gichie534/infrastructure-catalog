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

// TestOrganizationalUnitBasic creates an ephemeral OU under AWS_ORG_PARENT_ID (root r-... or parent
// ou-...), asserts on its ID, ARN, and name, and destroys it on cleanup. Organizational Units are
// free and leave no residual quota impact when deleted.
func TestOrganizationalUnitBasic(t *testing.T) {
	t.Parallel()

	parentID := os.Getenv("AWS_ORG_PARENT_ID")
	require.NotEmpty(t, parentID, "set AWS_ORG_PARENT_ID (r-... or ou-...) with management-account credentials to run this test")

	name := "test-ou-" + strings.ToLower(random.UniqueId())

	terraformOptions := terraform.WithDefaultRetryableErrors(t, &terraform.Options{
		TerraformDir: "../examples/basic",
		Vars: map[string]interface{}{
			"name":      name,
			"parent_id": parentID,
		},
	})

	defer terraform.Destroy(t, terraformOptions)
	terraform.InitAndApply(t, terraformOptions)

	id := terraform.Output(t, terraformOptions, "id")
	arn := terraform.Output(t, terraformOptions, "arn")

	assert.Equal(t, name, terraform.Output(t, terraformOptions, "name"))
	assert.True(t, strings.HasPrefix(id, "ou-"), "expected OU ID starting with ou-, got %q", id)
	assert.Contains(t, arn, ":ou/")
}
