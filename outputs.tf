output "bucket_name" {
  value = nebius_storage_v1_bucket.backups.name
}

output "bucket_region" {
  value = var.region
}

output "project_id" {
  value = local.project_id
}

# Nebius serves the S3 API at one endpoint per region.
output "s3_endpoint" {
  value = "https://storage.${var.region}.nebius.cloud"
}

output "writer_access_key_id" {
  value = nebius_iam_v2_access_key.writer.status.aws_access_key_id
}

output "writer_secret_access_key" {
  value     = nebius_iam_v2_access_key.writer.status.secret
  sensitive = true
}

output "reader_access_key_id" {
  value = nebius_iam_v2_access_key.reader.status.aws_access_key_id
}

output "reader_secret_access_key" {
  value     = nebius_iam_v2_access_key.reader.status.secret
  sensitive = true
}
