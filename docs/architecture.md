# Architektur und technische Entscheidungen

## Überblick

```text
                          Developer Push
                                |
                                v
                    GitLab CI/CD Pipeline
      validate -> bootstrap-ecr -> build-image -> plan -> apply -> smoke-test
                                |
                                v
+----------------------------- AWS eu-central-1 ------------------------------+
|                                                                             |
|  VPC 10.0.0.0/16                                                            |
|  +--------------------------+      +--------------------------+            |
|  | Public Subnet A          |      | Public Subnet B          |            |
|  | (eu-central-1a)          |      | (eu-central-1b)          |            |
|  |                          |      |                          |            |
|  |  EC2 #1 (t3.micro)       |      |  EC2 #2 (t3.micro)       |            |
|  |  Docker Container :3000  |      |  Docker Container :3000  |            |
|  +------------+-------------+      +-------------+------------+            |
|               ^                                  ^                         |
|               |         Application              |                         |
|               +------- Load Balancer :80 --------+                         |
|                        Health Check: /health                               |
|                               ^                                            |
|                        Internet Gateway                                    |
|                                                                            |
|  ECR (Docker Image)    S3 (config.json)    CloudWatch Dashboard            |
|  IAM Role / Instance Profile fuer EC2                                      |
+-----------------------------------------------------------------------------+
                                ^
                                |
                             Browser
```

## Ablauf beim EC2-Start (User Data)

1. Docker installieren und starten
2. IMDSv2-Token holen, Instance ID und AZ aus den Instance-Metadaten lesen
3. `config.json` aus S3 laden
4. Mit der IAM Role bei ECR anmelden (`aws ecr get-login-password`)
5. Image pullen und Container starten – Instance ID, AZ, Image Tag und Config gehen als Environment Variables in den Container

So zeigt das Dashboard live, auf welcher Instanz man gelandet ist – der sichtbare Beweis für das Load Balancing.

## Technische Entscheidungen und Begründungen

**Terraform statt Console-Klicks:** Kernthema des Projekts. Alles versionierbar, reproduzierbar, löschbar. Ein `terraform apply` ersetzt Dutzende manuelle Schritte.

**Zwei Terraform-Bereiche (bootstrap/ecr + platform):** Löst das Henne-Ei-Problem. ECR muss vor dem Image-Push existieren, das Image muss vor dem EC2-Start existieren. Reihenfolge: ECR → Push → Plattform.

**EC2 + Docker statt ECS/EKS:** Kubernetes/ECS wäre für zwei Container Overkill und würde `terraform apply` deutlich verlangsamen. Plain EC2 mit User Data ist transparent, schnell (< 7 Min.) und für die Demo leicht erklärbar.

**Zwei Public Subnets in zwei AZs:** Ein ALB verlangt mindestens zwei AZs. Nebeneffekt: Wir demonstrieren echte Verteilung über Availability Zones.

**Public Subnets ohne NAT Gateway:** Ein NAT Gateway kostet ~0,05 $/h und verlängert das Deployment. Da die EC2-Security-Group eingehend nur den ALB erlaubt, ist das Risiko für eine Demo akzeptabel. In Produktion: private Subnets + NAT.

**Kein SSH:** Es gibt keinen SSH-Port und kein Key Pair. Debugging läuft über `/var/log/user-data.log` (Serial Console). Weniger Angriffsfläche, sauberere Demo-Story.

**ALB Health Check auf /health:** Eigener JSON-Endpoint statt `/`, damit Health Check und Dashboard getrennt sind. Der gleiche Endpoint dient als Smoke Test in der Pipeline.

**S3 für die Config:** Zeigt einen realistischen Pattern: Konfiguration getrennt vom Image. Das Image bleibt generisch, die Config kommt zur Laufzeit aus S3.

**IAM Role mit minimalen Rechten:** Die Instanzen dürfen genau drei Dinge: ECR-Token holen, unser eines Image pullen, unsere eine `config.json` lesen. Kein Access Key liegt auf der Instanz.

**Image Tag = Commit SHA:** `$CI_COMMIT_SHORT_SHA` statt `latest` macht jedes Deployment eindeutig einem Commit zuordenbar.

**Manuelles apply/destroy in der Pipeline:** Automatisches Deployment bei jedem Push wäre für ein Demo-Projekt riskant (Kosten, kaputte Demo). Die manuellen Gates geben Kontrolle, ohne die Automatisierung zu verlieren.

**IMDSv2 required:** Moderne Best Practice gegen SSRF-Angriffe auf den Metadata Service.

## Bewusste Vereinfachungen (und was Produktion anders machen würde)

| Demo | Produktion |
|---|---|
| HTTP (Port 80) | HTTPS mit ACM-Zertifikat |
| 2 feste EC2-Instanzen | Auto Scaling Group |
| Public Subnets | Private Subnets + NAT Gateway |
| Lokaler/GitLab State | S3 Backend mit DynamoDB Locking |
| Ein Environment | dev/staging/prod mit Workspaces oder Verzeichnissen |
