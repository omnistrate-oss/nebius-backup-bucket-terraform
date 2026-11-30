# nebius-postgres-backup-terraform

This Terraform module creates the Nebius Object Storage bucket and the credentials that the
Omnistrate Postgres (CloudNativePG) service on Nebius uses for backups. The Omnistrate plan runs
the module once per instance, and the CNPG Barman Cloud plugin archives WAL and base backups to
the bucket.

## Resources

For one instance, the module creates:

- a bucket named after the instance, with every object in the configured storage class;
- a writer service account, group and access key with `storage.editor` on the bucket only, used by
  Barman for WAL archiving and backups;
- a reader service account, group and access key with `storage.viewer` on the bucket only, used
  when another instance restores from this instance's backups.

The bucket policy is the only grant that either group receives. Neither key can list or reach other
buckets.

## Inputs

| Name | Description |
| --- | --- |
| `instance_id` | Omnistrate instance ID. It names every resource of the module. |
| `project_id` | Nebius project of the deployment cell. |
| `region` | Nebius region of the deployment cell, for example `us-north1`. It selects the S3 endpoint. |
| `storage_class` | `STANDARD` or `ENHANCED_THROUGHPUT`. |

## Outputs

`bucket_name`, `bucket_region`, `s3_endpoint` (`https://storage.<region>.nebius.cloud`),
`writer_access_key_id`, `writer_secret_access_key`, `reader_access_key_id` and
`reader_secret_access_key`. The secret keys are marked sensitive.

## Deleting

Nebius refuses to delete a bucket that still holds objects. The Omnistrate delete workflow empties
the bucket before Terraform destroys it.
