# Regional Amazon GuardDuty threat detector with configurable S3 data-event protection.
#
# GuardDuty allows only one detector per AWS account and region. Consumers in shared accounts should
# gate this module behind an explicit opt-in flag so it never collides with an existing detector.

resource "aws_guardduty_detector" "this" {
  enable                       = var.enable
  finding_publishing_frequency = var.finding_publishing_frequency

  tags = var.tags
}

resource "aws_guardduty_detector_feature" "s3_data_events" {
  detector_id = aws_guardduty_detector.this.id
  name        = "S3_DATA_EVENTS"
  status      = var.enable_s3_logs ? "ENABLED" : "DISABLED"
}
