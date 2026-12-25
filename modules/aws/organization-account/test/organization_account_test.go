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

// TestOrganizationAccountBasic creates and closes a real member account under AWS_ORG_PARENT_ID.
//
// Opt-in via AWS_ORG_TEST_ACCOUNT_EMAIL: closing an AWS account places its email in a 90-day
// quarantine and counts toward AWS's rolling 30-day account-closure quota, so this test runs only when
// an explicit disposable email address is supplied.
func TestOrganizationAccountBasic(t *testing.T) {
	email := os.Getenv("AWS_ORG_TEST_ACCOUNT_EMAIL")
	if email == "" {
		t.Skip("skipping TestOrganizationAccountBasic: set AWS_ORG_TEST_ACCOUNT_EMAIL (and AWS_ORG_PARENT_ID) to test real account creation + closure")
	}

	parentID := os.Getenv("AWS_ORG_PARENT_ID")
	require.NotEmpty(t, parentID, "set AWS_ORG_PARENT_ID (r-... or ou-...) when AWS_ORG_TEST_ACCOUNT_EMAIL is set")

	name := "test-acct-" + strings.ToLower(random.UniqueId())

	terraformOptions := terraform.WithDefaultRetryableErrors(t, &terraform.Options{
		TerraformDir: "../examples/basic",
		Vars: map[string]interface{}{
			"name":      name,
			"email":     email,
			"parent_id": parentID,
		},
	})

	defer terraform.Destroy(t, terraformOptions)
	terraform.InitAndApply(t, terraformOptions)

	id := terraform.Output(t, terraformOptions, "id")
	roleARN := terraform.Output(t, terraformOptions, "management_access_role_arn")

	assert.Len(t, id, 12)
	assert.Equal(t, "arn:aws:iam::"+id+":role/OrganizationAccountAccessRole", roleARN)
}
