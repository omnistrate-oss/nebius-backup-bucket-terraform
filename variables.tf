variable "instance_id" {
  description = "Omnistrate instance ID. It names every resource of this module."
  type        = string
}

variable "project_id" {
  description = "Nebius project for the bucket, the service accounts and the groups when project_ids_by_region has no entry for region."
  type        = string
  default     = ""
}

# One project per region, so that each instance gets its bucket in the project
# of its own region. An entry here takes precedence over project_id.
variable "project_ids_by_region" {
  description = "Map from Nebius region to the project that holds the backup buckets of that region."
  type        = map(string)
  default     = {}
}

variable "region" {
  description = "Nebius region of the deployment cell, for example us-north1. It selects the S3 endpoint."
  type        = string
}

# A bucket can use STANDARD only in regions where the tenant has STANDARD
# storage quota. ENHANCED_THROUGHPUT costs more per GiB than STANDARD, so set
# STANDARD in regions that have STANDARD quota.
variable "storage_class" {
  description = "Object Storage class for every object of the bucket, STANDARD or ENHANCED_THROUGHPUT, when storage_class_by_region has no entry for region."
  type        = string
  default     = "ENHANCED_THROUGHPUT"
}

variable "storage_class_by_region" {
  description = "Map from Nebius region to the Object Storage class of the buckets in that region. An entry here takes precedence over storage_class."
  type        = map(string)
  default     = {}
}
