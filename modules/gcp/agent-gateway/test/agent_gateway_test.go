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

// TestAgentGatewayBasic applies examples/basic (a dry-run egress gateway with two registered destinations and
// an egress access policy), asserts the outputs, and always destroys via defer.
//
// Agent Gateway is in preview: the sandbox project must be enrolled. Set AGENT_GATEWAY_PROJECT to opt in and
// EGRESS_PRINCIPAL_SET to the project's agent principal set; the test skips otherwise.
func TestAgentGatewayBasic(t *testing.T) {
	t.Parallel()

	projectID := os.Getenv("AGENT_GATEWAY_PROJECT")
	principalSet := os.Getenv("EGRESS_PRINCIPAL_SET")
	if projectID == "" || principalSet == "" {
		t.Skip("set AGENT_GATEWAY_PROJECT and EGRESS_PRINCIPAL_SET to run (requires Agent Gateway preview enrollment)")
	}
	require.True(t, strings.HasPrefix(principalSet, "principalSet://"), principalSet)

	region := "us-central1"
	name := "agw-" + strings.ToLower(random.UniqueId())

	terraformOptions := terraform.WithDefaultRetryableErrors(t, &terraform.Options{
		TerraformDir: "../examples/basic",
		Vars: map[string]interface{}{
			"project_id":           projectID,
			"region":               region,
			"name":                 name,
			"egress_principal_set": principalSet,
		},
	})

	defer terraform.Destroy(t, terraformOptions)
	terraform.InitAndApply(t, terraformOptions)

	assert.Equal(t, "projects/"+projectID+"/locations/"+region+"/agentGateways/"+name, terraform.Output(t, terraformOptions, "gateway"))

	destinations := terraform.OutputMap(t, terraformOptions, "registered_destinations")
	assert.Len(t, destinations, 2)
}
