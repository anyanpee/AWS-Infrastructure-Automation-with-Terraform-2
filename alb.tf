# External Application Load Balancer for reverse proxy nginx
resource "aws_lb" "ext-alb" {
    name               = "ext-alb"
    internal           = false
    security_groups    = [aws_security_group.ext-alb-sg.id]
    subnets            = [aws_subnet.public[0].id, aws_subnet.public[1].id]
    
    tags = merge(
        var.tags,
        {
            Name = "ACS-ext-alb"
        }
    )

    ip_address_type    = "ipv4"
    load_balancer_type = "application"
}

# Target group for nginx
resource "aws_lb_target_group" "nginx-tgt" {
    health_check {
        interval            = 10
        path                = "/healthstatus"
        protocol            = "HTTP"
        timeout             = 5
        healthy_threshold   = 5
        unhealthy_threshold = 2
    }
    
    name        = "nginx-tgt"
    port        = 80
    protocol    = "HTTP"
    target_type = "instance"
    vpc_id      = aws_vpc.main.id
}

# Listener for nginx target group
resource "aws_lb_listener" "nginx-listner" {
    load_balancer_arn = aws_lb.ext-alb.arn
    port              = "80"
    protocol          = "HTTP"

    default_action {
        type             = "forward"
        target_group_arn = aws_lb_target_group.nginx-tgt.arn
    }
}

# ----------------------------
# Internal Load Balancer for webservers
# ----------------------------

resource "aws_lb" "ialb" {
    name            = "ialb"
    internal        = true
    security_groups = [aws_security_group.int-alb-sg.id]
    subnets         = [aws_subnet.private[0].id, aws_subnet.private[1].id]

    tags = merge(
        var.tags,
        {
            Name = "ACS-int-alb"
        }
    )

    ip_address_type    = "ipv4"
    load_balancer_type = "application"
}

# Target group for wordpress
resource "aws_lb_target_group" "wordpress-tgt" {
    health_check {
        interval            = 10
        path                = "/"
        protocol            = "HTTP"
        timeout             = 5
        healthy_threshold   = 5
        unhealthy_threshold = 2
    }

    name        = "wordpress-tgt"
    port        = 80
    protocol    = "HTTP"
    target_type = "instance"
    vpc_id      = aws_vpc.main.id
}

# Target group for tooling
resource "aws_lb_target_group" "tooling-tgt" {
    health_check {
        interval            = 10
        path                = "/"
        protocol            = "HTTP"
        timeout             = 5
        healthy_threshold   = 5
        unhealthy_threshold = 2
    }

    name        = "tooling-tgt"
    port        = 80
    protocol    = "HTTP"
    target_type = "instance"
    vpc_id      = aws_vpc.main.id
}

# Listener for internal ALB
resource "aws_lb_listener" "web-listener" {
    load_balancer_arn = aws_lb.ialb.arn
    port              = "80"
    protocol          = "HTTP"

    default_action {
        type             = "forward"
        target_group_arn = aws_lb_target_group.wordpress-tgt.arn
    }
}

# Listener rule for tooling target
resource "aws_lb_listener_rule" "tooling-listener" {
    listener_arn = aws_lb_listener.web-listener.arn
    priority     = 99

    action {
        type             = "forward"
        target_group_arn = aws_lb_target_group.tooling-tgt.arn
    }

    condition {
        path_pattern {
            values = ["/tooling*"]
        }
    }
}