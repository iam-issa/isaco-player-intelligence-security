resource "aws_accessanalyzer_analyzer" "project01_external_access" {
  analyzer_name = "ISACO-Project01-ExternalAccess"
  type          = "ACCOUNT"

  tags = {
    Project     = "ISACO-Player-Intelligence"
    Environment = "Lab"
  }
}