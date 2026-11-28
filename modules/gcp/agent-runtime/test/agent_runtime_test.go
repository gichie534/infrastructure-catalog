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

// TestAgentRuntimeBasic applies examples/basic (an Agent Runtime shell with Agent Identity and a Memory Bank
// configuration, but no code), asserts on the identity outputs, and always destroys via defer. An engine with
// no code deployed serves nothing and costs nothing.
//
// Requires GOOGLE_PROJECT (or GCP_PROJECT) with aiplatform.googleapis.com enabled and ADC available.
func TestAgentRuntimeBasic(t *testing.T) {
	t.Parallel()

	projectID := os.Getenv("GOOGLE_PROJECT")
	if projectID == "" {
		projectID = os.Getenv("GCP_PROJECT")
	}
	require.NotEmpty(t, projectID, "set GOOGLE_PROJECT (or GCP_PROJECT) to a sandbox project to run this test")

	region := "us-central1"
	name := "agent-test-" + strings.ToLower(random.UniqueId())

	terraformOptions := terraform.WithDefaultRetryableErrors(t, &terraform.Options{
		TerraformDir: "../examples/basic",
		Vars: map[string]interface{}{
			"project_id":   projectID,
			"region":       region,
			"display_name": name,
		},
	})

	defer terraform.Destroy(t, terraformOptions)
	terraform.InitAndApply(t, terraformOptions)

	engineID := terraform.Output(t, terraformOptions, "engine_id")
	require.Regexp(t, `^[0-9]+$`, engineID)
	assert.Equal(t,
		"projects/"+projectID+"/locations/"+region+"/reasoningEngines/"+engineID,
		terraform.Output(t, terraformOptions, "resource_name"))

	// The identity is the point of the module: a per-agent SPIFFE principal tied to this engine ID.
	principal := terraform.Output(t, terraformOptions, "principal")
	assert.True(t, strings.HasPrefix(principal, "principal://agents.global."), principal)
	assert.True(t, strings.HasSuffix(principal, "/locations/"+region+"/reasoningEngines/"+engineID), principal)

	principalSet := terraform.Output(t, terraformOptions, "project_principal_set")
	assert.Regexp(t, `^principalSet://agents\.global\.(org|proj)-[0-9]+\.system\.id\.goog/attribute\.platformContainer/aiplatform/projects/[0-9]+$`, principalSet)
}
