# --------------------------------------------------------------------------------------------------

locals {
  terraform_sub_values = [
    "repo:${var.github_org}/${var.github_repo}:environment:${var.env_name}",
    "repo:${var.github_org}/${var.github_repo2}:environment:${var.env_name}",
    "repo:${var.github_org}/${var.github_repo3}:environment:${var.env_name}"
  ]

  prod_terraform_sub_values = [
    "repo:${var.github_org}/${var.github_repo}:environment:${var.env_name}-plan",
    "repo:${var.github_org}/${var.github_repo2}:environment:${var.env_name}-plan",
    "repo:${var.github_org}/${var.github_repo3}:environment:${var.env_name}-plan"
  ]
}

data "aws_iam_policy_document" "github_actions_assume_role_terraform" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type        = "Federated"
      identifiers = ["arn:aws:iam::${var.account_id}:oidc-provider/token.actions.githubusercontent.com"]
    }

    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:aud"
      values   = ["sts.amazonaws.com"]
    }

    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:sub"
      values = concat(
        local.terraform_sub_values,
        var.env_name == "prod" ? local.prod_terraform_sub_values : []
      )
    }
  }
}

resource "aws_iam_role" "github_actions_backend" {
  name               = "github-actions-backend-${var.env_name}"
  assume_role_policy = data.aws_iam_policy_document.github_actions_assume_role_terraform.json
}

resource "aws_iam_role_policy_attachment" "github_actions_terraform_backend_s3_full_access" {
  role       = aws_iam_role.github_actions_backend.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonS3FullAccess"
}

resource "aws_iam_role_policy_attachment" "github_actions_terraform_backend_iam_full_access" {
  role       = aws_iam_role.github_actions_backend.name
  policy_arn = "arn:aws:iam::aws:policy/IAMFullAccess"
}

resource "aws_iam_role" "github_actions_infra" {
  name               = "github-actions-infra-${var.env_name}"
  assume_role_policy = data.aws_iam_policy_document.github_actions_assume_role_terraform.json
}

resource "aws_iam_role_policy_attachment" "github_actions_terraform_infra_s3_full_access" {
  role       = aws_iam_role.github_actions_infra.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonS3FullAccess"
}

resource "aws_iam_role_policy_attachment" "github_actions_terraform_infra_ecr_full_access" {
  role       = aws_iam_role.github_actions_infra.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryFullAccess"
}

# --------------------------------------------------------------------------------------------------

locals {
  prod_ecr_sub_values = [
    "repo:${var.github_org}/${var.github_repo3}:ref:refs/heads/main",
    "repo:${var.github_org}/${var.github_repo3}:ref:refs/tags/v?",
    "repo:${var.github_org}/${var.github_repo3}:ref:refs/tags/v??",
    "repo:${var.github_org}/${var.github_repo3}:ref:refs/tags/v???"
  ]
}

data "aws_iam_policy_document" "github_actions_assume_role_ecr" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type        = "Federated"
      identifiers = ["arn:aws:iam::${var.account_id}:oidc-provider/token.actions.githubusercontent.com"]
    }

    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:aud"
      values   = ["sts.amazonaws.com"]
    }

    condition {
      test     = "StringLike"
      variable = "token.actions.githubusercontent.com:sub"
      values = concat(
        var.env_name == "prod" ? local.prod_ecr_sub_values : []
      )
    }
  }
}

resource "aws_iam_role" "github_actions_app" {
  name               = "github-actions-app-${var.env_name}"
  assume_role_policy = data.aws_iam_policy_document.github_actions_assume_role_ecr.json
}

resource "aws_iam_role_policy_attachment" "github_actions_ecr_push_ecr_power_user_access" {
  role       = aws_iam_role.github_actions_app.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryPowerUser"
}

# --------------------------------------------------------------------------------------------------

resource "aws_iam_openid_connect_provider" "github" {
  count = var.env_name == "prod" ? 1 : 0

  url             = "https://token.actions.githubusercontent.com"
  client_id_list  = ["sts.amazonaws.com"]
  thumbprint_list = ["6938fd4d98bab03faadb97b34396831e3780aea1", "1c58a3a8518e8759bf075b76b750d4f2df264fcd"]
}

# --------------------------------------------------------------------------------------------------
