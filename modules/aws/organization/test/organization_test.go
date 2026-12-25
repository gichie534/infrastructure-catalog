package test

import (
	"os"
	"strings"
	"testing"

	"github.com/gruntwork-io/terratest/modules/terraform"
	"github.com/stretchr/testify/assert"
)

// TestOrganizationBasic applies examples/basic against a standalone AWS account that does not yet
// belong to an organization, asserts on the organization and root IDs, and destroys it on cleanup.
//
// Opt-in via AWS_ORG_TEST_CREATE_ORG=true: a payer account can only belong to one organization and
// destroying an organization with member accounts fails, so running this against an active management
// account would conflict with live state.
func TestOrganizationBasic(t *testing.T) {
	if os.Getenv("AWS_ORG_TEST_CREATE_ORG") != "true" {
		t.Skip("skipping TestOrganizationBasic: set AWS_ORG_TEST_CREATE_ORG=true on a standalone account without an existing AWS Organization")
	}

	terraformOptions := terraform.WithDefaultRetryableErrors(t, &terraform.Options{
		TerraformDir: "../examples/basic",
	})

	defer terraform.Destroy(t, terraformOptions)
	terraform.InitAndApply(t, terraformOptions)

	orgID := terraform.Output(t, terraformOptions, "id")
	rootID := terraform.Output(t, terraformOptions, "root_id")
	masterAccountID := terraform.Output(t, terraformOptions, "master_account_id")

	assert.True(t, strings.HasPrefix(orgID, "o-"), "expected organization ID starting with o-, got %q", orgID)
	assert.True(t, strings.HasPrefix(rootID, "r-"), "expected root ID starting with r-, got %q", rootID)
	assert.Len(t, masterAccountID, 12)
}
