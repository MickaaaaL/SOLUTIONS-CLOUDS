output "instance_id" {
  description = "Identifiant de l'instance EC2 créée."
  value       = aws_instance.lab3_5.id
}

output "public_ip" {
  description = "Adresse IP publique de l'instance EC2."
  value       = aws_instance.lab3_5.public_ip
}

output "public_dns" {
  description = "Nom DNS public de l'instance EC2."
  value       = aws_instance.lab3_5.public_dns
}

output "ssh_command" {
  description = "Commande SSH pour se connecter à l'instance."
  value       = "ssh -i ${pathexpand(var.private_key_path)} ec2-user@${aws_instance.lab3_5.public_ip}"
}
