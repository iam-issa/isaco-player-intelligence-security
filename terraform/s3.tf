resource "aws_s3_bucket" "player_intelligence" {
  bucket = "isaco-player-intelligence-lab-7q4m2x"

  tags = {
    Project     = "ISACO-Player-Intelligence"
    Environment = "Lab"
  }
}

resource "aws_s3_bucket_public_access_block" "player_intelligence" {
  bucket = aws_s3_bucket.player_intelligence.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}