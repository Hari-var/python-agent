output "instance_id" {
  description = "EC2 instance ID"
  value       = aws_instance.app_server.id
}

output "public_ip" {
  description = "Public IP of the EC2 instance"
  value       = aws_instance.app_server.public_ip
}

output "app_url" {
  description = "Application URL"
  value       = "http://${aws_instance.app_server.public_ip}:5000"
}

output "instance_type" {
  description = "Instance type (16 GB RAM)"
  value       = aws_instance.app_server.instance_type
}
