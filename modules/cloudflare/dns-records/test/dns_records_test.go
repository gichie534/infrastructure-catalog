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

// TestDNSRecordsBasic creates an ephemeral TXT record in CLOUDFLARE_ZONE_NAME, asserts on its
// resolved zone ID and record ID, and destroys it via defer.
//
// Requires CLOUDFLARE_API_TOKEN (Zone:Read + DNS:Edit) and CLOUDFLARE_ZONE_NAME in the environment.
func TestDNSRecordsBasic(t *testing.T) {
	t.Parallel()

	apiToken := os.Getenv("CLOUDFLARE_API_TOKEN")
	zoneName := os.Getenv("CLOUDFLARE_ZONE_NAME")
	require.NotEmpty(t, apiToken, "set CLOUDFLARE_API_TOKEN to run this test")
	require.NotEmpty(t, zoneName, "set CLOUDFLARE_ZONE_NAME to an existing Cloudflare zone to run this test")

	recordName := "_terratest-" + strings.ToLower(random.UniqueId())

	terraformOptions := terraform.WithDefaultRetryableErrors(t, &terraform.Options{
		TerraformDir: "../examples/basic",
		Vars: map[string]interface{}{
			"zone_name":   zoneName,
			"record_name": recordName,
		},
	})

	defer terraform.Destroy(t, terraformOptions)
	terraform.InitAndApply(t, terraformOptions)

	zoneID := terraform.Output(t, terraformOptions, "zone_id")
	recordIDs := terraform.OutputMap(t, terraformOptions, "record_ids")

	assert.Len(t, zoneID, 32)
	assert.NotEmpty(t, recordIDs["example-txt"])
}
