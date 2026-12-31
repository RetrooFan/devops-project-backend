resource "aws_rolesanywhere_trust_anchor" "k3s_ecr_pull_trust_anchor" {
  name    = "k3s-ecr-pull-trust-anchor-${var.env_name}"
  enabled = true

  source {
    source_type = "CERTIFICATE_BUNDLE"

    source_data {
      x509_certificate_data = file("./certs/ca-${var.env_name}.crt")
    }
  }
}

data "aws_iam_policy_document" "k3s_ecr_pull_assume_role" {
  statement {
    sid    = "AllowRolesAnywhereAssumeRole"
    effect = "Allow"
    actions = [
      "sts:AssumeRole",
      "sts:TagSession",
      "sts:SetSourceIdentity",
    ]

    principals {
      type        = "Service"
      identifiers = ["rolesanywhere.amazonaws.com"]
    }

    condition {
      test     = "ArnEquals"
      variable = "aws:SourceArn"
      values   = [aws_rolesanywhere_trust_anchor.k3s_ecr_pull_trust_anchor.arn]
    }

    condition {
      test     = "StringEquals"
      variable = "aws:PrincipalTag/x509Subject/CN"
      values   = ["k3s-ecr-client"]
    }
  }
}

resource "aws_iam_role" "k3s_ecr_pull" {
  name               = "k3s-ecr-pull-${var.env_name}"
  assume_role_policy = data.aws_iam_policy_document.k3s_ecr_pull_assume_role.json
}

resource "aws_iam_role_policy_attachment" "k3s_ecr_pull_ecr_pull_only" {
  role       = aws_iam_role.k3s_ecr_pull.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryPullOnly"
}

resource "aws_rolesanywhere_profile" "ecr_pull" {
  name             = "k3s-ecr-pull-${var.env_name}"
  enabled          = true
  duration_seconds = 3600
  role_arns        = [aws_iam_role.k3s_ecr_pull.arn]
}
