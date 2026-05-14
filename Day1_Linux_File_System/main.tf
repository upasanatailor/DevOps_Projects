resource "aws_instance" "devops_lab" {
    ami           = "ami-091138d0f0d41ff90"
    instance_type = "t2.micro"
    
    tags = {
        Name = "DevOps Lab Instance"
    }
  
}