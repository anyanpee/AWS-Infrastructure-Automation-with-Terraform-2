# Create DB subnet group
resource "aws_db_subnet_group" "ACS-rds" {
    name       = "acs-rds"
    subnet_ids = [aws_subnet.private[2].id, aws_subnet.private[3].id]

    tags = merge(
        var.tags,
        {
            Name = "ACS-rds"
        }
    )
}

# Create RDS instance
resource "aws_db_instance" "ACS-rds" {
    allocated_storage      = 20
    storage_type          = "gp2"
    engine                = "mysql"
    engine_version        = "8.0"
    instance_class        = "db.t3.micro"
    identifier            = "acs-database"
    db_name               = "acsdb"
    username              = var.db_username
    password              = var.db_password
    parameter_group_name  = "default.mysql8.0"
    db_subnet_group_name  = aws_db_subnet_group.ACS-rds.name
    vpc_security_group_ids = [aws_security_group.datalayer-sg.id]
    backup_retention_period = 0
    multi_az              = false
    publicly_accessible   = false
    storage_encrypted     = true
    kms_key_id           = aws_kms_key.ACS-kms.arn
    monitoring_interval   = 0
    skip_final_snapshot  = true

    tags = merge(
        var.tags,
        {
            Name = "ACS-Database"
        }
    )
}