package test

import (
	"strings"
	"testing"

	"github.com/gruntwork-io/terratest/modules/random"
	"github.com/gruntwork-io/terratest/modules/terraform"
	"github.com/stretchr/testify/assert"
)

func TestConfigComplianceBasic(t *testing.T) {
	unique := strings.ToLower(random.UniqueId())
	name := "cfg-comp-test-" + unique

	terraformOptions := terraform.WithDefaultRetryableErrors(t, &terraform.Options{
		TerraformDir: "../examples/basic",
		Vars: map[string]interface{}{
			"name": name,
		},
	})

	defer terraform.Destroy(t, terraformOptions)
	terraform.InitAndApply(t, terraformOptions)

	assert.Equal(t, name, terraform.Output(t, terraformOptions, "recorder_id"))
	rules := terraform.OutputMap(t, terraformOptions, "rule_arns")
	assert.Contains(t, rules, name+"-s3-sse")
}
