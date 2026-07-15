# Configuracion basica de terraform
terraform {
  required_version = ">= 1.8.0"
  required_providers {
    aws = {
        source = "hashicorp/aws"
        version = "~> 6.0"
    }
  }
}
#Configuracion del provider
provider "aws" {
  #region
  region = "us-east-1"
}

data "aws_vpc" "default" {
  default = true
}

resource "aws_security_group" "web_sg" {
  name        = "terraform-web-sg"
  description = "SG para SSH y HTTP"
  vpc_id      = data.aws_vpc.default.id

}

##reglas de entrada para SSH
resource "aws_vpc_security_group_ingress_rule" "ssh" {
  security_group_id = aws_security_group.web_sg.id
  description       = "Entrada SSH"
  from_port         = 22
  to_port           = 22
  ip_protocol       = "tcp"
  cidr_ipv4         = "0.0.0.0/0"
}

##reglas de entrada para HTTP
resource "aws_vpc_security_group_ingress_rule" "http" {
  security_group_id = aws_security_group.web_sg.id
  description       = "Entrada HTTP"
  from_port         = 80
  to_port           = 80
  ip_protocol       = "tcp"
  cidr_ipv4         = "0.0.0.0/0"
}

##agregamos una regla de salida a internet
resource "aws_vpc_security_group_egress_rule" "internet" {
    security_group_id = aws_security_group.web_sg.id
    description = "Salida a internet"
    ip_protocol = "-1"
    cidr_ipv4 = "0.0.0.0/0"
}


#configuracion de la instancia EC2
resource "aws_instance" "servidor_web" {
  #declarar variables
  ami = "ami-01edba92f9036f76e"
  instance_type = "t2.medium"
  tags = {
    Name = "Mi Servidor Web 2"
  }
  key_name = "mi-par-linux"
  associate_public_ip_address = true
  vpc_security_group_ids = [
    aws_security_group.web_sg.id
  ]
}

#impresion de salida Outputs
output "intancia_id" {
  value = aws_instance.servidor_web.id
}
output "ip_publica" {
    value = aws_instance.servidor_web.public_ip
  
}

resource "aws_s3_bucket" "mi_bucket" {
  bucket = "mi-nombre-de-bucket-unico-777-ev" 

  tags = {
    Name        = "Mi Bucket de Almacenamiento"
    Environment = "Dev"
  }
}

# Crear una instancia de Base de Datos RDS
resource "aws_db_instance" "mi_base_datos" {
  allocated_storage    = 20                  # Almacenamiento mínimo en GB (Capa gratuita)
  max_allocated_storage = 100                 # Permite autoescalado de almacenamiento
  db_name              = "mi_db_produccion"  # Nombre de la base de datos inicial
  engine               = "postgres"          # Motor: postgres, mysql, mariadb, oracle, sqlserver-ex
  engine_version       = "18.3"              # Versión del motor elegido
  instance_class       = "db.t4g.micro"      # Tipo de instancia económico de AWS
  username             = "admin_user"        # Usuario maestro
  password             = "PasswordSeguro123!" # Contraseña maestra (usa variables en producción)
  skip_final_snapshot  = true                # Evita crear un respaldo al destruir (útil para pruebas)
  
  # Asocia el mismo Security Group que creaste antes
  vpc_security_group_ids = [aws_security_group.web_sg.id]
}
