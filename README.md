# nebius-backup-bucket-terraform

This Terraform module creates a Nebius Object Storage bucket and the credentials that one instance
of an Omnistrate managed service on Nebius uses for it. The Omnistrate plans run the module once per
instance. The Postgres plan archives WAL and base backups to the bucket with the CloudNativePG
Barman Cloud plugin, the MySQL plan stores its XtraBackup backups there, and the Kafka plan uses the
bucket for tiered storage.

The module was first published as `omnistrate-oss/nebius-postgres-backup-terraform`. That
repository keeps its history and stays available, so plans that pin one of its commits keep
working. This repository holds the same history, so every commit of the old repository has the same
SHA here.

## Resources

For one instance, the module creates:

- a bucket named after the instance, with every object in the configured storage class;
- a writer service account, group and access key with `storage.editor` on the bucket only, used by
  the instance to write its backups or its tiered data;
- a reader service account, group and access key with `storage.viewer` on the bucket only, used
  when another instance restores from this instance's backups.

Each group receives its role through an access permit on the bucket, which covers both bucket-level
calls such as `HeadBucket` and the objects of the bucket. Neither key can list or reach other
buckets.

The bucket has no bucket policy. Nebius counts every bucket policy against the
`iam.storageaccesspolicy.count` quota, which is 10 per region, and does not count access permits.
Commits up to `a948c1c` also set a bucket policy with the same two grants. Upgrading an instance from
such a commit removes the policy in place: the bucket keeps its ID and its objects, and the region's
policy count drops by one.

## Inputs

| Name | Description |
| --- | --- |
| `instance_id` | Omnistrate instance ID. It names every resource of the module. |
| `name_suffix` | Suffix of the resource names, which are `<instance_id>-<name_suffix>` plus `-writer` or `-reader`. The default is `pg-backup`, which the Postgres and MySQL plans use. The Kafka plan sets `kafka-ts` for its tiered storage bucket. |
| `region` | Nebius region of the deployment cell, for example `us-north1`. It selects the project, the storage class and the S3 endpoint. |
| `project_ids_by_region` | Map from region to the project that holds the buckets of that region. |
| `project_id` | Project to use when `project_ids_by_region` has no entry for `region`. |
| `storage_class_by_region` | Map from region to `STANDARD` or `ENHANCED_THROUGHPUT`. Use `ENHANCED_THROUGHPUT` in regions where the tenant has no `STANDARD` quota. |
| `storage_class` | Class to use when `storage_class_by_region` has no entry for `region`. The default is `ENHANCED_THROUGHPUT`. |

The module fails at plan time when neither `project_ids_by_region` nor `project_id` gives a project
for `region`.

## Outputs

`bucket_name`, `bucket_region`, `project_id`, `s3_endpoint` (`https://storage.<region>.nebius.cloud`),
`writer_access_key_id`, `writer_secret_access_key`, `reader_access_key_id` and
`reader_secret_access_key`. The secret keys are marked sensitive.

## Deleting

Nebius refuses to delete a bucket that still holds objects. The Omnistrate delete workflow empties
the bucket before Terraform destroys it.

## Renaming resources

Every resource name contains `name_suffix`, and Nebius replaces a bucket whose name changes. A plan
must therefore never change `name_suffix` for an instance that already has a bucket, because the
upgrade would destroy the bucket together with its backups. A plan that wants a different suffix can
use it only for instances created after the change.
