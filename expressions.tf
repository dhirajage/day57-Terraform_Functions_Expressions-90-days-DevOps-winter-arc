locals {
  env_keys = keys(var.environments)

  # 1. length() to count environments
  env_count = length(var.environments)

  # 2. upper() and lower() transformations
  sample_upper = upper("winter arc day 57")
  sample_lower = lower("WINTER ARC DAY 57")

  # 3. join() to combine environment names
  joined_envs = join(", ", local.env_keys)

  # 4. Conditional expression: identify production vs non-production
  env_classifications = {
    for k, v in var.environments :
    k => (k == "prod" ? "production" : "non-production")
  }

  # 5. for expression returning uppercase environment names
  uppercase_env_names = [for k in local.env_keys : upper(k)]

  # 6. lookup() to retrieve a map value with a default
  instance_sizes = {
    dev  = "small"
    prod = "large"
  }
  test_size    = lookup(local.instance_sizes, "test", "medium")
  staging_size = lookup(local.instance_sizes, "staging", "medium")
}

output "expression_summary" {
  value = {
    env_count           = local.env_count
    sample_upper        = local.sample_upper
    sample_lower        = local.sample_lower
    joined_envs         = local.joined_envs
    env_classifications = local.env_classifications
    uppercase_env_names = local.uppercase_env_names
    test_size           = local.test_size
    staging_size        = local.staging_size
  }
}