#!/bin/bash
# This script runs the list checks command to create four text files with the latest checks. Run this from the project root.

# Capture the Prowler version used to generate the check lists
PROWLER_VERSION=$(prowler --version 2>&1 | sed 's/\x1b\[[0-9;]*m//g' | head -n 1)
VERSION_HEADER="# Generated with ${PROWLER_VERSION} on $(date -u '+%Y-%m-%d %H:%M:%S UTC')"

# Get basic checks
echo "${VERSION_HEADER}" > ./checks/basic_checks.txt
prowler aws --no-banner \
    --list-checks -c \
    account_maintain_current_contact_details \
    awslambda_function_using_supported_runtimes \
    cloudtrail_multi_region_enabled \
    config_recorder_all_regions_enabled \
    ec2_securitygroup_allow_ingress_from_internet_to_any_port \
    guardduty_is_enabled \
    iam_password_policy_lowercase \
    iam_password_policy_number \
    iam_password_policy_symbol \
    iam_password_policy_uppercase \
    iam_root_mfa_enabled \
    iam_rotate_access_key_90_days \
    s3_bucket_public_access \
    | sed 's/\x1b\[[0-9;]*m//g' \
    >> ./checks/basic_checks.txt

# Get intermediate checks
echo "${VERSION_HEADER}" > ./checks/intermediate_checks.txt
prowler aws --no-banner \
    --list-checks \
    --severity critical high \
    | sed 's/\x1b\[[0-9;]*m//g' \
    >> ./checks/intermediate_checks.txt

# Get full checks
echo "${VERSION_HEADER}" > ./checks/full_checks.txt
prowler aws --no-banner \
    --list-checks \
    | sed 's/\x1b\[[0-9;]*m//g' \
    >> ./checks/full_checks.txt

# Get post-quantum cryptography (PQC) readiness checks
echo "${VERSION_HEADER}" > ./checks/pqc_checks.txt
prowler aws --no-banner \
    --list-checks -c \
    elbv2_listener_pqc_tls_enabled \
    apigateway_domain_name_pqc_tls_enabled \
    cloudfront_distributions_pqc_tls_enabled \
    transfer_server_pqc_ssh_kex_enabled \
    acmpca_certificate_authority_pqc_key_algorithm \
    rolesanywhere_trust_anchor_pqc_pki \
    | sed 's/\x1b\[[0-9;]*m//g' \
    >> ./checks/pqc_checks.txt
