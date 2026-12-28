package test

import (
	"strings"
	"testing"

	"github.com/gruntwork-io/terratest/modules/random"
	"github.com/gruntwork-io/terratest/modules/terraform"
	"github.com/stretchr/testify/assert"
)

func TestCloudWatchMonitoringBasic(t *testing.T) {
	t.Parallel()

	unique := strings.ToLower(random.UniqueId())
	name := "cw-mon-test-" + unique

	terraformOptions := terraform.WithDefaultRetryableErrors(t, &terraform.Options{
		TerraformDir: "../examples/basic",
		Vars: map[string]interface{}{
			"name": name,
		},
	})

	defer terraform.Destroy(t, terraformOptions)
	terraform.InitAndApply(t, terraformOptions)

	dashboards := terraform.OutputMap(t, terraformOptions, "dashboard_arns")
	alarms := terraform.OutputMap(t, terraformOptions, "metric_alarm_arns")
	assert.Contains(t, dashboards, name)
	assert.Contains(t, alarms, name+"-errors")
}
