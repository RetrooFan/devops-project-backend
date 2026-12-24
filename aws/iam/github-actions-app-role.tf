locals {
  prod_version_sub_values = [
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
        var.env_name == "prod" ? local.prod_version_sub_values : []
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
