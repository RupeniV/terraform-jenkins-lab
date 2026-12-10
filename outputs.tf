output "instance_id" {
  value = aws_instance.web.id
}
output "public_ip" {
  value = aws_instance.web.public_ip
}
output "website_url" {
  value = "http://${aws_instance.web.public_ip}"
}
output "bucket_name" {
  value = aws_s3_bucket.demo.bucket
}
output "security_group_id" {
  value = aws_security_group.web_sg.id
}
