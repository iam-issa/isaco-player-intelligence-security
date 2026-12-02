data "aws_iam_policy_document" "player_development_trust" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type = "AWS"

      identifiers = [
        "arn:aws:iam::352333569463:user/isaco-player-development-test"
      ]
    }
  }
}

resource "aws_iam_role" "player_development" {
  name                 = "ISACO-PlayerDevelopmentRole"
  description          = "Temporary role for ISACO Player Development access to development-owned data and approved analytics reports."
  assume_role_policy   = data.aws_iam_policy_document.player_development_trust.json
  max_session_duration = 3600

  tags = {
    Project     = "ISACO-Player-Intelligence"
    Environment = "Lab"
    Department  = "Player-Development"
  }
}

data "aws_iam_policy_document" "player_development_s3" {

  statement {
    sid     = "ListAuthorizedPlayerDevelopmentPrefixes"
    effect  = "Allow"
    actions = ["s3:ListBucket"]

    resources = [
      aws_s3_bucket.player_intelligence.arn
    ]

    condition {
      test     = "StringLike"
      variable = "s3:prefix"

      values = [
        "player-development",
        "player-development/*",
        "baseball-analytics/reports/player-development",
        "baseball-analytics/reports/player-development/*"
      ]
    }
  }

  statement {
    sid    = "ReadWritePlayerDevelopment"
    effect = "Allow"

    actions = [
      "s3:GetObject",
      "s3:PutObject"
    ]

    resources = [
      "${aws_s3_bucket.player_intelligence.arn}/player-development/*"
    ]
  }

  statement {
    sid     = "ReadPlayerDevelopmentAnalyticsReports"
    effect  = "Allow"
    actions = ["s3:GetObject"]

    resources = [
      "${aws_s3_bucket.player_intelligence.arn}/baseball-analytics/reports/player-development/*"
    ]
  }
}

resource "aws_iam_role_policy" "player_development_s3" {
  name   = "ISACO-PlayerDevelopment-S3Access"
  role   = aws_iam_role.player_development.name
  policy = data.aws_iam_policy_document.player_development_s3.json
}