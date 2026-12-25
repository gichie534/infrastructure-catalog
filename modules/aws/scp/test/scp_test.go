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

// TestSCPBasic creates an ephemeral guardrail SCP, attaches it to AWS_ORG_TARGET_ID (an OU ID ou-...
// or member account ID), asserts on outputs, and detaches + destroys it on cleanup. SCPs are free.
func TestSCPBasic(t *testing.T) {
	t.Parallel()

	targetID := os.Getenv("AWS_ORG_TARGET_ID")
	require.NotEmpty(t, targetID, "set AWS_ORG_TARGET_ID (ou-... or 12-digit member account ID) with management-account credentials to run this test")

	name := "test-scp-" + strings.ToLower(random.UniqueId())

	terraformOptions := terraform.WithDefaultRetryableErrors(t, &terraform.Options{
		TerraformDir: "../examples/basic",
		Vars: map[string]interface{}{
			"name":      name,
			"target_id": targetID,
		},
	})

	defer terraform.Destroy(t, terraformOptions)
	terraform.InitAndApply(t, terraformOptions)

	id := terraform.Output(t, terraformOptions, "id")
	arn := terraform.Output(t, terraformOptions, "arn")

	assert.Equal(t, name, terraform.Output(t, terraformOptions, "name"))
	assert.True(t, strings.HasPrefix(id, "p-"), "expected SCP ID starting with p-, got %q", id)
	assert.Contains(t, arn, ":policy/o-")
}
