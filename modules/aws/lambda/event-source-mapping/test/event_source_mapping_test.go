package test

import (
	"strings"
	"testing"

	"github.com/gruntwork-io/terratest/modules/random"
	"github.com/gruntwork-io/terratest/modules/terraform"
	"github.com/stretchr/testify/assert"
)

func TestLambdaEventSourceMappingBasic(t *testing.T) {
	t.Parallel()

	unique := strings.ToLower(random.UniqueId())
	name := "esm-test-" + unique

	terraformOptions := terraform.WithDefaultRetryableErrors(t, &terraform.Options{
		TerraformDir: "../examples/basic",
		Vars: map[string]interface{}{
			"name": name,
		},
	})

	defer terraform.Destroy(t, terraformOptions)
	terraform.InitAndApply(t, terraformOptions)

	mappingID := terraform.Output(t, terraformOptions, "mapping_id")
	mappingARN := terraform.Output(t, terraformOptions, "mapping_arn")
	assert.NotEmpty(t, mappingID)
	assert.Contains(t, mappingARN, ":event-source-mapping:")
}
