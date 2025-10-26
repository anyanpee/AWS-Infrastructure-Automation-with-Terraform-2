# SSL Certificate - COMMENTED OUT to avoid validation timeout
# Uncomment when you have a real domain for validation

# resource "aws_acm_certificate" "example" {
#     domain_name       = "example.com"
#     subject_alternative_names = ["*.example.com"]
#     validation_method = "EMAIL"
#     
#     validation_option {
#         domain_name       = "example.com"
#         validation_domain = "example.com"
#     }
#     
#     tags = merge(
#         var.tags,
#         {
#             Name = "demo-certificate"
#         }
#     )
#     
#     lifecycle {
#         create_before_destroy = true
#     }
# }

# Note: Certificate validation requires domain ownership
# For learning purposes, we'll skip SSL to avoid timeout errors