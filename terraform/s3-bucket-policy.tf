data "aws_iam_policy_document" "player_intelligence_https_only" {
  statement {
    sid    = "DenyInsecureTransport"
    effect = "Deny"

    principals {
      type        = "*"
      identifiers = ["*"]
    }

    actions = [
      "s3:*"
    ]

    resources = [
      aws_s3_bucket.player_intelligence.arn,
      "${aws_s3_bucket.player_intelligence.arn}/*"
    ]

    condition {
      test     = "Bool"
      variable = "aws:SecureTransport"
      values   = ["false"]
    }
  }
}

resource "aws_s3_bucket_policy" "player_intelligence_https_only" {
  bucket = aws_s3_bucket.player_intelligence.id
  policy = data.aws_iam_policy_document.player_intelligence_https_only.json
}