variable "instance_id" {
  description = "Omnistrate instance ID. It names every resource of this module."
  type        = string
}

variable "project_id" {
  description = "Nebius project of the deployment cell. The bucket, the service accounts and the groups are created in it."
  type        = string
}

variable "region" {
  description = "Nebius region of the deployment cell, for example us-north1. It selects the S3 endpoint."
  type        = string
}

# The nebius-poc tenant has no STANDARD storage quota in us-north1, and it has
# 10 TiB of ENHANCED_THROUGHPUT quota there. ENHANCED_THROUGHPUT costs more per
# GiB than STANDARD, so set STANDARD in regions that have STANDARD quota.
variable "storage_class" {
  description = "Object Storage class for every object of the bucket: STANDARD or ENHANCED_THROUGHPUT."
  type        = string
  default     = "ENHANCED_THROUGHPUT"
}
