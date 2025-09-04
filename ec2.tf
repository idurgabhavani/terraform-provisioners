resource "aws_instance" "web" {
  ami           = "ami-00ca32bbc84273381"
  instance_type = "t2.micro"
  vpc_security_group_ids = [aws_security_group.roboshop-all.id]# this means list
  key_name      = "bhavani" # The name of your existing AWS key pair

  tags = {
    Name = "provisioners"  # this will be our instance name 
  }

provisioner "local-exec" {

    command = "echo this will excute at the time of creation, you can trigger other system like email and sending alterts " # self= aws_instance.web
}

provisioner "local-exec" {

    command = "echo ${self.private_ip} > inventory" # self= aws_instance.web
}

# provisioner "local-exec" {

#     command = "ansible-playbook -i inventory web.yaml" # self= aws_instance.web
# }

provisioner "local-exec" {

    command = "echo this will excute at the time of destroy, you can trigger other system like email and sending alterts " 
    when = destroy# self= aws_instance.web
}

connection {
  type     = "ssh"
  user     = "ec2-user"
  private_key = file("D:/DevOps/DurgaBhavani/newyear2025/durga.pem")
  #password = ""
  host     = self.public_ip
}

provisioner "remote-exec" {
    inline = [

      #"echo 'this is from remote exec' > /tmp/remote.txt",
      "sudo yum install nginx -y",
      "sudo systemctl start nginx"
    ]
  }
}



resource "aws_security_group" "roboshop-all" { #this is terraform name,for terraform reference onnly
    name        = "provisioner" # this is aws name
    description = "var.sg-description"
    #vpc_id      = aws_vpc.main.id


    ingress {
        description      = "Allow all ports"
        from_port        = 22 # 0 means all ports
        to_port          = 22
        protocol         = "tcp"
        cidr_blocks      = ["0.0.0.0/0"]
       # ipv6_cidr_blocks = ["::/0"]
    }

    ingress {
        description      = "Allow all ports"
        from_port        = 80 # 0 means all ports
        to_port          = 80
        protocol         = "tcp"
        cidr_blocks      = ["0.0.0.0/0"]
       # ipv6_cidr_blocks = ["::/0"]
    }

    egress {
        from_port        = 0
        to_port          = 0
        protocol         = "-1"
        cidr_blocks      = ["0.0.0.0/0"]
        #ipv6_cidr_blocks = ["::/0"]
    }

    tags = {

        Name = "provsioner"
    }
}


