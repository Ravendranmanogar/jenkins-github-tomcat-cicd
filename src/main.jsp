
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.net.*" %>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <title>Ravendran M | Cloud & DevOps Engineer</title>

    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }

        body {
            font-family: Arial, sans-serif;
            background: #f1f5f9;
            color: #1e293b;
            line-height: 1.6;
        }

        .header {
            background: linear-gradient(135deg, #0f172a, #1e40af);
            color: white;
            text-align: center;
            padding: 55px 20px;
        }

        .header h1 {
            font-size: 38px;
            margin-bottom: 10px;
        }

        .header h2 {
            font-size: 23px;
            color: #93c5fd;
            margin-bottom: 12px;
        }

        .header p {
            color: #e2e8f0;
            font-size: 16px;
        }

        .container {
            max-width: 1050px;
            margin: 30px auto;
            padding: 0 20px;
        }

        .section {
            background: white;
            padding: 28px;
            margin-bottom: 22px;
            border-radius: 12px;
            box-shadow: 0 3px 12px rgba(0,0,0,0.06);
        }

        .section h2 {
            color: #1d4ed8;
            margin-bottom: 15px;
            border-bottom: 2px solid #dbeafe;
            padding-bottom: 8px;
        }

        .section p {
            color: #475569;
        }

        ul {
            padding-left: 25px;
        }

        li {
            margin: 9px 0;
            color: #475569;
        }

        .project {
            padding: 15px;
            margin: 12px 0;
            background: #f8fafc;
            border-left: 4px solid #2563eb;
            border-radius: 5px;
        }

        .project h3 {
            color: #1e3a8a;
            margin-bottom: 5px;
        }

        .server {
            background: #eff6ff;
            padding: 18px;
            border-radius: 8px;
            margin-top: 12px;
        }

        .server p {
            margin: 5px 0;
            color: #1e40af;
        }

        .footer {
            background: #0f172a;
            color: white;
            text-align: center;
            padding: 25px 15px;
            margin-top: 35px;
        }

        .footer p {
            color: #cbd5e1;
            margin: 5px;
        }

        @media(max-width: 600px) {
            .header h1 {
                font-size: 28px;
            }

            .header h2 {
                font-size: 19px;
            }

            .section {
                padding: 20px;
            }
        }
    </style>
</head>

<body>

<!-- HEADER -->
<div class="header">
    <h1>Ravendran Manogar</h1>
    <h2>Cloud & DevOps Engineer</h2>
    <p>Computer Science and Engineering Graduate | 2026</p>
    <p>AWS | Linux | Jenkins | Docker | CI/CD </p>
</div>

<div class="container">

    <!-- ABOUT ME -->
    <div class="section">
        <h2>About Me</h2>

        <p>
            I am a Computer Science and Engineering graduate
            passionate about Cloud Computing and DevOps Engineering.

            I have hands-on experience working with AWS cloud
            infrastructure, Linux administration, Docker,
            Jenkins and CI/CD pipeline automation and Maven to automate the build Process.

            I enjoy building, automating and deploying applications
            using modern DevOps tools and cloud technologies.
        </p>
    </div>

    <!-- TECHNICAL SKILLS -->
    <div class="section">
        <h2>Technical Skills</h2>

        <ul>
            <li><b>Cloud Platform:</b> AWS EC2, EBS, S3, IAM, VPC, Elastic IP, Security Groups</li>

            <li><b>DevOps Tools:</b> Jenkins, Docker</li>

            <li><b>Build Tools:</b> Maven</li>

            <li><b>Infrastructure as Code:</b> Terraform</li>

            <li><b>Web Server:</b> Nginx</li>

            <li><b>Version Control:</b> Git and GitHub</li>

            <li><b>Operating System:</b> Linux, Amazon Linux</li>
        </ul>
    </div>

    <!-- PROJECTS -->
    <div class="section">
        <h2>My Projects</h2>

        <div class="project">
            <h3>1. CI/CD Pipeline Automation Using Jenkins and Maven</h3>
            <p>
                Built a CI/CD pipeline using Jenkins and Maven
                to automate source code checkout, application
                compilation, packaging and deployment.
            </p>
        </div>

        <div class="project">
            <h3>2. Static Website Deployment Using Docker</h3>
            <p>
                Created a custom Docker image using Dockerfile
                and deployed a static website using Nginx
                on an AWS EC2 Linux instance.
            </p>
        </div>

        <div class="project">
            <h3>3. Nginx Load Balancer Using AWS EC2</h3>
            <p>
                Configured an Nginx load balancer with two
                backend EC2 servers to distribute incoming
                requests between application servers.
            </p>
        </div>
    </div>

    <!-- SERVER INFORMATION -->
    <div class="section">
        <h2>Server Side IP Address</h2>

        <div class="server">

            <%
                String ip = "";
                InetAddress inetAddress = InetAddress.getLocalHost();
                ip = inetAddress.getHostAddress();
            %>

            <p>
                <b>Server Host Name:</b>
                <%= inetAddress.getHostName() %>
            </p>

            <p>
                <b>Server IP Address:</b>
                <%= ip %>
            </p>

        </div>

        <h2 style="margin-top:25px;">Client Side IP Address</h2>

        <div class="server">

            <p>
                <b>Client IP Address:</b>
                <%= request.getRemoteAddr() %>
            </p>

            <p>
                <b>Client Host Name:</b>
                <%= request.getRemoteHost() %>
            </p>

        </div>
    </div>

    <!-- SERVICE -->
    <div class="section">
        <h2>Application Service</h2>

        <p>
            <a href="services/employee/getEmployeeDetails">
                Get Employee Details
            </a>
        </p>
    </div>

</div>

<!-- FOOTER -->
<div class="footer">
    <h3>Ravendran M</h3>

    <p>Cloud & DevOps Engineer</p>

    <p>
        Building | Automating | Deploying
    </p>

    <p>Copyright 2026 | Ravendran M</p>
</div>

</body>
</html>