data "aws_iam_policy_document" "professional_scouting_trust" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type = "AWS"

      identifiers = [
        "arn:aws:iam::352333569463:user/isaco-scouting-test"
      ]
    }
  }
}

resource "aws_iam_role" "professional_scouting" {
  name                 = "ISACO-ProfessionalScoutingRole"
  description          = "Temporary role for ISACO Professional Scouting access to authorized scouting data and approved analytics reports."
  assume_role_policy   = data.aws_iam_policy_document.professional_scouting_trust.json
  max_session_duration = 3600

  tags = {
  Project     = "ISACO-Player-Intelligence"
  Environment = "Lab"
  Department  = "Professional-Scouting"
}
}

data "aws_iam_policy_document" "professional_scouting_s3" {

  statement {
    sid     = "ListAuthorizedPrefixes"
    effect  = "Allow"
    actions = ["s3:ListBucket"]

    resources = [
      aws_s3_bucket.player_intelligence.arn
    ]

    condition {
      test     = "StringLike"
      variable = "s3:prefix"

      values = [
        "pro-scouting",
        "pro-scouting/*",
        "baseball-analytics/reports/pro-scouting",
        "baseball-analytics/reports/pro-scouting/*"
      ]
    }
  }

  statement {
    sid    = "ReadWriteProfessionalScouting"
    effect = "Allow"

    actions = [
      "s3:GetObject",
      "s3:PutObject"
    ]

    resources = [
      "${aws_s3_bucket.player_intelligence.arn}/pro-scouting/*"
    ]
  }

  statement {
    sid     = "ReadProfessionalScoutingAnalyticsReports"
    effect  = "Allow"
    actions = ["s3:GetObject"]

    resources = [
      "${aws_s3_bucket.player_intelligence.arn}/baseball-analytics/reports/pro-scouting/*"
    ]
  }
}

resource "aws_iam_role_policy" "professional_scouting_s3" {
  name   = "ISACO-ProfessionalScouting-S3Access"
  role   = aws_iam_role.professional_scouting.name
  policy = data.aws_iam_policy_document.professional_scouting_s3.json
}