output "mesh_id" {
  description = "ID del App Mesh"
  value       = aws_appmesh_mesh.main.id
}

output "mesh_arn" {
  description = "ARN del App Mesh"
  value       = aws_appmesh_mesh.main.arn
}

output "virtual_node_name" {
  description = "Nombre del nodo virtual creado"
  value       = aws_appmesh_virtual_node.service_node.name
}