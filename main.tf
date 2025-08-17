resource "aws_iam_role" "cluster_ec2_app_role" {
  name = "cluster_ec2-app-cloudwatch-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
      }
    ]
  })
}

resource "aws_iam_role_policy" "cloudwatch_policy" {
  name = "CloudWatchAgentPolicy"
  role = aws_iam_role.cluster_ec2_app_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "cloudwatch:PutMetricData",
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:PutLogEvents",
          "logs:DescribeLogGroups",
          "logs:DescribeLogStreams"
        ]
        Resource = "*"
      }
    ]
  })
}

resource "aws_iam_instance_profile" "cluster_ec2_profile" {
  name = "cluster_ec2-profile"
  role = aws_iam_role.cluster_ec2_app_role.name
}

resource "aws_instance" "cluster_ec2" {
  ami                    = "ami-0becc523130ac9d5d"
  instance_type          = "t3.medium"
  key_name               = var.key_name
  subnet_id              = data.aws_subnets.default.ids[0]
  vpc_security_group_ids = [aws_security_group.cluster_ec2_sg.id]
  iam_instance_profile   = aws_iam_instance_profile.cluster_ec2_profile.name
  user_data              = file("${path.module}/user_data.sh")

  tags = {
    Name  = "cluster-ec2-k3s"
    Role  = "K3s-Cluster"
    Owner = var.lord_of_terraform
  }
}



