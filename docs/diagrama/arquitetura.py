"""Diagrama de arquitetura como código (biblioteca `diagrams` + Graphviz).

Gera docs/img/arquitetura-aws.png. Para regenerar, a partir da raiz do repositório:

    pip install diagrams      # requer o Graphviz instalado (comando `dot`)
    python docs/diagrama/arquitetura.py
"""

from pathlib import Path

from diagrams import Cluster, Diagram, Edge
from diagrams.aws.compute import EC2
from diagrams.aws.database import RDS
from diagrams.aws.general import Users
from diagrams.aws.network import InternetGateway, PrivateSubnet, PublicSubnet
from diagrams.aws.security import IAM
from diagrams.onprem.container import Docker

SAIDA = Path(__file__).resolve().parent.parent / "img" / "arquitetura-aws"

grafo = {"fontsize": "15", "pad": "0.4", "nodesep": "0.6", "ranksep": "1.0", "labelloc": "t"}

with Diagram(
    "Moodle na AWS (Learner Lab, us-east-1)",
    filename=str(SAIDA),
    outformat="png",
    show=False,
    direction="LR",
    graph_attr=grafo,
):
    usuarios = Users("Usuários\n(navegador)")

    with Cluster("VPC moodle-challenge — 10.0.0.0/16"):
        igw = InternetGateway("Internet Gateway")

        with Cluster("us-east-1a"):
            with Cluster("Subnet pública 10.0.1.0/24 · RT pública (0.0.0.0/0 → IGW)"):
                with Cluster("sg-app: 80 de 0.0.0.0/0 · 22 só do IP autorizado (opcional)"):
                    ec2 = EC2("EC2 t3.micro\nAmazon Linux 2023\nIMDSv2 · EBS cifrado")
                    moodle = Docker("Moodle 4.1\n(container, porta 80)")
            with Cluster("Subnet privada 10.0.101.0/24 · RT privada (só rota local)"):
                with Cluster("sg-db: 5432 só de sg-app · sem egresso"):
                    rds = RDS("RDS PostgreSQL 15\ndb.t3.micro · 20 GB\nprivado · cifrado")

        with Cluster("us-east-1b (2ª AZ, exigida pelo DB Subnet Group)"):
            with Cluster("Subnet pública 10.0.2.0/24 · RT pública"):
                PublicSubnet("sem instância\n(reserva p/ ALB)")
            with Cluster("Subnet privada 10.0.102.0/24 · RT privada"):
                PrivateSubnet("sem instância\n(standby futuro)")

    perfil = IAM("LabInstanceProfile\n(pré-existente)")

    usuarios >> Edge(label="HTTP :80", color="darkgreen") >> igw
    igw >> Edge(label="HTTP :80", color="darkgreen") >> ec2
    ec2 - Edge(style="dotted") - moodle
    moodle >> Edge(label="PostgreSQL :5432", color="firebrick") >> rds
    perfil >> Edge(style="dashed", label="perfil da instância") >> ec2
