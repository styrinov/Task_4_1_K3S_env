resource "aws_route53_record" "cluster_ec2_dns" {
  zone_id = "Z01110622V9YNHCB0J5FF"
  name    = "k3s-ec2.styrinov.com.ua"
  type    = "A"
  ttl     = 300
  records = [aws_instance.cluster_ec2.public_ip]
}

