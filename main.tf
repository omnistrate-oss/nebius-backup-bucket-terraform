# Object storage for one instance of an Omnistrate managed service on Nebius.
#
# The module creates one Nebius Object Storage bucket and two credentials for it.
# The writer credential belongs to the instance, which writes its backups (or,
# for Kafka, its tiered log segments) with it. The reader credential can only
# list and read objects of this bucket. A backup workflow can record it in the
# snapshot metadata, so that a restore into a new instance can read the backups
# of this instance.
#
# Nebius grants bucket access to IAM groups. Each credential therefore has its
# own service account and its own group. An access permit on the bucket grants
# each group its role on the bucket and on all of its objects: the writer can
# check the bucket and list, read, write and delete its objects, and the reader
# can check the bucket and list and read its objects. Neither can list or reach
# other buckets.
#
# The bucket has no bucket policy. Each bucket policy counts against the
# iam.storageaccesspolicy.count quota, which is 10 per region, while access
# permits do not. Removing the policy from an existing bucket is an in-place
# update that keeps the bucket and its objects.

locals {
  name          = "${var.instance_id}-${var.name_suffix}"
  project_id    = lookup(var.project_ids_by_region, var.region, var.project_id)
  storage_class = lookup(var.storage_class_by_region, var.region, var.storage_class)
}

resource "terraform_data" "project_check" {
  lifecycle {
    precondition {
      condition     = local.project_id != ""
      error_message = "No project for region ${var.region}: set project_ids_by_region or project_id."
    }
  }
}

resource "nebius_iam_v1_service_account" "writer" {
  parent_id   = local.project_id
  name        = "${local.name}-writer"
  description = "Barman Cloud writer for the backups of ${var.instance_id}"
}

resource "nebius_iam_v1_group" "writer" {
  parent_id = local.project_id
  name      = "${local.name}-writer"
}

resource "nebius_iam_v1_group_membership" "writer" {
  parent_id = nebius_iam_v1_group.writer.id
  member_id = nebius_iam_v1_service_account.writer.id
}

resource "nebius_iam_v1_service_account" "reader" {
  parent_id   = local.project_id
  name        = "${local.name}-reader"
  description = "Read-only access to the backups of ${var.instance_id}, used by restores"
}

resource "nebius_iam_v1_group" "reader" {
  parent_id = local.project_id
  name      = "${local.name}-reader"
}

resource "nebius_iam_v1_group_membership" "reader" {
  parent_id = nebius_iam_v1_group.reader.id
  member_id = nebius_iam_v1_service_account.reader.id
}

resource "nebius_storage_v1_bucket" "backups" {
  parent_id         = local.project_id
  name              = local.name
  versioning_policy = "DISABLED"

  # force_storage_class makes the bucket ignore the x-amz-storage-class header,
  # so every upload uses the class that has quota.
  default_storage_class = local.storage_class
  force_storage_class   = true
}

# The access permits are scoped to this bucket and are the only grants of the
# two groups.
resource "nebius_iam_v1_access_permit" "writer" {
  parent_id   = nebius_iam_v1_group.writer.id
  resource_id = nebius_storage_v1_bucket.backups.id
  role        = "storage.editor"
}

resource "nebius_iam_v1_access_permit" "reader" {
  parent_id   = nebius_iam_v1_group.reader.id
  resource_id = nebius_storage_v1_bucket.backups.id
  role        = "storage.viewer"
}

# INLINE returns the secret in the API response so that Terraform can output it.
resource "nebius_iam_v2_access_key" "writer" {
  parent_id            = local.project_id
  name                 = "${local.name}-writer"
  description          = "S3 access key of the Barman Cloud writer for ${var.instance_id}"
  secret_delivery_mode = "INLINE"
  account = {
    service_account = {
      id = nebius_iam_v1_service_account.writer.id
    }
  }
  depends_on = [nebius_iam_v1_group_membership.writer, nebius_iam_v1_access_permit.writer]
}

resource "nebius_iam_v2_access_key" "reader" {
  parent_id            = local.project_id
  name                 = "${local.name}-reader"
  description          = "Read-only S3 access key for restores from ${var.instance_id}"
  secret_delivery_mode = "INLINE"
  account = {
    service_account = {
      id = nebius_iam_v1_service_account.reader.id
    }
  }
  depends_on = [nebius_iam_v1_group_membership.reader, nebius_iam_v1_access_permit.reader]
}
