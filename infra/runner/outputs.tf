output "runner_instance_id" {
  description = "ID der Runner-Instanz"
  value       = aws_instance.runner.id
}

output "runner_public_ip" {
  description = "Public IP des Runners (nur zur Info - eingehend ist alles zu)"
  value       = aws_instance.runner.public_ip
}
