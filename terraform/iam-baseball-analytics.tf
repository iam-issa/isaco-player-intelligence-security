data "aws_iam_policy_document" "baseball_analytics_trust" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type = "AWS"

      identifiers = [
        "arn:aws:iam::352333569463:user/isaco-analytics-test"
      ]
    }
  }
}

resource "aws_iam_role" "baseball_analytics" {
  name                 = "ISACO-BaseballAnalyticsRole"
  description          = "Temporary role for ISACO Baseball Research and Analytics access to authorized baseball data and analytics-owned S3 resources."
  assume_role_policy   = data.aws_iam_policy_document.baseball_analytics_trust.json
  max_session_duration = 3600

  tags = {
    Project     = "ISACO-Player-Intelligence"
    Environment = "Lab"
    Department  = "Baseball-Analytics"
  }
}

data "aws_iam_policy_document" "baseball_analytics_s3" {

  statement {
    sid     = "ListAuthorizedAnalyticsPrefixes"
    effect  = "Allow"
    actions = ["s3:ListBucket"]

    resources = [
      aws_s3_bucket.player_intelligence.arn
    ]

    condition {
      test     = "StringLike"
      variable = "s3:prefix"

      values = [
        "baseball-analytics",
        "baseball-analytics/*",
        "pro-scouting/player-evaluations",
        "pro-scouting/player-evaluations/*",
        "amateur-scouting/player-evaluations",
        "amateur-scouting/player-evaluations/*",
        "international-scouting/prospect-reports",
        "international-scouting/prospect-reports/*",
        "player-development/development-plans",
        "player-development/development-plans/*",
        "player-development/progress-reports",
        "player-development/progress-reports/*",
        "systems/schemas",
        "systems/schemas/*"
      ]
    }
  }

  statement {
    sid    = "ReadWriteBaseballAnalytics"
    effect = "Allow"

    actions = [
      "s3:GetObject",
      "s3:PutObject"
    ]

    resources = [
      "${aws_s3_bucket.player_intelligence.arn}/baseball-analytics/*"
    ]
  }

  statement {
    sid     = "ReadAuthorizedBusinessInputs"
    effect  = "Allow"
    actions = ["s3:GetObject"]

    resources = [
      "${aws_s3_bucket.player_intelligence.arn}/pro-scouting/player-evaluations/*",
      "${aws_s3_bucket.player_intelligence.arn}/amateur-scouting/player-evaluations/*",
      "${aws_s3_bucket.player_intelligence.arn}/international-scouting/prospect-reports/*",
      "${aws_s3_bucket.player_intelligence.arn}/player-development/development-plans/*",
      "${aws_s3_bucket.player_intelligence.arn}/player-development/progress-reports/*",
      "${aws_s3_bucket.player_intelligence.arn}/systems/schemas/*"
    ]
  }
}

resource "aws_iam_role_policy" "baseball_analytics_s3" {
  name   = "ISACO-BaseballAnalyticsRolePolicy"
  role   = aws_iam_role.baseball_analytics.name
  policy = data.aws_iam_policy_document.baseball_analytics_s3.json
}